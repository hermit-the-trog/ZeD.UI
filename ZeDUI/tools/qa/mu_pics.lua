-- ZeDUI/tools/qa/mu_pics.lua  (Nov 28 2026, QA; tag mu_pics): MAIN MENU ONLY, pushed through the QA bridge.
-- The main menu's pictures for the director's 1.0 visual report: full-screen shots (getCore():TakeFullScreenshot)
-- saved to Zomboid/Screenshots as rp_mu_<name>.png. Built on the menus sweep's harness (mu_desk.lua, mu_new.lua,
-- mu_ljh.lua, mu_opt.lua, mu_mods.lua: the stage queue after / waitFor / each, say / check / note, the DONE line) and
-- their staging. Each picture waits for its state (read off the window's own model) and for the window to stand
-- still 20 frames; a state that never shows is a FAIL and no picture is taken.
--   a  desk        rp_mu_desk_leave   the Workshop (or the description editor) with unsaved work, left by the menu
--                                     bar: the window's own Back question holds the move (DK19, DK59, the one leave
--                                     route, MM.leaveGuard); answered Keep editing, the work dropped by hand after
--                  rp_mu_desk_quit    the quit question, the pad landing on Cancel (DK13, the director's pick);
--                                     answered Cancel
--   b  New game    rp_mu_new_desc     Occupation and traits with the longest occupation description shown whole in
--                                     the help band (NG50); the path New game > Sandbox > Spawn > Sandbox settings >
--                                     Occupation, every Next the game's own (never a challenge's, never Play)
--                  rp_mu_new_replace  the Replace build question (NG51): Save build over a name a build has, its
--                                     question on Cancel; answered Cancel (nothing written)
--   c  Load/Join   rp_mu_load_version the Load preview's Version label (LJ16), Play stood in for
--                  rp_mu_connect_streamer  Connect to from an invite (LJ3), the Streamer tick on: the title's address
--                                     and port as asterisks (LJ35; the tick in memory only, never its option)
--                  rp_mu_invite       the Steam-ID invite view under -nosteam (LJ52), left by Back
--   d  Options     rp_mu_opt_help     ZeD setup with a setting selected (the pad's focus) and its help whole in the
--                                     band (OP31)
--                  rp_mu_opt_chords   a quick action chord picked while Options holds the chords: Discard and Apply
--                                     lit (OP24, the director's pick)
--                  rp_mu_opt_find     Back's question open over that change, Find read-only under it (OP43);
--                                     answered Keep editing, then the window's Discard (never Apply)
--   e  Mods        rp_mu_mods_paste   Paste over a profile's name: the Replace question (MM53), on Cancel; answered
--                                     Cancel
--                  rp_mu_mods_nomods  the Profiles page with No mods picked: the band's line that No mods turns
--                                     ZeD-GUI off too (MM25)
--                  rp_mu_mods_homepage  Homepage asks first, the game's question (MM31), openUrl stood in for;
--                                     answered No
--   (the load order's "Keep the new order?" needs a second mod: mu_pics_order.lua, with mu_two_mods.txt)
-- NEVER pressed or called: Continue, Load, Play, New game's last step, a challenge's Next, Join's connect, Host's
-- start, Upload, Steam or Workshop, Delete's Yes on a real save or server, Reset Lua, Quit / Exit, Accept (terms or
-- mods), Report a bug, openUrl, the game's Options Apply, any display or language setting, a mods change accepted,
-- a server list write. Every question opened is answered Cancel, No, Keep editing or Discard.
-- What it puts back itself: every ZeD option as found (Style set to Full for the run when it was Lite, and back),
-- MM.forceGamepad, the stand-ins (functions and fields), the pointer (parked off the windows for the run so no hover
-- shows, the cursor hidden) and the debug console as found, the Workshop window's and the description editor's state,
-- the Load list read again (the stand-in save gone), the Streamer tick, the chords (nothing written), the Mods window's
-- tab, Hide incompatible and profile, the lightning let go, the main window up. Files under Zomboid/Lua kept line for
-- line and written back when they changed: ModOptions.ini, host.ini, ZeD_workshop.txt, saved_builds.txt,
-- ZeD_modsview.txt, pz_modlist_settings.cfg, ZeD_modprofiles.txt, ZeD_modprofiles_spare.txt, ZeD_mods_jump.txt,
-- ZeD_chords.txt, ZeD_chords_spare.txt, ZeD_style_carry.txt, ZeD_custom_additions.txt, ZeD_desk_draft.txt (a file
-- that was not there and now holds words is emptied: Lua cannot delete a file).
--
-- Run (never while the game runs; the runner checks Lua/zedqa.lock itself), with $env:ZEDQA_NOSTEAM = "1" first:
--   pwsh ZeDUI/tools/qa/zedqa_menu_mods_run.ps1 -ModList ZeDUI/tools/qa/zed_only_mods.txt `
--        -Script ZeDUI/tools/qa/mu_pics.lua -Tag mu_pics -TimeoutSec 540
-- Lines: "ZEDQA mu_pics PASS ..." / "FAIL ..." / "SKIP ..." / "NOTE ..." / "PICTURE ..." / "ERR ...", then "end: ...",
-- "VERDICT PASS n" or "VERDICT FAIL n", then DONE from a later frame. grep "ZEDQA mu_pics".
local TAG = "mu_pics"
local MM = ZeD and ZeD.MainMenu
local St = ZeD and ZeD.Settings
local S = { pass = 0, fail = 0, skips = 0, stages = {}, si = 1, maxMs = 420000, start = getTimestampMs() }
local keep = { stubs = {}, shots = {}, files = {}, cons = {}, frames = 0, still = 0, plays = 0, conts = 0, opened = 0 }
local K = {}
local X = {}
local F = {}
local QA_BUILD = "ZeDQA_build"
local FILES = { { "ModOptions.ini", "\r\n" }, { "host.ini", "\r\n" }, { "ZeD_workshop.txt", "\n" }, { "saved_builds.txt", "\n" },
                { "ZeD_modsview.txt", "\n" }, { "pz_modlist_settings.cfg", "\n" }, { "ZeD_modprofiles.txt", "\n" },
                { "ZeD_modprofiles_spare.txt", "\n" }, { "ZeD_mods_jump.txt", "\n" }, { "ZeD_chords.txt", "\n" },
                { "ZeD_chords_spare.txt", "\n" }, { "ZeD_style_carry.txt", "\n" }, { "ZeD_custom_additions.txt", "\n" },
                { "ZeD_desk_draft.txt", "\n" } }

local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function skip(what, why) S.skips = S.skips + 1; say("SKIP " .. what .. " | " .. tostring(why)) end
local function note(s) say("NOTE " .. tostring(s)) end

-- ---- the stages, on the clock (as the mu_ scripts): after(ms, fn) runs fn ms after the stage before it (three frames
-- at least); waitFor(cond, maxMs, fn) runs fn(true) as soon as cond is true, fn(false) after maxMs; mark() is where
-- the put-back starts (out of time: the queue jumps there)
local function after(ms, fn) S.stages[#S.stages + 1] = { ms = ms, fn = fn } end
local function waitFor(cond, maxMs, fn) S.stages[#S.stages + 1] = { ms = maxMs, cond = cond, fn = fn } end
local function mark() S.markAt = #S.stages + 1 end

-- ---- small things
function K.short(list)
    local out = {}
    for i, s in ipairs(list or {}) do if i <= 6 then out[#out + 1] = tostring(s) end end
    if #(list or {}) > 6 then out[#out + 1] = "(+" .. (#list - 6) .. " more)" end
    return table.concat(out, "; ")
end
function K.ms() return MainScreen and MainScreen.instance end
function K.main() return MM.root and MM.root.win end
function K.try(what, fn)
    local ok, a = pcall(fn)
    if not ok then check(false, what .. " ran without an error", a) end
    return ok, a
end
function K.errs() local n = nil; pcall(function() n = getLuaDebuggerErrorCount() end); return n end
function K.errCheck(label)
    local n = K.errs()
    if n == nil or keep.errs == nil then keep.errs = n; return end
    local d = n - keep.errs
    keep.errs = n
    check(d == 0, label .. ": no new Lua error", (d ~= 0) and (d .. " new, see console.txt") or nil)
end
function K.tr(key, a, b) local s = nil; pcall(function() s = ZeD.tr(key, a, b) end); return tostring(s) end
function K.has(t, v) for _, x in ipairs(t or {}) do if x == v then return true end end; return false end
function K.copy(t) local o = {}; for i, v in ipairs(t or {}) do o[i] = v end; return o end
function K.count(t) local n = 0; for _ in pairs(t or {}) do n = n + 1 end; return n end
function K.screen() return getCore():getScreenWidth() .. "x" .. getCore():getScreenHeight() end

-- ---- ZeD's options (as bx_menu.lua)
function K.opts()
    if St and St.opts then return St.opts end
    local zo = nil
    pcall(function() zo = PZAPI.ModOptions:getOptions("ZeD_UI") end)
    return zo
end
function K.opt(id) local o = K.opts(); return o and o.dict and o.dict[id] end
function K.val(id)
    local o, v = K.opt(id), nil
    if o then pcall(function() v = o:getValue() end) end
    return v
end
function K.snapAll()
    local t = {}
    for _, o in ipairs((K.opts() and K.opts().data) or {}) do
        if o.id and o.getValue and o.type ~= "multipletickbox" and o.type ~= "button" then
            local ok, v = pcall(o.getValue, o)
            if ok and v ~= nil and type(v) ~= "table" then t[o.id] = v end
        end
    end
    return t
end
function K.diff(a, b)
    local bad, seen = {}, {}
    for id, v in pairs(a or {}) do seen[id] = true; if (b or {})[id] ~= v then bad[#bad + 1] = id .. "=" .. tostring((b or {})[id]) .. " (was " .. tostring(v) .. ")" end end
    for id, v in pairs(b or {}) do if not seen[id] then bad[#bad + 1] = id .. "=" .. tostring(v) .. " (was nil)" end end
    table.sort(bad)
    return bad
end
function K.setAll(t)
    for id, v in pairs(t or {}) do
        local o = K.opt(id)
        if o and o.setValue and K.val(id) ~= v then pcall(function() o:setValue(v) end) end
    end
end
-- Style as ZeD setup's row sets it (1 Full, 2 Lite)
function K.style(i)
    local o = St.lookStyleOption
    pcall(function() o:setValue(i) end)
    if o.onChange then pcall(o.onChange, o, i) end
end

-- ---- files (Zomboid/Lua): read and written line by line
function K.readLines(name)
    local t = nil
    pcall(function()
        local r = getFileReader(name, false)
        if not r then return end
        t = {}
        local l = r:readLine()
        while l do t[#t + 1] = l; l = r:readLine() end
        r:close()
    end)
    return t
end
function K.writeLines(name, lines, eol)
    if not lines then return end
    pcall(function()
        local w = getFileWriter(name, true, false)
        for i, l in ipairs(lines) do
            w:write(l)
            if eol or i < #lines then w:write(eol or "\n") end
        end
        w:close()
    end)
end
function K.same(a, b)
    if a == nil or b == nil then return a == b end
    return table.concat(a, "\n") == table.concat(b, "\n")
end
function K.empty(lines) return lines == nil or #lines == 0 or (#lines == 1 and lines[1] == "") end
function K.buildsFile() return (BCRC and BCRC.savefile) or "saved_builds.txt" end

-- ---- stand-ins: a table's field replaced for a while, every one put back (in reverse) at the end (mu_ljh's). A
-- global the game gives Lua is replaced only when it is really there (rawget), so putting it back never takes it away.
function K.stub(t, k, fn)
    if type(t) ~= "table" then return false end
    local had = rawget(t, k)
    if t == _G and had == nil then return false end
    keep.stubs[#keep.stubs + 1] = { t = t, k = k, had = had }
    local ok = pcall(rawset, t, k, fn)
    if not ok then t[k] = fn end
    return rawget(t, k) == fn
end
function K.unstub(t, k)
    for i = #keep.stubs, 1, -1 do
        local s = keep.stubs[i]
        if s.t == t and s.k == k then
            local ok = pcall(rawset, t, k, s.had)
            if not ok then t[k] = s.had end
            table.remove(keep.stubs, i)
            return true
        end
    end
    return false
end
function K.unstubFrom(n)
    for i = #keep.stubs, (n or 0) + 1, -1 do
        local s = keep.stubs[i]
        local ok = pcall(rawset, s.t, s.k, s.had)
        if not ok then pcall(function() s.t[s.k] = s.had end) end
        table.remove(keep.stubs, i)
    end
end

-- ---- what a window draws, for a frame: its drawText calls and ZeD.Text.draw calls on it (mu_ljh's)
function K.capStart(w)
    K.capStop()
    local c = { w = w, list = {}, td = ZeD.Text and ZeD.Text.draw, dt = rawget(w, "drawText"), orig = w.drawText }
    keep.cap = c
    w.drawText = function(self, str, ...)
        if #c.list < 4000 then c.list[#c.list + 1] = tostring(str) end
        return c.orig(self, str, ...)
    end
    if c.td then
        ZeD.Text.draw = function(p, f, text, ...)
            if p == c.w and #c.list < 4000 then c.list[#c.list + 1] = tostring(text) end
            return c.td(p, f, text, ...)
        end
    end
end
function K.capStop()
    local c = keep.cap
    if not c then return {} end
    keep.cap = nil
    pcall(rawset, c.w, "drawText", c.dt)
    if c.td then ZeD.Text.draw = c.td end
    return c.list
end
function K.capHas(list, s)
    s = tostring(s or "")
    if s == "" then return false end
    for _, l in ipairs(list or {}) do if string.find(l, s, 1, true) then return true end end
    return false
end
-- a drawn line (10 letters or more) that is part of text: a wrapped line of it was drawn
function K.capPartOf(list, text)
    text = tostring(text or "")
    for _, l in ipairs(list or {}) do
        if #l >= 10 and string.find(text, l, 1, true) then return l end
    end
    return nil
end

-- ---- the lightning (as the mu_ scripts): held off; let go at the end
function K.holdZap()
    local z = MM._life and MM._life.zap
    if not z then return end
    if keep.zapAt == nil then keep.zapAt = z.nextAt or 0 end
    z.t0 = nil; z.nextAt = 1e15
end
function K.freeZap()
    local z = MM._life and MM._life.zap
    if z and keep.zapAt ~= nil then z.nextAt = keep.zapAt end
end

-- ---- the pointer parked off the windows (no hover wash in a picture) and the cursor hidden, both put back; the
-- game's debug console hidden for the pictures (bx_desktop's K.hideConsole), shown again at the end
function K.park(on)
    if on then
        if keep.parked then return end
        keep.parked = true
        K.stub(_G, "getMouseX", function() return -9000 end)
        K.stub(_G, "getMouseY", function() return -9000 end)
        pcall(function() Mouse.setCursorVisible(false) end)
        return
    end
    if not keep.parked then return end
    keep.parked = nil
    K.unstub(_G, "getMouseY")
    K.unstub(_G, "getMouseX")
    pcall(function() Mouse.setCursorVisible(true) end)
end
function K.hideConsole()
    pcall(function()
        local ui = UIManager.getUI()
        for i = 0, ui:size() - 1 do
            local e = ui:get(i)
            if e and e:isVisible() and e:getClass():getSimpleName() == "UIDebugConsole" then
                keep.cons[#keep.cons + 1] = e
                e:setVisible(false)
            end
        end
    end)
end

-- ---- windows
function K.win(view)
    local r = MM.root
    if not r then return nil end
    if view == "main" then return r.win end
    if view == "desktop" then return r.icons end
    if view == "newgame" then return r.newWin end
    if view == "load" then return r.loadWin end
    if view == "options" then return r.optsWin end
    if view == "mods" then return r.modsWin end
    for _, rv in ipairs(MM.views or {}) do if rv.view == view then return r[rv.field] end end
    return nil
end
-- (the desk shows and hides its windows in its update, every 100 ms: a wait ends on the window, not on MM.view)
function K.up(view)
    local w = K.win(view)
    return MM.view == view and w ~= nil and w:isVisible() and true or false
end
function K.spec(w, id)
    for _, s in ipairs((w and w._specs) or {}) do if s.id == id then return s end end
    return nil
end
-- a control pressed as the player's click or A: its own fn; returns nil, or why it could not be pressed
function K.press(w, id)
    local s = K.spec(w, id)
    if not s then return "no control " .. id end
    if s.disabled then return id .. " is greyed" end
    if not s.fn then return id .. " does nothing" end
    local ok, e = pcall(s.fn)
    if not ok then return id .. ": " .. tostring(e) end
    return nil
end
function K.rect(w)
    if not w then return "none" end
    local r = "?"
    pcall(function() r = math.floor(w:getAbsoluteX()) .. "," .. math.floor(w:getAbsoluteY()) .. " " .. math.floor(w:getWidth()) .. "x" .. math.floor(w:getHeight()) end)
    return r
end
-- why a Back would reload Lua now, or nil (bx_menu's preflight)
function K.wouldReset()
    local need = false
    pcall(function() need = ActiveMods.requiresResetLua(ActiveMods.getById("default")) end)
    if need then return "the mod list in memory is not the one running" end
    return nil
end
-- back to the main window whatever is up (a game screen left showing would hide the desk); a window's leave
-- question is passed the way its leave answer passes it (MM.leaveRun: nothing kept, nothing accepted)
function K.rescue()
    local m = K.ms()
    for _, f in ipairs({ "charCreationMain", "charCreationProfession", "sandOptions", "mapSpawnSelect", "worldSelect" }) do
        local sc = m and m[f]
        if sc then pcall(function() if sc:isVisible() then sc:setVisible(false) end end) end
    end
    MM.ctx.open = nil
    pcall(MM.showView, "main")
    if MM.view ~= "main" then pcall(MM.leaveRun, function() MM.showView("main") end) end
end
function K.prompt() local p = nil; pcall(function() p = ZeD.Prompt.top() end); return p end

-- =========================================================================================================
-- the picture: waits for want() to hold and the window on the monitor to stand still for 20 frames, then shoots
-- Zomboid/Screenshots/rp_mu_<name>.png. proof() gives the detail line (what was read off the model); off() true: the
-- part was skipped or failed already (its line said so), so no picture and no line
function X.shot(name, what, want, proof, off)
    off = off or (X.OFF and X.OFF[name])
    local gone = function() local g = false; if off then pcall(function() g = off() and true or false end) end; return g end
    waitFor(function()
        if gone() then return true end
        local ok = false
        pcall(function() ok = want() and true or false end)
        local sig = tostring(MM.view) .. " " .. K.rect(K.win(MM.view)) .. " " .. tostring(MM.ctx and MM.ctx.open)
        if ok and sig == keep.sig then keep.still = keep.still + 1 else keep.still = 0 end
        keep.sig = sig
        return keep.still >= 20
    end, 8000, function(met)
        keep.still, keep.sig = 0, nil
        if gone() then return end
        local detail = ""
        pcall(function() detail = proof and tostring(proof()) or "" end)
        if not check(met, "picture rp_mu_" .. name .. ": " .. what .. " (on screen, still for 20 frames)", detail) then return end
        K.hideConsole()
        local file = "rp_mu_" .. name .. ".png"
        local ok, e = pcall(function() getCore():TakeFullScreenshot(file) end)
        if ok then
            keep.shots[#keep.shots + 1] = file
            say("PICTURE Zomboid/Screenshots/" .. file .. " | " .. what)
        else
            check(false, "picture " .. file .. " taken", tostring(e))
        end
    end)
    after(1800, function() end)   -- (a 4K picture stalls the frames about 1.5 s)
end

-- each picture's part skipped or failed already (its own line said why): no picture, no second line
X.OFF = {
    desk_leave = function() return keep.dw == nil end,
    new_desc = function() return keep.noNg end,
    new_replace = function() return keep.noNg end,
    load_version = function() return keep.noLoad end,
    connect_streamer = function() return keep.noInv or not (keep.ct and keep.ct.tb) end,
    invite = function() return keep.noBoot end,
    opt_help = function() return keep.noOpts or keep.helpRow == nil end,
    opt_chords = function() return keep.noOpts or keep.ch == nil end,
    opt_find = function() return keep.noOpts or keep.ch == nil end,
    mods_paste = function() return keep.noMods end,
    mods_nomods = function() return keep.noMods end,
    mods_homepage = function() return keep.noMods or keep.m31 == nil end,
}

-- =========================================================================================================
-- 0: as found
function X.start()
    after(100, function()
        keep.errs = K.errs()
        keep.errs0 = keep.errs
        keep.opt0 = K.snapAll()
        for _, f in ipairs(FILES) do keep.files[f[1]] = { lines = K.readLines(f[1]), eol = f[2] } end
        keep.pad0 = MM.forceGamepad
        keep.lite0 = St.lite and St.lite() or false
        keep.mods0 = ""
        pcall(function() local t = {}; local l = getActivatedMods(); for i = 0, l:size() - 1 do t[#t + 1] = tostring(l:get(i)) end; keep.mods0 = table.concat(t, ";") end)
        pcall(function() keep.popup0 = getCore():isModsPopupDone() end)
        say("as found: " .. K.count(keep.opt0) .. " options, Style " .. (keep.lite0 and "Lite" or "Full") .. ", view " .. tostring(MM.view) .. ", screen " .. K.screen()
            .. ", debug " .. tostring(getDebug()) .. ", Steam " .. tostring(getSteamModeActive and getSteamModeActive() or false) .. ", mods in use " .. keep.mods0)
        check(MM.showView and MM.act and MM.leaveRun and MM.openOptions and MM.openMods and true or false, "SETUP: the main menu's parts are loaded")
        if K.wouldReset() then note("SETUP: at the start the mod list in memory is not the one running: Backs that reload Lua are left by the menu bar's way") end
    end)
    waitFor(function()
        local m = K.ms()
        return m ~= nil and not MM.waking and not (MM.poweringOn and MM.poweringOn()) and (m.delay or 0) <= 0 and MM.root:isVisible()
    end, 30000, function(met)
        check(met, "SETUP: the desk is awake (powered on, the fade-in over)", "waking " .. tostring(MM.waking) .. ", delay " .. tostring(K.ms() and K.ms().delay))
    end)
    after(2500, function()
        -- (a first launch opens the welcome by itself: left as it came, nothing answered)
        if MM.view ~= "main" then note("SETUP: the desk had the " .. tostring(MM.view) .. " view up at the start: back to the main window, nothing answered"); MM.showView("main") end
        if keep.lite0 then note("SETUP: Style was Lite: set to Full for the pictures, put back at the end"); K.style(1) end
        K.park(true)
        K.hideConsole()
    end)
    after(600, function()
        check(MM.view == "main" and K.up("main"), "SETUP: the main window is up", "view " .. tostring(MM.view))
        K.errCheck("SETUP: the desk at rest")
    end)
end

-- =========================================================================================================
-- a: the desk (DK13, DK19, DK59): the leave question over unsaved work, then the quit question
function X.desk()
    after(200, function()
        if MM.view ~= "main" then K.rescue() end
        keep.dw = nil
        if MM.hasView and MM.hasView("workshop") then
            local w = K.win("workshop")
            keep.wsState = { picked = w and w._pickedLast, sel = w and w.sel }
            keep.dw = "workshop"
            MM.showView("workshop")
        elseif MM.hasView and MM.hasView("wsdesc") then
            note("a: no Workshop window on this desk (vanilla's workshopOption is off without Steam): the description editor holds the unsaved work")
            keep.dw = "wsdesc"
            keep.de = { n = 0 }
            MM.wsEditor = { text = "", title = "ZeD-GUI", limit = 8000, done = function() keep.de.n = keep.de.n + 1 end }
            MM.showView("wsdesc")
        else
            skip("a: the desk's leave question (rp_mu_desk_leave)", "neither the Workshop window nor its description editor is on this desk")
        end
    end)
    waitFor(function() return keep.dw == nil or K.up(keep.dw) end, 4000, function(met)
        if not keep.dw then return end
        if not met then
            skip("a: the desk's leave question (rp_mu_desk_leave)", "the " .. keep.dw .. " window did not come up (view " .. tostring(MM.view) .. ")")
            keep.dw = nil
            K.rescue()
            return
        end
        local w = K.win(keep.dw)
        if keep.dw == "workshop" then
            w.unsaved = { zedqa = true }
        else
            w.blocks = w.blocks or {}
            w.blocks[2] = w.blocks[2] or { kind = "text", text = "" }
            w.blocks[2].text = "New pictures for the gallery, a shorter changelog and the Lite notes."
        end
        -- the menu bar's way off (MM.showView): the window's own Back question opens first and holds the move
        MM.showView("main")
    end)
    X.shot("desk_leave", "the desk's leave question over unsaved work (the window's own Back question, the move held)", function()
        local w = keep.dw and K.win(keep.dw)
        return w ~= nil and MM.view == keep.dw and w.confirm == "leave" and w._leaveGo ~= nil
    end, function()
        local w = keep.dw and K.win(keep.dw)
        return tostring(keep.dw) .. ": view " .. tostring(MM.view) .. ", question " .. tostring(w and w.confirm) .. ", the move held " .. tostring(w and w._leaveGo ~= nil)
            .. ", the pad on " .. tostring(w and w.focusId)
    end)
    after(200, function()
        if not keep.dw then return end
        local w = K.win(keep.dw)
        if keep.dw == "workshop" then
            -- Keep editing (the safe answer: nothing lost), then the work dropped by hand so the way out asks nothing
            if w.confirm == "leave" then
                local why = K.press(w, "confirm:cancel")
                if why ~= nil then note("a: Keep editing not pressed (" .. why .. "): the question shut, nothing answered"); w:setConfirm(false) end
            end
            w.unsaved = {}
            w._leaveGo = nil
            if keep.wsState then w._pickedLast, w.sel = keep.wsState.picked, keep.wsState.sel end
        else
            -- (the description editor: its question shut, nothing handed back)
            w.confirm, w.focusId = false, nil
            w._leaveGo, w._leaveView = nil, nil
            MM.wsEditor = nil
        end
        MM.leaveRun(function() MM.showView("main") end)
    end)
    waitFor(function() return keep.dw == nil or K.up("main") end, 3000, function(met)
        if not keep.dw then return end
        check(met and (keep.de == nil or keep.de.n == 0), "a: the leave question answered without leaving work behind, back on the main window",
            "view " .. tostring(MM.view) .. (keep.de and (", the editor's done ran " .. keep.de.n .. " times") or ""))
        if not met then K.rescue() end
    end)
    -- DK13: the quit question, the pad on Cancel (never Exit)
    after(250, function()
        if MM.view ~= "main" then K.rescue() end
        MM.forceGamepad = true
        K.try("a: Exit asked (File > Exit)", MM.act.askQuit)
    end)
    X.shot("desk_quit", "the quit question, the pad landing on Cancel (DK13)", function()
        local w = K.main()
        return w ~= nil and MM.view == "main" and w.confirm == true and w.focusId == "confirm:no"
    end, function()
        local w = K.main()
        return "question " .. tostring(w and w.confirm) .. ", the pad on " .. tostring(w and w.focusId)
    end)
    after(200, function()
        local w = K.main()
        if w and w.confirm then w:setConfirm(false) end   -- (Cancel: never Exit)
        MM.forceGamepad = keep.pad0
        check(w ~= nil and not w.confirm and MM.view == "main", "a: the quit question answered Cancel", "question " .. tostring(w and w.confirm))
        K.errCheck("a: the desk")
    end)
end

-- =========================================================================================================
-- b: New game (NG50, NG51): the path to Occupation and traits, every Next the game's own
function X.van() return MapSpawnSelect and MapSpawnSelect.instance end
function X.prof() local m = K.ms(); return m and m.charCreationProfession end
function X.ngs() local m = K.ms(); return m and m.soloScreen end
-- a stage's function that runs only while view's window is up: fn(w)
local function NG(view, fn)
    return function(met)
        if keep.noNg then return end
        local w = K.win(view)
        if not (w and MM.view == view) then
            keep.noNg = true
            check(false, "b: the " .. view .. " window stays up while it is walked", "view " .. tostring(MM.view))
            return
        end
        return fn(w, met)
    end
end
-- the lines the help band takes for occupation i, as the window lays them (ZeD_MainMenuTraits.lua helpLines,
-- profSummary, helpHeight: the band is the window less its pads, the words 12 units in each side); and the last one
function X.profLines(w, it)
    local T = ZeD.T
    local pad = T.px(MM.U.STACK_PAD)
    local width = w.width - pad * 2 - T.px(24)
    local out = {}
    local text = tostring(it.text) .. ": " .. tostring(it.tooltip or "")
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        local pl = MM.ui.plain(line or "")
        if pl ~= "" then for _, l in ipairs(ZeD.Atoms.wrapText(pl, T.fontF2, width)) do out[#out + 1] = l end end
    end
    return out
end
function X.newGame()
    after(200, function()
        keep.noNg = nil
        if MM.view ~= "main" then K.rescue() end
        keep.resetNg = K.wouldReset()
        K.try("b: New game opened", MM.act.newGame)
    end)
    waitFor(function() return K.up("newgame") end, 5000, function(met)
        if not check(met, "b: New game opens", "view " .. tostring(MM.view)) then keep.noNg = true; K.rescue() end
    end)
    after(300, NG("newgame", function(w)
        local sb = nil
        for i, d in ipairs(w:items()) do if d.mode == GameMode.SANDBOX:toString() then sb = i end end
        if not sb then keep.noNg = true; skip("b: the New game pictures", "no Sandbox playstyle here"); K.rescue(); return end
        local d = w:items()[sb]
        if w.challenges or not d or d.challenge then keep.noNg = true; K.rescue(); return end   -- (a challenge's Next is never pressed)
        w._lastClick = nil
        w.sel = sb; w.focusId = "icon:" .. sb
        K.try("b: New game's Next on Sandbox", function() w:next() end)
    end))
    waitFor(function() return keep.noNg or K.up("spawn") or K.up("world") end, 6000, function()
        if keep.noNg then return end
        if MM.view == "world" then note("b: more than one world here: the first is taken"); pcall(function() K.win("world"):next() end) end
    end)
    waitFor(function() return keep.noNg or K.up("spawn") end, 6000, function(met)
        if keep.noNg then return end
        if not check(met, "b: Sandbox goes on to the spawn town", "view " .. tostring(MM.view)) then keep.noNg = true; K.rescue() end
    end)
    after(400, NG("spawn", function(w)
        local why = nil
        pcall(function() why = w:nameProblem() end)
        if why then keep.noNg = true; skip("b: the New game pictures", "the save name the game offered is refused (" .. tostring(why) .. ")"); K.rescue(); return end
        K.try("b: Spawn's Next", function() w:next() end)
    end))
    waitFor(function() return keep.noNg or K.up("sandbox") end, 6000, function(met)
        if keep.noNg then return end
        if not check(met, "b: Spawn's Next goes on to the sandbox settings", "view " .. tostring(MM.view)) then keep.noNg = true; K.rescue() end
    end)
    after(400, NG("sandbox", function(w) K.try("b: Sandbox's Next", function() w:next() end) end))
    waitFor(function() return keep.noNg or K.up("traits") end, 6000, function(met)
        if keep.noNg then return end
        if not check(met, "b: Sandbox's Next goes on to occupation and traits", "view " .. tostring(MM.view)) then keep.noNg = true; K.rescue() end
    end)
    -- NG50: the occupation whose description takes the most lines, chosen in memory (the game's own pick)
    after(500, NG("traits", function(w)
        local p = X.prof()
        keep.prof0 = p.listboxProf.selected or 1
        keep.bopts0, keep.bsel0 = K.copy(p.savedBuilds.options), p.savedBuilds.selected
        local best, most = nil, 0
        for i, it in ipairs(p.listboxProf.items) do
            local n = 0
            pcall(function() n = #X.profLines(w, it) end)
            if n > most then best, most = i, n end
        end
        keep.descI, keep.descN = best, most
        if best then w:pickProf(best) end
        w._hover = nil
    end))
    after(300, NG("traits", function(w) K.capStart(w) end))
    after(200, NG("traits", function(w)
        local list = K.capStop()
        local p = X.prof()
        local it = keep.descI and p.listboxProf.items[keep.descI]
        local lines = {}
        if it then pcall(function() lines = X.profLines(w, it) end) end
        local last = lines[#lines]
        keep.descLast = last
        keep.descDrawn = last ~= nil and K.capHas(list, last)
        keep.descName = it and tostring(it.text) or "?"
    end))
    X.shot("new_desc", "Occupation and traits: the longest occupation description shown whole in the help band (NG50)", function()
        local p = X.prof()
        return K.up("traits") and keep.descI ~= nil and p.listboxProf.selected == keep.descI and not K.win("traits").confirm and keep.descDrawn == true
    end, function()
        return "the occupation " .. tostring(keep.descName) .. " (" .. tostring(keep.descN) .. " lines), its last line drawn " .. tostring(keep.descDrawn)
            .. " (\"" .. tostring(keep.descLast) .. "\")"
    end)
    -- NG51: Save build over a name a build already has: the Replace question, on Cancel (in memory: nothing written)
    after(250, NG("traits", function(w)
        local p = X.prof()
        local name = nil
        for _, n in ipairs(p.savedBuilds.options or {}) do if not name and n ~= "" then name = n end end
        local real = name ~= nil
        name = name or QA_BUILD
        w:setConfirm("save")
        w.field:setText(name)
        local exists = false
        pcall(function() exists = p:presetExists(name) end)
        if exists then
            -- (the window's own Save: a name a build has asks first and writes nothing)
            K.try("b: Save build under a saved build's name", function() w:saveBuild() end)
        else
            -- (no build saved here: the question staged in memory, as saveBuild opens it)
            w._replaceName = name
            w:setConfirm("replace")
        end
        keep.repName, keep.repReal = name, real and exists
        if not (real and exists) then note("b: no build is saved here: the Replace question is staged in memory over the name " .. name .. " (nothing written)") end
    end))
    X.shot("new_replace", "the Replace build question, the pad on Cancel (NG51)", function()
        local w = K.win("traits")
        local yes = K.spec(w, "confirm:yes")
        return K.up("traits") and w.confirm == "replace" and w.focusId == "confirm:no" and yes ~= nil and yes.text == K.tr("UI_ZeD_Traits_Replace")
    end, function()
        local w = K.win("traits")
        local yes = K.spec(w, "confirm:yes")
        return "question " .. tostring(w and w.confirm) .. " over \"" .. tostring(keep.repName) .. "\" (a real build " .. tostring(keep.repReal) .. "), the pad on " .. tostring(w and w.focusId)
            .. ", the answer \"" .. tostring(yes and yes.text) .. "\""
    end)
    after(200, NG("traits", function(w)
        -- Cancel (back to the name, still typed), then the name box shut: nothing saved
        if w.confirm == "replace" then
            local why = K.press(w, "confirm:no")
            if why ~= nil then note("b: Cancel not pressed (" .. why .. ")") end
        end
        w:setConfirm(false)
        local p = X.prof()
        local inFile = false
        pcall(function() inFile = (BCRC.readSaveFile() or {})[QA_BUILD] ~= nil end)
        check(not w.confirm and (keep.repReal or not inFile), "b: the Replace question answered Cancel, nothing written", "question " .. tostring(w.confirm) .. ", " .. QA_BUILD .. " in the file " .. tostring(inFile))
        p.savedBuilds.options = K.copy(keep.bopts0)
        p.savedBuilds.selected = keep.bsel0
        if keep.prof0 then w:pickProf(keep.prof0) end
        K.errCheck("b: Occupation and traits")
    end))
    -- Back, Back, Back to the main window (Spawn's previous screen held off as the game's own Back leaves it)
    for _ = 1, 6 do
        after(300, function()
            keep.bk = nil
            if MM.view == "main" then return end
            local v = MM.view
            local w = K.win(v)
            keep.bk = v
            MM.ctx.open = nil
            if v == "spawn" then
                local van = X.van()
                if van and keep.prev28 == nil then keep.prev28 = van.previousScreen or false end
                if van then van.previousScreen = nil end
                K.try("b: Spawn's Back", function() w:back() end)
                pcall(function() MapSpawnSelect.discardGenParams(van) end)
            elseif v == "sandbox" then
                MM.forceGamepad = true
                K.try("b: Sandbox's Back (B)", function() w:joyB() end)
                MM.forceGamepad = keep.pad0
            elseif v == "newgame" then
                if w.challenges then w:back()
                elseif K.wouldReset() then
                    note("b: New game's Back would reload Lua: left by the menu bar's way")
                    pcall(function() local ng = X.ngs(); if ng then ng.inChallengesView = false end end)
                    MM.showView("main")
                else K.try("b: New game's Back", function() w:back() end) end
            elseif w and w.back then K.try("b: " .. v .. "'s Back", function() w:back() end)
            else K.rescue() end
        end)
        waitFor(function() return keep.bk == nil or MM.view ~= keep.bk end, 5000, function() end)
    end
    after(300, function()
        if MM.view ~= "main" then K.rescue() end
        pcall(function() local van = X.van(); if van and keep.prev28 then van.previousScreen = keep.prev28 end end)
        local m = K.ms()
        check(MM.view == "main" and m ~= nil and m.bottomPanel:isVisible(), "b: Back from each window reaches the main window (no game screen left showing)", "view " .. tostring(MM.view))
        K.errCheck("b: New game")
    end)
end

-- =========================================================================================================
-- c: Load, the invites (LJ3, LJ16, LJ35, LJ52)
function F.save(name)
    local info = { worldVersion = IsoWorld.getWorldVersion(), mapName = "Muldraugh, KY", players = { { name = "Angel Cross", sqlID = 1, isDead = false } },
                   playerAlive = true, gameMode = "ZedQA", saveName = name }
    return { key = "ZedQA" .. getFileSeparator() .. name, order = 0, info = info, mode = "ZedQA", saveName = name, title = name,
             mapName = info.mapName, played = "", thumb = false, mapsAvailable = true, zedqa = true }
end
local function LD(fn)
    return function(met)
        if keep.noLoad then return end
        local w = K.win("load")
        if not (w and MM.view == "load") then keep.noLoad = true; check(false, "c: the Load window stays up while it is read", "view " .. tostring(MM.view)); return end
        return fn(w, met)
    end
end
function X.load()
    after(200, function()
        keep.noLoad = nil
        if MM.view ~= "main" then K.rescue() end
        if MM.hasSaves and MM.hasSaves() then K.try("c: Load game opened as its button does", MM.act.load)
        else
            note("c: no saves here: the Load window is put up by hand (MM.showView) for a stand-in save in memory")
            MM.showView("load")
        end
    end)
    waitFor(function() return K.up("load") end, 5000, function(met)
        if not check(met, "c: Load game comes up", "view " .. tostring(MM.view)) then keep.noLoad = true; K.rescue() end
    end)
    after(300, LD(function(w)
        -- (Play stood in for the whole visit: no save is ever played)
        K.stub(w, "play", function() keep.plays = keep.plays + 1 end)
        K.stub(MainScreen, "continueLatestSave", function() keep.conts = keep.conts + 1 end)
        keep.coll0 = {}
        for k, v in pairs(w.collapsed or {}) do keep.coll0[k] = v end
        w.find:setText(""); w:filter()
        local real = nil
        for _, s in ipairs(w.saves or {}) do if not real and not s.zedqa then real = s end end
        if not real then
            real = F.save("ZeD-QA pictures")
            w:readPlayers(real)
            table.insert(w.saves, 1, real)
            keep.loadFake = true
            w.collapsed = {}
            w:filter()
            note("c: the preview is a stand-in save in memory (never on disk)")
        end
        w.sel = real.key; w.focusId = "save:" .. real.key; w.scroll = 0
        keep.loadKey = real.key
        keep.verWant = ZeD.textCase(ZeD.trBare("UI_servers_version"))
    end))
    after(400, LD(function(w) K.capStart(w) end))
    after(200, LD(function(w)
        local list = K.capStop()
        local drawn = false
        for _, l in ipairs(list) do if keep.verWant ~= nil and l == keep.verWant then drawn = true end end
        keep.verDrawn = drawn
    end))
    X.shot("load_version", "Load game: a save picked, its preview's Version label (LJ16)", function()
        local w = K.win("load")
        return K.up("load") and w.sel == keep.loadKey and keep.verDrawn == true
    end, function()
        return "the label \"" .. tostring(keep.verWant) .. "\" drawn " .. tostring(keep.verDrawn) .. " on " .. tostring(keep.loadKey) .. (keep.loadFake and " (a stand-in)" or "")
    end)
    after(200, LD(function(w)
        if keep.loadFake then pcall(function() w:readSaves(); w:filter() end) end
        local fakes = 0
        for _, s in ipairs(w.saves or {}) do if s.zedqa then fakes = fakes + 1 end end
        K.unstub(w, "play")
        K.unstub(MainScreen, "continueLatestSave")
        w.collapsed = {}
        for k, v in pairs(keep.coll0 or {}) do w.collapsed[k] = v end
        pcall(function() w:filter() end)
        check(fakes == 0 and keep.plays == 0 and keep.conts == 0, "c: Load put back: no stand-in left, no save played", fakes .. " stand-ins, " .. keep.plays .. " plays, " .. keep.conts .. " continues")
    end))
    -- an invite with Load up, under -nosteam: Connect to, the Streamer tick on (LJ3, LJ35)
    after(250, function()
        keep.noInv = nil
        if getSteamModeActive() then
            keep.noInv = true
            skip("c: Connect to from an invite (rp_mu_connect_streamer)", "a Steam launch: an invite asks Steam about the server (staged under -nosteam only)")
            if K.up("load") then pcall(function() K.win("load"):back() end) end
            return
        end
        keep.invFrom = MM.view
        K.try("c: an invite accepted with " .. tostring(MM.view) .. " up", function() MainScreen.onAcceptInvite("+connect 127.0.0.1:16261") end)
    end)
    waitFor(function() return keep.noInv or K.up("srvform") end, 4000, function(met)
        if keep.noInv then return end
        if not check(met, "c: an invite puts up Connect to", "view " .. tostring(MM.view)) then keep.noInv = true; K.rescue(); return end
        keep.ct = { plain = tostring(K.win("srvform").title or "") }
        local mp = K.ms() and K.ms().multiplayer
        local tb = mp and mp.showIPAddressesTickBox
        keep.ct.tb = tb
        keep.ct.was = tb and tb.selected[1]
        if tb then tb.selected[1] = true else skip("c: Connect to under Streamer mode", "no Streamer tick on the server list here") end
    end)
    X.shot("connect_streamer", "Connect to from an invite, the Streamer tick on: the address and port as asterisks (LJ35)", function()
        if keep.noInv or not (keep.ct and keep.ct.tb) then return false end
        local t = tostring(K.win("srvform").title or "")
        return K.up("srvform") and t:find("*", 1, true) ~= nil and t:find("16261", 1, true) == nil and t:find("127.0.0.1", 1, true) == nil
    end, function()
        local w = K.win("srvform")
        return "title \"" .. tostring(w and w.title) .. "\" (with the tick off: \"" .. tostring(keep.ct and keep.ct.plain) .. "\")"
    end)
    after(200, function()
        if keep.noInv then return end
        local c = keep.ct
        if c and c.tb then c.tb.selected[1] = c.was end
        local w = K.win("srvform")
        if MM.view == "srvform" and w then K.try("c: Connect to cancelled", function() w:cancel() end) end
    end)
    waitFor(function() return keep.noInv or MM.view == "main" end, 3000, function(met)
        if keep.noInv then return end
        check(met, "c: Cancel on Connect to leaves to the main window", "view " .. tostring(MM.view))
        if not met then K.rescue() end
    end)
    -- the Steam-ID invite view under -nosteam (LJ52)
    after(250, function()
        keep.noBoot = nil
        if MM.view ~= "main" then K.rescue() end
        if getSteamModeActive() then keep.noBoot = true; skip("c: the invite view (rp_mu_invite)", "a Steam launch: connect would ask Steam or connect to a co-op host"); return end
        local okId = false
        pcall(function() okId = isValidSteamID("76561197960287930") end)
        if not (BootstrapConnectPopup and BootstrapConnectPopup.instance and okId) then
            keep.noBoot = true
            skip("c: the invite view (rp_mu_invite)", "no BootstrapConnectPopup, or the test Steam ID is not taken as one")
            return
        end
        keep.bh0 = { BootstrapConnectPopup.instance.host, BootstrapConnectPopup.instance.port }
        K.try("c: a Steam-ID invite under -nosteam", function() BootstrapConnectPopup.instance:connect("76561197960287930", "16261", "") end)
    end)
    waitFor(function() return keep.noBoot or K.up("bootstrap") end, 3000, function(met)
        if keep.noBoot then return end
        if not check(met, "c: the invite view comes up", "view " .. tostring(MM.view)) then keep.noBoot = true; K.rescue() end
    end)
    X.shot("invite", "the Steam-ID invite view under -nosteam, connecting off, Back offered (LJ52)", function()
        if keep.noBoot then return false end
        local b = BootstrapConnectPopup.instance
        local sp = K.spec(K.win("bootstrap"), "back")
        return K.up("bootstrap") and not b.connecting and sp ~= nil
    end, function()
        local sp = K.spec(K.win("bootstrap"), "back")
        return "connecting " .. tostring(BootstrapConnectPopup.instance.connecting) .. ", the band's " .. tostring(sp and sp.text)
    end)
    after(200, function()
        if keep.noBoot then return end
        local w = K.win("bootstrap")
        if MM.view == "bootstrap" and w then K.try("c: the invite view's Back", function() w:back() end) end
    end)
    waitFor(function() return keep.noBoot or MM.view == "main" end, 3000, function(met)
        if keep.noBoot then return end
        pcall(function() local b = BootstrapConnectPopup.instance; b.host, b.port = keep.bh0[1], keep.bh0[2] end)
        check(met, "c: Back on the invite view leaves to the main window", "view " .. tostring(MM.view))
        if not met then K.rescue() end
        K.errCheck("c: Load and the invites")
    end)
end

-- =========================================================================================================
-- d: Options (OP24, OP31, OP43)
function X.oW() return MM.root and MM.root.optsWin end
local function OP(fn)
    return function(met)
        if keep.noOpts then return end
        local w = X.oW()
        if not (w and MM.view == "options" and w:isVisible()) then keep.noOpts = true; check(false, "d: Options stays up while it is walked", "view " .. tostring(MM.view)); return end
        return fn(w, met)
    end
end
function X.oPage(w, raw)
    local ok, pages = pcall(function() return w:pages() end)
    for i, p in ipairs((ok and pages) or {}) do if p.raw == raw then return p, i end end
    return nil, nil
end
function X.oRows(w, raw)
    local p = X.oPage(w, raw)
    if not p then return {} end
    local ok, r = pcall(function() return w:rowsFor(p) end)
    return (ok and r) or {}
end
function X.oToPage(w, raw)
    local _, i = X.oPage(w, raw)
    if i then w.pageIdx = i end
    w.scroll = 0
    w.focusId = nil
    pcall(function() w.find:setText("") end)
end
function X.oSpecOf(w, r)
    for _, s in ipairs((w and w._specs) or {}) do if s.listRow and s.rowRef == r then return s end end
    return nil
end
-- the row's place in the list brought into view (its spec's ry is from the list's top)
function X.oReveal(w, s)
    local l = w._list
    if not (s and l and l.h) then return end
    w.scroll = math.max(0, math.floor(s.ry - l.h / 3))
end
function X.options()
    after(250, function()
        keep.noOpts = nil
        if MM.view ~= "main" then K.rescue() end
        K.try("d: Options opened", MM.openOptions)
    end)
    waitFor(function() return K.up("options") end, 4000, function(met)
        if not check(met, "d: Options opens", "view " .. tostring(MM.view)) then keep.noOpts = true; K.rescue() end
    end)
    after(400, OP(function(w) X.oToPage(w, "zed") end))
    -- OP31: a ZeD setup setting with a tip of several lines, the pad's focus on it
    after(400, OP(function(w)
        local best, most = nil, 0
        for _, r in ipairs(X.oRows(w, "zed")) do
            if r.zedTipKey and r.kind ~= "header" and X.oSpecOf(w, r) then
                local n = 0
                pcall(function() n = w:helpLinesFor({ r }, w._list.w) end)
                if n > most and n <= 7 then best, most = r, n end
            end
        end
        pcall(function() w._helpLines = nil end)
        keep.helpRow, keep.helpN = best, most
        if not best then skip("d: a setting's help in the band (rp_mu_opt_help)", "no ZeD setup row with a tip drew a stop"); return end
        local s = X.oSpecOf(w, best)
        X.oReveal(w, s)
        MM.forceGamepad = true
        w.focusId = s.id
        keep.helpTip = K.tr(best.zedTipKey)
    end))
    after(400, OP(function(w)
        if not keep.helpRow then return end
        local s = X.oSpecOf(w, keep.helpRow)
        if s then w.focusId = s.id end
        K.capStart(w)
    end))
    after(200, OP(function(w)
        local list = K.capStop()
        if not keep.helpRow then return end
        keep.helpLine = K.capPartOf(list, keep.helpTip)
    end))
    X.shot("opt_help", "ZeD setup: a setting selected and its help in the band, whole (OP31)", function()
        local w = X.oW()
        local s = keep.helpRow and X.oSpecOf(w, keep.helpRow)
        return K.up("options") and s ~= nil and w.focusId == s.id and keep.helpLine ~= nil and not w.confirm
    end, function()
        return "the row " .. tostring(keep.helpRow and keep.helpRow.zedTipKey) .. " (" .. tostring(keep.helpN) .. " lines of help), the pad on " .. tostring(X.oW() and X.oW().focusId)
            .. ", a help line drawn \"" .. tostring(keep.helpLine) .. "\""
    end)
    after(200, OP(function(w)
        MM.forceGamepad = keep.pad0
        w.focusId = nil
    end))
    -- OP24: a chord picked while Options holds the chords: Discard and Apply lit (a pick only while held; never Apply)
    after(250, OP(function(w)
        keep.ch = nil
        local r = nil
        for _, x in ipairs(X.oRows(w, "zed")) do if x.kind == "chord" and not r then r = x end end
        local Qc = ZeD.QuickChords
        if not r then skip("d: the chords held (rp_mu_opt_chords, rp_mu_opt_find)", "no chord rows here"); return end
        if not (Qc and Qc.held and Qc.held() and Qc.isPending and Qc.set and Qc.get) then
            skip("d: the chords held (rp_mu_opt_chords, rp_mu_opt_find)", "Options does not hold the chords: a pick would write ZeD_chords.txt at once, so none is made")
            return
        end
        local c = r.chord
        local p0 = Qc.get(c)
        keep.ch = { r = r, c = c, n0 = w:changedCount() }
        local items = {}
        if p0 ~= nil then
            pcall(function()
                w:openChord(r, { x = w:getAbsoluteX() + 100, y = w:getAbsoluteY() + 100, w = 200, h = 24 })
                items = (MM.popup and MM.popup.items) or {}
            end)
            MM.ctx.open = nil
        end
        if p0 ~= nil and type(items[1]) == "table" and items[1].fn then
            K.try("d: None picked on the chord " .. tostring(c), items[1].fn)
        else
            K.try("d: a chord picked on " .. tostring(c), function() Qc.set(c, "zedqa:pics", { "ZeDQA" }) end)
        end
        X.oReveal(w, X.oSpecOf(w, r))
    end))
    X.shot("opt_chords", "a quick action chord picked while Options holds it: its row marked, Discard and Apply lit (OP24)", function()
        local w = X.oW()
        if not keep.ch then return false end
        local d, a = K.spec(w, "discard"), K.spec(w, "apply")
        return K.up("options") and ZeD.QuickChords.isPending(keep.ch.c) and w:anyChanged() and w:isChanged(keep.ch.r)
            and d ~= nil and not d.disabled and a ~= nil and not a.disabled and not w.confirm
    end, function()
        local w = X.oW()
        local d, a = K.spec(w, "discard"), K.spec(w, "apply")
        return tostring(keep.ch and keep.ch.c) .. ": pending " .. tostring(keep.ch and ZeD.QuickChords.isPending(keep.ch.c)) .. ", changes " .. tostring(keep.ch and keep.ch.n0) .. " to "
            .. tostring(w and w:changedCount()) .. ", Discard " .. tostring(d and not d.disabled) .. ", Apply " .. tostring(a and not a.disabled)
    end)
    -- OP43: Back's question over that change, Find read-only and unfocused under it
    after(200, OP(function(w)
        if not keep.ch then return end
        w.focusId = nil
        K.try("d: Back with a chord waiting", function() w:back() end)
    end))
    X.shot("opt_find", "Back's question over the waiting change, Find read-only under it (OP43)", function()
        local w = X.oW()
        if not keep.ch then return false end
        return K.up("options") and w.confirm == "back" and w._findLocked == true and not w.find:isFocused() and K.spec(w, "confirm:no") ~= nil
    end, function()
        local w = X.oW()
        local ed = nil
        pcall(function() ed = w.find:isEditable() end)
        return "question " .. tostring(w and w.confirm) .. ", Find locked " .. tostring(w and w._findLocked) .. " (editable " .. tostring(ed) .. "), the pad on " .. tostring(w and w.focusId)
    end)
    after(250, OP(function(w)
        if keep.ch then
            if w.confirm == "back" then
                local why = K.press(w, "confirm:no")   -- (Keep editing: never Apply)
                if why ~= nil then note("d: Keep editing not pressed (" .. why .. "): the question shut"); w:setConfirm(false) end
            end
            K.try("d: the window's Discard", function() w:discardStay() end)
        end
    end))
    after(400, OP(function(w)
        if keep.ch then
            local Qc = ZeD.QuickChords
            local f = keep.files["ZeD_chords.txt"]
            check(not w.confirm and not w:anyChanged() and Qc.pendingCount() == 0 and K.same(K.readLines("ZeD_chords.txt"), f and f.lines),
                "d: Keep editing, then Discard: the chord back, nothing waiting, ZeD_chords.txt as it was", "pending " .. tostring(Qc.pendingCount()) .. ", anyChanged " .. tostring(w:anyChanged()))
        end
        MM.forceGamepad = keep.pad0
        w.focusId = nil
        K.rescue()
    end))
    waitFor(function() return keep.noOpts or MM.view == "main" end, 3000, function(met)
        if keep.noOpts then return end
        check(met, "d: Options left (nothing waiting) to the main window", "view " .. tostring(MM.view))
        if not met then K.rescue() end
        K.errCheck("d: Options")
    end)
end

-- =========================================================================================================
-- e: Mods (MM25, MM31, MM53)
function X.mW() return MM.root and MM.root.modsWin end
function X.model() return ModSelector and ModSelector.instance and ModSelector.instance.model end
local function MO(fn)
    return function(met)
        if keep.noMods then return end
        local w = X.mW()
        if not (w and MM.view == "mods") then keep.noMods = true; check(false, "e: the Mods window stays up while it is walked", "view " .. tostring(MM.view)); return end
        return fn(w, met)
    end
end
function X.activeIds()
    local t = {}
    pcall(function() local l = X.model():getActiveMods():getMods(); for i = 0, l:size() - 1 do t[#t + 1] = tostring(l:get(i)) end end)
    return table.concat(t, ";")
end
function X.mods()
    after(250, function()
        keep.noMods = nil
        if MM.view ~= "main" then K.rescue() end
        K.try("e: Mods opened", MM.openMods)
    end)
    -- (the first visit of a run may show the About mods note: its one OK)
    waitFor(function() return K.prompt() ~= nil or (K.up("mods") and #((X.mW() and X.mW():rows()) or {}) > 0) end, 8000, function() end)
    after(400, function()
        local p = K.prompt()
        if p and p._zedModsNag and p.ok then note("e: the About mods note came up on this visit: its OK"); pcall(function() p:press(p.ok) end) end
    end)
    waitFor(function() return K.up("mods") and K.prompt() == nil end, 6000, function(met)
        if not check(met, "e: the Mods window opens with its list", "view " .. tostring(MM.view)) then keep.noMods = true; K.rescue(); return end
        local w = X.mW()
        keep.mw = { filter = w.filter, hide = w.hideInc, preset = w.preset, sel = w.sel, dtab = w.dtab, ids = X.activeIds() }
        w.filter, w.hideInc = "all", false
        w:dirty()
    end)
    -- MM53: Paste over a profile's name: the Replace question first, on Cancel
    after(300, MO(function(w)
        local m = X.model()
        K.try("e: the Profiles page", function() w:enterProfiles() end)
        local name = nil
        for _, n in ipairs(w:presetNames() or {}) do if not name and m.presets[n] then name = n end end
        keep.pasteReal = name ~= nil
        if name then
            -- (the window's own Paste: a name a profile has asks before it replaces; nothing is written until Replace)
            w:setConfirm("paste")
            w.field:setText(name .. ":ZeD_UI;")
            w.note = nil
            K.try("e: Paste over " .. name, function() w:pastePreset() end)
        else
            name = "ZeDQA_mu_pics"
            note("e: no profile is saved here: the Replace question is staged in memory over the name " .. name .. " (nothing written)")
            w:setConfirm(false)
            w._pasteText = name .. ":ZeD_UI;"
            w:setConfirm("preplace")
        end
        keep.pasteName = name
        keep.pasteBefore = m.presets[name]
    end))
    X.shot("mods_paste", "Paste over a profile's name: the Replace question, the pad on Cancel (MM53)", function()
        local w = X.mW()
        local yes = K.spec(w, "confirm:yes")
        return K.up("mods") and w.confirm == "preplace" and w.focusId == "confirm:no" and yes ~= nil and yes.text == K.tr("UI_ZeD_Mods_Replace")
    end, function()
        local w = X.mW()
        return "question " .. tostring(w and w.confirm) .. " over \"" .. tostring(keep.pasteName) .. "\" (a real profile " .. tostring(keep.pasteReal) .. "), the pad on " .. tostring(w and w.focusId)
            .. ", the band \"" .. tostring(w and w._bandAsk) .. "\""
    end)
    after(200, MO(function(w)
        if w.confirm == "preplace" then w:setConfirm(false) end   -- (Cancel: the pasted text dropped)
        local m = X.model()
        check(not w.confirm and w._pasteText == nil and m.presets[keep.pasteName] == keep.pasteBefore, "e: the Replace question answered Cancel, the profile as it was", "question " .. tostring(w.confirm))
        -- MM25: No mods picked (the Profiles page's first row), ZeD-GUI on: the band says No mods turns it off too
        w.psel = nil
    end))
    X.shot("mods_nomods", "the Profiles page, No mods picked: the band says it turns ZeD-GUI off too (MM25)", function()
        local w = X.mW()
        local want = K.tr("UI_ZeD_Mods_NoModsZeD")
        return K.up("mods") and w.page == "profiles" and w.psel == nil and not w.confirm and w._bandAsk == want and want ~= "UI_ZeD_Mods_NoModsZeD"
    end, function()
        local w = X.mW()
        return "page " .. tostring(w and w.page) .. ", picked " .. tostring(w and w.psel) .. ", the band \"" .. tostring(w and w._bandAsk) .. "\""
    end)
    after(200, MO(function(w)
        K.try("e: the Profiles page left", function() w:leaveProfiles() end)
        w.filter = "all"; w.sel = "ZeD_UI"; w.fsel = nil; w.dtab = "about"; w.dscroll = 0
    end))
    -- MM31: Homepage asks first (the game's question), openUrl stood in for; answered No
    after(400, MO(function(w)
        keep.m31 = nil
        if not K.spec(w, "homepage") then skip("e: Homepage's question (rp_mu_mods_homepage)", "no Homepage button for ZeD-GUI on this build"); return end
        keep.m31 = { opened = 0 }
        if not K.stub(_G, "openUrl", function() keep.m31.opened = keep.m31.opened + 1 end) then
            keep.m31 = nil
            skip("e: Homepage's question (rp_mu_mods_homepage)", "openUrl could not be stood in for, so the question is not opened")
            return
        end
        w.focusId = "homepage"
        local why = K.press(w, "homepage")
        if why ~= nil then check(false, "e: Homepage pressed", why) end
    end))
    X.shot("mods_homepage", "Homepage asks first: the game's question, the pad on No (MM31)", function()
        local w = X.mW()
        return keep.m31 ~= nil and K.up("mods") and w.confirm == "homepage" and w._bandAsk == getText("UI_mods_openModUrl") and w.focusId == "confirm:no"
    end, function()
        local w = X.mW()
        return "question " .. tostring(w and w.confirm) .. ", the band \"" .. tostring(w and w._bandAsk) .. "\", the pad on " .. tostring(w and w.focusId) .. ", opened " .. tostring(keep.m31 and keep.m31.opened)
    end)
    after(200, MO(function(w)
        if keep.m31 then
            if w.confirm == "homepage" then
                local why = K.press(w, "confirm:no")   -- (No only: never Yes)
                if why ~= nil then w:setConfirm(false) end
            end
            check(not w.confirm and keep.m31.opened == 0, "e: Homepage's question answered No, nothing opened", "opened " .. keep.m31.opened)
            K.unstub(_G, "openUrl")
        end
        -- the window as it opened, left the menu bar's way with nothing waiting (nothing accepted)
        local k = keep.mw
        if k then w.filter, w.hideInc, w.preset, w.sel, w.dtab = k.filter, k.hide, k.preset, k.sel, k.dtab end
        w.find:setText("")
        w:dirty()
        if w:changed() then note("e: a mod change was waiting: Undo changes"); pcall(function() w:revert() end) end
        MM.showView("main")
        if MM.view ~= "main" and w.confirm then w:setConfirm(false); MM.leaveRun(function() MM.showView("main") end) end
    end))
    waitFor(function() return keep.noMods or MM.view == "main" end, 3000, function(met)
        if keep.noMods then return end
        check(met and X.activeIds() == (keep.mw and keep.mw.ids), "e: Mods left the menu bar's way, the mods in the list as found (nothing accepted)", "view " .. tostring(MM.view))
        if not met then K.rescue() end
        K.errCheck("e: Mods")
    end)
end

-- =========================================================================================================
-- put back
function X.putBack()
    after(300, function()
        pcall(K.capStop)
        -- a question a part left open: shut, nothing answered
        pcall(function()
            local r = MM.root
            local fields = { "win", "optsWin", "modsWin", "loadWin", "newWin" }
            for _, rv in ipairs(MM.views or {}) do fields[#fields + 1] = rv.field end
            for _, f in ipairs(fields) do
                local w = r[f]
                if w and w.confirm and w.setConfirm then pcall(w.setConfirm, w, false) end
            end
        end)
        pcall(function() local w = X.oW(); if w and w.anyChanged and w:anyChanged() then note("put back: Options had a change waiting (never applied): Discard"); w:discardStay() end end)
        pcall(function() local w = K.win("workshop"); if w then w.unsaved = {}; w.confirm = false; w._leaveGo = nil; if keep.wsState then w._pickedLast, w.sel = keep.wsState.picked, keep.wsState.sel end end end)
        pcall(function() local w = K.win("wsdesc"); if w then w.confirm = false; w._leaveGo, w._leaveView = nil, nil end end)
        MM.wsEditor = nil
        pcall(function() if keep.ct and keep.ct.tb then keep.ct.tb.selected[1] = keep.ct.was end end)
        pcall(function() local w = X.mW(); if w and X.model() and w:changed() then note("put back: a mod change was waiting: Undo changes"); w:revert() end end)
        pcall(function() K.unstubFrom(0) end)
        keep.parked = nil
        pcall(function() Mouse.setCursorVisible(true) end)
        MM.forceGamepad = keep.pad0
        MM.ctx.open = nil
        pcall(K.rescue)
        if keep.opt0 then pcall(K.setAll, keep.opt0); pcall(function() St.applyThemeNow() end) end
        if keep.lite0 then K.style(2) end
    end)
    after(1200, function()
        -- the files as found (ZeD's own saves are done)
        keep.wrote = {}
        for _, f in ipairs(FILES) do
            local k = keep.files[f[1]]
            local now = K.readLines(f[1])
            if k and not K.same(now, k.lines) then
                if k.lines then K.writeLines(f[1], k.lines, f[2]); keep.wrote[#keep.wrote + 1] = f[1]
                elseif not K.empty(now) then K.writeLines(f[1], {}, f[2]); keep.wrote[#keep.wrote + 1] = f[1] .. " (emptied)" end
            end
        end
        if #keep.wrote > 0 then note("put back: written as found: " .. table.concat(keep.wrote, ", ")) end
        pcall(function() if keep.popup0 ~= nil then getCore():setModsPopupDone(keep.popup0) end end)
        for _, e in ipairs(keep.cons) do pcall(function() e:setVisible(true) end) end
        keep.cons = {}
    end)
    after(500, function()
        local d = K.diff(keep.opt0, K.snapAll())
        check(keep.opt0 ~= nil and #d == 0, "put back: every ZeD option as found (" .. K.count(keep.opt0) .. " options)", K.short(d))
        check((St.lite and St.lite() or false) == keep.lite0, "put back: Style as found", "Lite " .. tostring(St.lite and St.lite()))
        local bad = {}
        for _, f in ipairs(FILES) do
            local k = keep.files[f[1]]
            local now = K.readLines(f[1])
            if k and k.lines and not K.same(now, k.lines) then bad[#bad + 1] = f[1]
            elseif k and not k.lines and not K.empty(now) then bad[#bad + 1] = f[1] .. " (made)" end
        end
        check(#bad == 0, "put back: the menu's files under Zomboid/Lua as found (" .. #FILES .. " read at the start)", K.short(bad))
        check(#keep.stubs == 0 and keep.cap == nil and not keep.parked, "put back: every stand-in put back (functions, fields, the drawing hook, the pointer)", #keep.stubs .. " left")
        check(MM.forceGamepad == keep.pad0, "put back: MM.forceGamepad as found")
        check(K.wouldReset() == nil, "put back: the mod list in memory is the one running (no Lua reload waiting)", K.wouldReset())
        local q = false
        pcall(function() for _, v in ipairs({ "options", "mods", "load", "traits", "workshop", "wsdesc" }) do local w = K.win(v); if w and w.confirm then q = true end end end)
        check(MM.view == "main" and K.up("main") and MM.ctx.open == nil and not q and not (K.main() and K.main().confirm), "put back: the main window is up, no menu open, no question open", "view " .. tostring(MM.view))
        say("pictures: " .. #keep.shots .. " in Zomboid/Screenshots: " .. table.concat(keep.shots, " "))
    end)
    after(300, function()
        keep.zapFree = true
        K.freeZap()
        local z = MM._life and MM._life.zap
        if z then check(z.nextAt < 1e14, "put back: the lightning is let go") end
        local n = K.errs()
        if n ~= nil and keep.errs0 ~= nil then say("Lua errors counted during the run: " .. (n - keep.errs0)) end
    end)
end

-- =========================================================================================================
if not (MM and MM.root and St and MM.showView and MM.act) then
    after(100, function() S.fail = S.fail + 1; say("ERR ZeD's main menu is not up (no desk): nothing was done") end)
else
    X.start()
    X.desk()
    X.newGame()
    X.load()
    X.options()
    X.mods()
    mark()
    X.putBack()
end
after(300, function()
    say("end: " .. S.pass .. " pass, " .. S.fail .. " fail, " .. S.skips .. " skipped; " .. math.floor((getTimestampMs() - S.start) / 1000) .. " s; view=" .. tostring(MM and MM.view))
    say(S.fail > 0 and ("VERDICT FAIL " .. S.fail) or ("VERDICT PASS " .. S.pass))
end)
after(100, function() say("DONE") end)

local function tickFn()
    keep.frames = keep.frames + 1
    if MM and not keep.zapFree then pcall(K.holdZap) end
    local s = S.stages[S.si]
    if not s then Events.OnFETick.Remove(tickFn); return end
    local now = getTimestampMs()
    if S.markAt and S.si < S.markAt and now - S.start > S.maxMs then
        S.fail = S.fail + 1
        say("ERR out of time at stage " .. S.si .. " of " .. #S.stages .. ": on to the put-back")
        S.si = S.markAt; S.t0 = nil
        return
    end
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
