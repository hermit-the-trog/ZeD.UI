-- ZeDUI/tools/qa/mu_pics_order.lua  (Nov 28 2026, QA; tag mu_pics_order): MAIN MENU ONLY, pushed through the QA bridge.
-- The load order's picture for the director's 1.0 visual report (the rest of the menu's are mu_pics.lua): a full-screen
-- shot saved to Zomboid/Screenshots as rp_mu_order_keep.png. It needs two mods in use, so it runs on its own with
-- mu_two_mods.txt (LC93DemoStove, then ZeD-GUI). Built on mu_order.lua's harness and staging (MO40).
--   rp_mu_order_keep   the Mods screen's load order page after a move: B asks "Keep the new order?" (Keep, Discard
--                      changes, Cancel), the pad on Cancel (MO40, the director's pick). Answered Cancel (the page and
--                      the move stay), then the page left the Discard way (leaveOrder(false)): the order in use as found.
-- The state is read off the window's own model (its page, its question, its focus, the Cancel button's words) and
-- the window must stand still 20 frames before the shot; a state that never shows is a FAIL and no picture is taken.
-- NEVER pressed: Keep (it writes the order), Accept, Reload, Quit and restart, anything that reaches Steam, Done, the
-- Mods page's Back (it accepts: the screen is left the menu bar's way with nothing waiting), Reset Lua, openUrl.
-- What it puts back itself: the load order page left the Discard way; the load order and the list's pins, rules and
-- separators in memory as found (ZeD_ModOrder); every mod on or off as found (Undo changes should one be waiting);
-- the Mods window's tab, Hide incompatible and Find; every ZeD option (Style set to Full for the run when it was Lite,
-- and back); the pointer (parked off the window, the cursor hidden) and the debug console; the lightning let go. Files
-- under Zomboid/Lua kept line for line and written back when they changed: ModOptions.ini, ZeD_modsview.txt,
-- pz_modlist_settings.cfg, ZeD_modfolders.txt, ZeD_folder_colors.txt, ZeD_modfolders_spare.txt, ZeD_modprofiles.txt,
-- ZeD_modprofiles_spare.txt (a file that was not there and now holds words is emptied: Lua cannot delete a file).
--
-- Run (never while the game runs; the runner checks Lua/zedqa.lock itself), with $env:ZEDQA_NOSTEAM = "1" first:
--   pwsh ZeDUI/tools/qa/zedqa_menu_mods_run.ps1 -ModList ZeDUI/tools/qa/mu_two_mods.txt `
--        -Script ZeDUI/tools/qa/mu_pics_order.lua -Tag mu_pics_order -TimeoutSec 300
-- Lines: "ZEDQA mu_pics_order PASS ..." / "FAIL ..." / "SKIP ..." / "NOTE ..." / "PICTURE ..." / "ERR ...", then
-- "end: ...", "VERDICT PASS n" or "VERDICT FAIL n", then DONE from a later frame. grep "ZEDQA mu_pics_order".
local TAG = "mu_pics_order"
local MM = ZeD and ZeD.MainMenu
local St = ZeD and ZeD.Settings
local O = ZeD and ZeD.ModOrder
local S = { pass = 0, fail = 0, skips = 0, stages = {}, si = 1, maxMs = 200000, start = getTimestampMs() }
local keep = { stubs = {}, shots = {}, files = {}, cons = {}, still = 0 }
local K = {}
local X = {}
local FILES = { { "ModOptions.ini", "\r\n" }, { "ZeD_modsview.txt", "\n" }, { "pz_modlist_settings.cfg", "\n" }, { "ZeD_modfolders.txt", "\n" },
                { "ZeD_folder_colors.txt", "\n" }, { "ZeD_modfolders_spare.txt", "\n" }, { "ZeD_modprofiles.txt", "\n" },
                { "ZeD_modprofiles_spare.txt", "\n" } }

local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function skip(what, why) S.skips = S.skips + 1; say("SKIP " .. what .. " | " .. tostring(why)) end
local function note(s) say("NOTE " .. tostring(s)) end

-- ---- the stages, on the clock (as the mu_ scripts): after(ms, fn), waitFor(cond, maxMs, fn), mark()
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
function K.count(t) local n = 0; for _ in pairs(t or {}) do n = n + 1 end; return n end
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
function K.style(i)
    local o = St.lookStyleOption
    pcall(function() o:setValue(i) end)
    if o.onChange then pcall(o.onChange, o, i) end
end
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
-- stand-ins (mu_ljh's): a global the game gives Lua is replaced only when it is really there
function K.stub(t, k, fn)
    if type(t) ~= "table" then return false end
    local had = rawget(t, k)
    if t == _G and had == nil then return false end
    keep.stubs[#keep.stubs + 1] = { t = t, k = k, had = had }
    local ok = pcall(rawset, t, k, fn)
    if not ok then t[k] = fn end
    return rawget(t, k) == fn
end
function K.unstubFrom(n)
    for i = #keep.stubs, (n or 0) + 1, -1 do
        local s = keep.stubs[i]
        local ok = pcall(rawset, s.t, s.k, s.had)
        if not ok then pcall(function() s.t[s.k] = s.had end) end
        table.remove(keep.stubs, i)
    end
end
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
-- the pointer parked off the window (no hover wash in the picture), the cursor hidden; the debug console hidden
function K.park()
    K.stub(_G, "getMouseX", function() return -9000 end)
    K.stub(_G, "getMouseY", function() return -9000 end)
    pcall(function() Mouse.setCursorVisible(false) end)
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

-- ---- the Mods screen (mu_order's)
function K.W() return MM.root and MM.root.modsWin end
function K.up(view)
    local r = MM.root
    local w = r and ((view == "main" and r.win) or (view == "mods" and r.modsWin)) or nil
    return MM.view == view and w ~= nil and w:isVisible() and true or false
end
function K.model() return ModSelector and ModSelector.instance and ModSelector.instance.model end
function K.rows() local w = K.W(); local r = {}; if w then pcall(function() r = w:rows() end) end; return r end
function K.activated() local t = {}; pcall(function() local l = getActivatedMods(); for i = 0, l:size() - 1 do t[#t + 1] = tostring(l:get(i)) end end); return table.concat(t, ";") end
function K.activeList()
    local t = {}
    pcall(function() local l = K.model():getActiveMods():getMods(); for i = 0, l:size() - 1 do t[#t + 1] = tostring(l:get(i)) end end)
    return t
end
function K.activeIds() return table.concat(K.activeList(), ";") end
function K.wouldReset()
    local need = false
    pcall(function() need = ActiveMods.requiresResetLua(ActiveMods.getById("default")) end)
    if need then return "the mod list in memory is not the one running" end
    return nil
end
function K.spec(w, id)
    for _, s in ipairs((w and w._specs) or {}) do if s.id == id then return s end end
    return nil
end
function K.press(w, id)
    local s = K.spec(w, id)
    if not s then return "no control " .. id end
    if s.disabled then return id .. " is greyed" end
    if not s.fn then return id .. " does nothing" end
    local ok, e = pcall(s.fn)
    if not ok then return id .. ": " .. tostring(e) end
    return nil
end
function K.prompt() local p = nil; pcall(function() p = ZeD.Prompt.top() end); return p end
function K.rect(w)
    if not w then return "none" end
    local r = "?"
    pcall(function() r = math.floor(w:getAbsoluteX()) .. "," .. math.floor(w:getAbsoluteY()) .. " " .. math.floor(w:getWidth()) .. "x" .. math.floor(w:getHeight()) end)
    return r
end
-- the page's working copy cleared of pins, rules and separators, laid out from the mods in use (mu_order's K.clean)
function K.clean(w)
    local ids = K.activeList()
    w.oInfo = w:infoFor(K.model(), ids)
    w.oLo = O.copyLo(nil)
    w.order, w.oZone, w.oCarried, w.oSec = O.layout(ids, w.oInfo, w.oLo, false)
    w.oUndo, w.oOffHere, w.oSepSel, w.oHeldSel = {}, {}, nil, nil
    w.oSel, w.scroll, w.focusId = 1, 0, "orow:1"
    w:orderChanged()
    w._orderStart = table.concat(w.order or {}, ";")
    w._orderStartLo = ZeD_MMMods.orderLoSig and ZeD_MMMods.orderLoSig(w.oLo) or nil
end
-- a change still waiting undone (in memory, never accepted), the order page left the Discard way, then the menu bar's way
function K.unhold(w)
    w = w or K.W()
    if not w then return end
    pcall(function()
        if w.pick then w:closePicker(true) end
        if w.confirm then w:setConfirm(false) end
        if w.page == "order" or w.page == "maps" then w:leaveOrder(false) end
        if w.page == "profiles" then w:leaveProfiles() end
        if K.model() and w:changed() then note("Mods: a change was waiting on the way out: Undo changes first"); w:revert() end
    end)
end
function K.rescue()
    MM.ctx.open = nil
    if MM.view == "mods" then K.unhold(K.W()) end
    pcall(MM.showView, "main")
    if MM.view ~= "main" then pcall(MM.leaveRun, function() MM.showView("main") end) end
end
local function M(fn)
    return function(met)
        if keep.noMods then return end
        local w = K.W()
        if not (w and MM.view == "mods") then keep.noMods = true; check(false, "Mods: the screen stays up while it is walked", "view " .. tostring(MM.view)); return end
        return fn(w, met)
    end
end

-- the picture: want() holds and the window stands still 20 frames, then Zomboid/Screenshots/rp_mu_<name>.png
-- (off() true: the part was skipped or failed already, its own line said why: no picture, no second line)
function X.shot(name, what, want, proof, off)
    local gone = function() local g = false; if off then pcall(function() g = off() and true or false end) end; return g end
    waitFor(function()
        if gone() then return true end
        local ok = false
        pcall(function() ok = want() and true or false end)
        local sig = tostring(MM.view) .. " " .. K.rect(K.W()) .. " " .. tostring(K.W() and K.W().page)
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
        if ok then keep.shots[#keep.shots + 1] = file; say("PICTURE Zomboid/Screenshots/" .. file .. " | " .. what)
        else check(false, "picture " .. file .. " taken", tostring(e)) end
    end)
    after(1800, function() end)
end

-- =========================================================================================================
function X.start()
    after(100, function()
        keep.errs = K.errs()
        keep.errs0 = keep.errs
        keep.opt0 = K.snapAll()
        for _, f in ipairs(FILES) do keep.files[f[1]] = { lines = K.readLines(f[1]), eol = f[2] } end
        keep.mods0 = K.activated()
        keep.pad0 = MM.forceGamepad
        keep.lite0 = St.lite and St.lite() or false
        pcall(function() keep.popup0 = getCore():isModsPopupDone() end)
        say("as found: " .. K.count(keep.opt0) .. " options, Style " .. (keep.lite0 and "Lite" or "Full") .. ", view " .. tostring(MM.view) .. ", screen "
            .. getCore():getScreenWidth() .. "x" .. getCore():getScreenHeight() .. ", mods in use " .. keep.mods0)
        check(MM.openMods and O and O.layout and O.copyLo and ZeD_MMMods and ZeD_MMMods.enterOrder and true or false, "SETUP: the Mods screen and its load order page are loaded")
    end)
    waitFor(function()
        local m = K.ms()
        return m ~= nil and not MM.waking and not (MM.poweringOn and MM.poweringOn()) and (m.delay or 0) <= 0 and MM.root:isVisible()
    end, 30000, function(met)
        check(met, "SETUP: the desk is awake (powered on, the fade-in over)", "waking " .. tostring(MM.waking))
    end)
    after(1500, function()
        if MM.view ~= "main" then note("SETUP: the desk had the " .. tostring(MM.view) .. " view up at the start: back to the main window, nothing answered"); MM.showView("main") end
        if keep.lite0 then note("SETUP: Style was Lite: set to Full for the picture, put back at the end"); K.style(1) end
        K.park()
        K.hideConsole()
    end)
    after(300, function()
        MM.ctx.open = nil
        K.try("Mods: opening", MM.openMods)
    end)
    waitFor(function() return K.prompt() ~= nil or (K.up("mods") and #K.rows() > 0) end, 10000, function() end)
    after(400, function()
        local p = K.prompt()
        if p and p._zedModsNag and p.ok then note("Mods: the About mods note came up on this visit: its OK"); pcall(function() p:press(p.ok) end) end
    end)
    waitFor(function() return K.up("mods") and #K.rows() > 0 and K.prompt() == nil end, 6000, function(met)
        if not check(met, "Mods: the screen opens with its list", "view " .. tostring(MM.view) .. ", rows " .. #K.rows()) then keep.noMods = true; K.rescue(); return end
        local w = K.W()
        keep.filter0, keep.hide0 = w.filter, w.hideInc
        w.hideInc = false
        w.filter = "all"
        w.find:setText("")
        w:dirty()
        keep.ids0 = K.activeIds()
        keep.idsList0 = K.activeList()
        keep.key = O.listKey(K.model())
        keep.lo0 = O.getLo(keep.key)
        say("Mods: " .. #keep.idsList0 .. " in use (" .. keep.ids0 .. ")")
    end)
end

-- =========================================================================================================
-- MO40: a move, then B: "Keep the new order?", the pad on Cancel (Keep is never pressed)
function X.keepQ()
    after(300, M(function(w)
        keep.m40 = nil
        if w.page ~= "list" then w:leaveOrder(false) end
        K.try("the load order page opened", function() w:enterOrder("order") end)
        if w.page ~= "order" then check(false, "MO40: the load order page opens", tostring(w.page)); return end
        -- a move on the page as it opened; a page whose pins hold the first row is laid out clean first (its working
        -- copy only: left the Discard way, nothing kept)
        if #(w.order or {}) >= 2 then w:orderSelectAt(1, false); w:move(1) end
        if not w:orderMoved() and #(w.order or {}) >= 2 then
            note("MO40: the page's first row did not move as it opened (a pin or rule holds it): laid out clean, moved again")
            K.clean(w)
            w:orderSelectAt(1, false)
            w:move(1)
        end
        if not w:orderMoved() then
            skip("MO40: Keep the new order? (rp_mu_order_keep)", "fewer than two mods in use on the page: no move to make (" .. #(w.order or {}) .. " rows)")
            w:leaveOrder(false)
            return
        end
        w:joyB()
        keep.m40 = { page = w.page, c = w.confirm, f = w.focusId }
    end))
    X.shot("order_keep", "the load order page after a move: B asks Keep the new order?, the pad on Cancel (MO40)", function()
        local w = K.W()
        local no = K.spec(w, "confirm:no")
        return keep.m40 ~= nil and K.up("mods") and w.page == "order" and w.confirm == "orderkeep" and w.focusId == "confirm:no"
            and no ~= nil and no.text == ZeD.btnCase(getText("UI_btn_cancel")) and K.spec(w, "confirm:yes") ~= nil and K.spec(w, "confirm:discard") ~= nil
    end, function()
        local w = K.W()
        local yes, dis, no = K.spec(w, "confirm:yes"), K.spec(w, "confirm:discard"), K.spec(w, "confirm:no")
        return "page " .. tostring(w and w.page) .. ", question " .. tostring(w and w.confirm) .. ", the pad on " .. tostring(w and w.focusId) .. "; the band \"" .. tostring(w and w._bandAsk)
            .. "\": " .. tostring(yes and yes.text) .. ", " .. tostring(dis and dis.text) .. ", " .. tostring(no and no.text) .. "; the order shown " .. table.concat((w and w.order) or {}, ";")
    end, function() return keep.noMods or keep.m40 == nil end)
    after(250, M(function(w)
        if not keep.m40 then return end
        -- Cancel: the page and the move stay; then the page left the Discard way (never Keep)
        local why = "no question open"
        if w.confirm == "orderkeep" then why = K.press(w, "confirm:no") end
        check(why == nil and w.page == "order" and not w.confirm and w:orderMoved(), "MO40: Cancel stays on the page with the move",
            tostring(why) .. "; page " .. tostring(w.page) .. ", question " .. tostring(w.confirm))
        if w.confirm then w:setConfirm(false) end
        if w.page == "order" then w:leaveOrder(false) end
    end))
    after(300, M(function(w)
        check(w.page == "list" and not w.confirm and K.activeIds() == keep.ids0, "MO40: the page left the Discard way: the order in use as it was",
            "page " .. tostring(w.page) .. ", in use " .. K.activeIds())
        K.errCheck("MO40: the load order page")
    end))
end

-- =========================================================================================================
function X.putBack()
    after(300, function()
        pcall(function()
            local w = K.W()
            if not w then return end
            if w.pick then w:closePicker(true) end
            if w.confirm then w:setConfirm(false) end
            if w.page == "order" or w.page == "maps" then w:leaveOrder(false) end
            if w.page == "profiles" then w:leaveProfiles() end
        end)
        MM.ctx.open = nil
        pcall(function() local w = K.W(); if w and K.model() and w:changed() then note("put back: a mod was left changed in the Mods list: Undo changes"); w:revert() end end)
        pcall(function() local w = K.W(); if w and keep.idsList0 and K.activeIds() ~= keep.ids0 then note("put back: the load order in memory differed: put back"); w:saveOrder(keep.idsList0) end end)
        pcall(function() if keep.key and keep.lo0 then O.putLo(keep.key, keep.lo0, false) end end)
        pcall(function() local w = K.W(); if w and keep.filter0 ~= nil then w.filter, w.hideInc = keep.filter0, keep.hide0; w.find:setText(""); w:dirty() end end)
        MM.forceGamepad = keep.pad0
        -- left the menu bar's way with nothing waiting (Back would accept)
        pcall(K.rescue)
    end)
    waitFor(function() return MM.view == "main" end, 4000, function(met) if not met then K.rescue() end end)
    after(1200, function()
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
        pcall(function() O.load() end)
        pcall(function() if keep.popup0 ~= nil then getCore():setModsPopupDone(keep.popup0) end end)
        pcall(function() K.unstubFrom(0) end)
        pcall(function() Mouse.setCursorVisible(true) end)
        for _, e in ipairs(keep.cons) do pcall(function() e:setVisible(true) end) end
        keep.cons = {}
        if keep.opt0 then pcall(K.setAll, keep.opt0); pcall(function() St.applyThemeNow() end) end
        if keep.lite0 then K.style(2) end
    end)
    after(500, function()
        local d = K.diff(keep.opt0, K.snapAll())
        check(keep.opt0 ~= nil and #d == 0, "put back: every ZeD option as found (" .. K.count(keep.opt0) .. " options)", K.short(d))
        local bad = {}
        for _, f in ipairs(FILES) do
            local k = keep.files[f[1]]
            local now = K.readLines(f[1])
            if k and k.lines and not K.same(now, k.lines) then bad[#bad + 1] = f[1]
            elseif k and not k.lines and not K.empty(now) then bad[#bad + 1] = f[1] .. " (made)" end
        end
        check(#bad == 0, "put back: the Mods screen's files under Zomboid/Lua as found", K.short(bad))
        check(#keep.stubs == 0, "put back: every stand-in put back (the pointer)", #keep.stubs .. " left")
        check(K.activated() == keep.mods0, "put back: the mods in use are the ones found")
        check(K.wouldReset() == nil, "put back: the mod list in memory is the one running (no Lua reload waiting)", K.wouldReset())
        local w = K.W()
        check(MM.view == "main" and K.up("main") and MM.ctx.open == nil and not (w and w.confirm), "put back: the main window is up, no menu or question open", "view " .. tostring(MM.view))
        say("pictures: " .. #keep.shots .. " in Zomboid/Screenshots: " .. table.concat(keep.shots, " "))
    end)
    after(300, function()
        keep.zapFree = true
        K.freeZap()
        local n = K.errs()
        if n ~= nil and keep.errs0 ~= nil then say("Lua errors counted during the run: " .. (n - keep.errs0)) end
    end)
end

-- =========================================================================================================
if not (MM and MM.root and St and MM.showView and O) then
    after(100, function() S.fail = S.fail + 1; say("ERR ZeD's main menu or the mod manager's models are not up: nothing was done") end)
else
    X.start()
    X.keepQ()
    mark()
    X.putBack()
end
after(300, function()
    say("end: " .. S.pass .. " pass, " .. S.fail .. " fail, " .. S.skips .. " skipped; " .. math.floor((getTimestampMs() - S.start) / 1000) .. " s; view=" .. tostring(MM and MM.view))
    say(S.fail > 0 and ("VERDICT FAIL " .. S.fail) or ("VERDICT PASS " .. S.pass))
end)
after(100, function() say("DONE") end)

local function tickFn()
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
