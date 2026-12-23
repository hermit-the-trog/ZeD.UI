-- ZeDUI/tools/qa/fm_mods.lua  (Dec 22 2026, QA; tag fm_mods): at the main menu, no player and no kit.
-- Presses the fixes of Dec 22 2026 in the Mods screen (the lot mods: c32, c33, c36 and c37): the scan, the list, Sort by
-- kind, a folder's box, the color palette by controller, the Sandbox tab, a pasted profile, the load order page, a save's and
-- a new game's list, file picks. Each check begins with its id; the line over it says what the old code did.
-- Two checks (mods-1 and mods-2) are of findings of the read of the fixes, mended since.
-- Run: zedqa_menu_mods_run.ps1 -ModList zed_only_mods.txt -Script fm_mods.lua -Tag fm_mods ; grep "ZEDQA fm_mods".
-- It wants ZeD-GUI alone on, and a few more mods installed and off (it finds them itself).
-- Accept is stood in for through the whole run, so no list, save or server is written. Puts back: the mods that are on and
-- their order, the stars, the profiles, the folders file, the tab and the sort, every function stood in for.
local TAG = "fm_mods"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local MM = ZeD and ZeD.MainMenu
local O = ZeD and ZeD.ModOrder
local F = ZeD and ZeD.ModFolders
local MS = ZeD and ZeD.ModScan
local P = ZeD and ZeD.ModPicks
if getPlayer() ~= nil or not (MM and O and F and MS and P and ZeD_MMMods and ZeD_MMOptions and MM.act and MM.act.mods) then
    say("FAIL set-up: the main menu with ZeD-GUI on"); say("VERDICT FAIL 1"); say("DONE")
    return
end
local HELPER, OWN = "ZeD_Picks", "ZeD_UI"
local TESTF, PNAME, SAVE = "ZeDQA_ModFolders.cfg", "ZeDQA fm paste", "Sandbox/ZeDQA_fm"
local S = { pass = 0, fail = 0, skips = 0, frames = 0, stages = {}, si = 1, maxMs = 230000, start = getTimestampMs(), accepts = 0, free = {} }
local keep, K, X = {}, {}, {}

local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function skip(id, why) S.skips = S.skips + 1; say("SKIP " .. id .. " | " .. tostring(why)) end
local function note(s) say("NOTE " .. tostring(s)) end
-- a stage: after(ms, fn) runs fn once that time has passed and three frames were drawn; waitFor(cond, most, fn) runs
-- fn(met) as soon as the condition holds, or when its time is up
local function after(ms, fn) S.stages[#S.stages + 1] = { ms = ms, fn = fn } end
local function waitFor(cond, maxMs, fn) S.stages[#S.stages + 1] = { ms = maxMs, cond = cond, fn = fn } end

-- ----------------------------------------------------------------------------
-- Stand-ins: a name and the function that takes it off. Each part begins by taking off what an earlier one left standing
-- (K.whole: those of the whole run), so a part that breaks off leaves nothing behind.
-- ----------------------------------------------------------------------------
K.backs, K.names = {}, {}
K.whole = { ["accept"] = true, ["the folders file"] = true, ["the simple view"] = true, ["the note about mods"] = true }
function K.stand(name, back) K.backs[name] = back; K.names[#K.names + 1] = name end
function K.unstand(name)
    local b = K.backs[name]
    K.backs[name] = nil
    if b then b() end
end
function K.unstandAll(all)
    for i = #K.names, 1, -1 do
        local n = K.names[i]
        if K.backs[n] and n ~= "the note about mods" and (all or not K.whole[n]) then
            local ok, e = pcall(K.unstand, n)
            if not ok then S.fail = S.fail + 1; say("ERR putting back " .. n .. ": " .. tostring(e)) end
        end
    end
end

-- ----------------------------------------------------------------------------
-- Small helpers
-- ----------------------------------------------------------------------------
function K.b(v) return v and "yes" or "no" end
function K.but(why) return why and ("; " .. tostring(why)) or "" end
function K.jlist(l) local t = {}; if l then for i = 0, l:size() - 1 do t[#t + 1] = tostring(l:get(i)) end end; return t end
function K.join(t) return table.concat(t or {}, ";") end
function K.count(t) local n = 0; for _ in pairs(t or {}) do n = n + 1 end; return n end
function K.rgb(c) if not c then return "none" end; return string.format("%.1f %.1f %.1f", c.r or -1, c.g or -1, c.b or -1) end
function K.near(c, r, g, b)
    return c ~= nil and math.abs((c.r or -1) - r) < 0.02 and math.abs((c.g or -1) - g) < 0.02 and math.abs((c.b or -1) - b) < 0.02
end
function K.ms() return MainScreen and MainScreen.instance end
function K.W() return MM.root and MM.root.modsWin end
function K.model() return ModSelector and ModSelector.instance and ModSelector.instance.model end
function K.activeList() local m = K.model(); return m and K.jlist(m:getActiveMods():getMods()) or {} end
function K.favs() local t, m = {}, K.model(); for id, d in pairs(m and m.mods or {}) do if d.favorite then t[#t + 1] = id end end; return O.sort(t) end
function K.presetNames() local t, m = {}, K.model(); for n in pairs(m and m.presets or {}) do t[#t + 1] = n end; return O.sort(t) end
function K.isOn(id) local m = K.model(); local d = m and m.mods[id]; return d ~= nil and d.isActive == true end
function K.onCount(ids) local n = 0; for _, id in ipairs(ids) do if K.isOn(id) then n = n + 1 end end; return n end
-- a control of the frame drawn last: by its id among the buttons and rows (_specs) or the places a click lands on (_hits)
function K.spec(w, id) for _, s in ipairs((w and w._specs) or {}) do if s.id == id then return s end end; return nil end
function K.hit(w, id) for _, h in ipairs((w and w._hits) or {}) do if h.id == id then return h end end; return nil end
-- pressed as a click or A presses it, by its own function; nil, or why it was not
function K.run(s, id)
    if not s then return "no control " .. id end
    if s.disabled then return id .. " is greyed" end
    if not s.fn then return id .. " does nothing" end
    local ok, e = pcall(s.fn)
    if not ok then return id .. ": " .. tostring(e) end
    return nil
end
function K.press(w, id) return K.run(K.spec(w, id), id) end
function K.tap(w, id) return K.run(K.hit(w, id), id) end
-- a mod's row clicked (its click's own handler; a second click soon after would be a double click, so none is kept)
function K.pick(w, id)
    local d = K.model().mods[id]
    if not d then return "no record of " .. tostring(id) end
    w._lastClick, w.fsel, w.msel = nil, nil, nil
    w:clickRow(d)
    return nil
end
-- the changes of a part undone (Undo changes pressed), this mod off, ZeD-GUI picked
function K.undo(w, id)
    local m = K.model()
    if w:changed() and K.press(w, "revert") then w:revert() end
    local d = m.mods[id]
    if d and d.isActive then m:forceActivateMods(d.modInfo, false) end
    w.sel = OWN
end
-- a line of the open menu, as the pull-down runs it
function K.choose(text)
    if MM.ctx.open then
        for _, it in ipairs((MM.popup and MM.popup.items) or {}) do
            if type(it) == "table" and it.text == text and not it.disabled then MM.ctx.open = nil; it.fn(); return nil end
        end
    end
    return "no line \"" .. tostring(text) .. "\" in the menu (" .. tostring(MM.ctx.open) .. ")"
end
-- the middle of a list entry on the screen, and a right-click there through the glass over the desk
function K.spot(w, e)
    local L = w._list
    return w:getAbsoluteX() + L.x + ZeD.T.px(60), w:getAbsoluteY() + L.y + e.y - (w.scroll or 0) + math.floor(e.h / 2)
end
function K.rclick(w, sx, sy)
    MM.ctx.open = nil
    local g = MM.root.glass
    if not g or (MM.blocked and MM.blocked()) then w:rightClick(sx, sy); return "by the window's own handler" end
    g:onRightMouseUp(sx - g:getAbsoluteX(), sy - g:getAbsoluteY())
    return "through the desk's glass"
end
-- the Mods screen is up on its list, drawn at least once
function K.up()
    local w, m = K.W(), K.model()
    return MM.view == "mods" and w ~= nil and w:isVisible() and w.page == "list" and m ~= nil and #(m.sortedMods or {}) > 0
        and K.spec(w, "accept") ~= nil
end
-- back to the list page with nothing open
function K.home()
    MM.ctx.open = nil
    local w = K.W()
    if not (w and MM.view == "mods") then return end
    w._palette = nil
    if w.confirm then w:setConfirm(false) end
    if w.page == "order" or w.page == "maps" then w:leaveOrder(false) end
    if w.page == "profiles" then w:leaveProfiles() end
    w.sepMatchActive = nil
end
function K.toMain()
    K.home()
    if MM.view ~= "main" then MM.leaveRun(function() MM.showView("main") end) end
end
-- the player's own list as it was, and the model looking at it again
function K.restoreOwn()
    local m, def = K.model(), ActiveMods.getById("default")
    if m then m.isNewGame = false; m.loadGameFolder = nil; m.isServerSettingsMods = false end
    local l = def:getMods()
    l:clear()
    for _, id in ipairs(keep.own0 or {}) do l:add(id) end
    ActiveMods.getById("currentGame"):copyFrom(def)
end
-- a made-up save's list on the screen, as Load opens it: these mods in this order, these separators; in memory only
function K.openSave(ids, lo)
    local inst, m = ModSelector.instance, K.model()
    local l = ActiveMods.getById("currentGame"):getMods()
    l:clear()
    for _, id in ipairs(ids) do l:add(id) end
    m.isNewGame, m.isServerSettingsMods, m.loadGameFolder = false, false, SAVE
    local key = O.listKey(m)
    K.stand("a save's list", function()
        O.entries()[key] = nil
        O.gen = O.gen + 1
        K.toMain()
        K.restoreOwn()
    end)
    if lo then O.putLo(key, lo, false) end
    inst:setVisible(true)            -- (the game's own screen asked for: ZeD's comes up instead, as from Load)
    inst:reloadMods()
end
-- a mod the run may turn on for a moment: off, able to run, needs nothing, clashes with nothing
function K.isFree(w, d, helper)
    local id = d.modId
    if id == OWN or id == "ModTemplate" or id == helper or id == HELPER or d.category == "map" then return false end
    if d.isActive or not d.isAvailable or d.isIncompatible or K.count(d.incompatibleWith) > 0 or w:problemNow(d) then return false end
    local r = d.modInfo:getRequire()
    return r == nil or r:size() == 0
end
-- made-up mods for the load order page (as mu_order.lua makes them), and what a list keeps of its order
function K.fakeOne(id, name) return { name = name, req = {}, after = {}, before = {}, installed = true, hay = string.lower(name .. " " .. id) } end
function K.lo(seps, top) return { first = {}, last = {}, rules = {}, top = top or {}, seps = seps or {} } end
-- the load order page's working copy with them
function K.stage(w, ids, I, lo)
    if w.pick then w:closePicker(true) end
    if w.confirm then w:setConfirm(false) end
    MM.ctx.open = nil
    w.find:setText("")
    lo = lo or K.lo()
    w.oInfo, w.oLo = I, lo
    w.order, w.oZone, w.oCarried, w.oSec = O.layout(ids, I, lo, false)
    w.oUndo, w.oOffHere = {}, {}
    w.oSepSel, w.oHeldSel = nil, nil
    w.oSel, w.scroll, w.focusId, w.note, w.oDscroll = 1, 0, "orow:1", nil, 0
    w:orderChanged()
end

-- a stage that needs the Mods screen up; fn(w, met). X.over: the part was left out, or its set-up failed
local function M(fn)
    return function(met)
        if S.dead or X.over then return end
        local w = K.W()
        if MM.view ~= "mods" or not w then
            if not X.lost then X.lost = true; check(false, "set-up: the Mods screen stays up", "view " .. tostring(MM.view)) end
            return
        end
        fn(w, met)
    end
end
-- a part begins on the list page with nothing of an earlier part standing
local function part(fn)
    after(60, function()
        if S.dead then return end
        K.unstandAll(false)
        K.home()
        X.why, X.over = nil, false
    end)
    fn()
end

-- ----------------------------------------------------------------------------
-- The screen opened, and the scan of the mods' files (c36-B8)
-- ----------------------------------------------------------------------------
local function partOpen()
    local function deskUp()
        local m = K.ms()
        return m ~= nil and MM.root ~= nil and not MM.waking and not MM.poweringOn() and (m.delay or 0) <= 0 and MM.root:isVisible()
    end
    waitFor(deskUp, 30000, function() end)
    after(1500, function() end)                 -- (it may only have begun to wake: asked again after a moment)
    waitFor(deskUp, 30000, function(met)
        if not met then
            S.dead = true
            check(false, "set-up: the main menu's desk is up", "view " .. tostring(MM.view) .. ", waking " .. K.b(MM.waking))
            return
        end
        keep.errs = getLuaDebuggerErrorCount and getLuaDebuggerErrorCount() or nil
        keep.pad0, keep.file = MM.forceGamepad, F.FILE
        keep.own0 = K.jlist(ActiveMods.getById("default"):getMods())
        if MM.view ~= "main" then MM.leaveRun(function() MM.showView("main") end) end
        -- the game's note about mods comes up once a computer and would lie over the screen
        if not getCore():isModsPopupDone() then
            getCore():setModsPopupDone(true)
            K.stand("the note about mods", function() getCore():setModsPopupDone(false) end)
        end
        -- folders in a file of our own (its own spare too), empty to begin with
        F.FILE = TESTF
        K.stand("the folders file", function() F.writeLines({}, TESTF); F.FILE = keep.file; F.load() end)
        F.writeLines({}, TESTF)
        F.load()
        -- what the scan asks for, counted; the real function still answers
        local list = listFilesInModDirectory
        X.dirs = {}
        listFilesInModDirectory = function(id, dir)
            local d = tostring(dir)
            if string.sub(d, 1, 10) == "media/lua/" then X.dirs[d] = (X.dirs[d] or 0) + 1 end
            return list(id, dir)
        end
        K.stand("the scan's folders", function() listFilesInModDirectory = list end)
        if MS.res.startedAt then MS.start() end    -- (scanned already this session: afresh)
        MM.act.mods()
    end)
    waitFor(K.up, 15000, function(met)
        if S.dead then return end
        if not met then S.dead = true; check(false, "set-up: Mods opens from the main menu", "view " .. tostring(MM.view)); return end
        local w, m = K.W(), K.model()
        w.accept = function() S.accepts = S.accepts + 1 end
        K.stand("accept", function() w.accept = nil end)
        if w:simple() then
            w.simple = function() return false end
            K.stand("the simple view", function() w.simple = nil end)
        end
        keep.filter, keep.hide, keep.sort, keep.dtab = w.filter, w.hideInc, w.sort, w.dtab
        w.filter, w.hideInc = "all", false
        if w.nextSort then w.sort = "name" end
        w._rowsC = nil
        keep.favs0, keep.presets0 = K.join(K.favs()), K.join(K.presetNames())
        local helper = O.helperId()
        for _, d in ipairs(m.sortedMods) do
            if #S.free < 4 and K.isFree(w, d, helper) then S.free[#S.free + 1] = d.modId end
        end
        note((w.nextSort and "with Sort (1.2)" or "without Sort (the stable line)") .. "; on: " .. K.join(keep.own0) .. "; installed: " .. #m.sortedMods
            .. "; off and free to use: " .. K.join(S.free))
    end)
    waitFor(function() return S.dead or MS.res.done == true end, 45000, function(met)
        if S.dead then return end
        K.unstand("the scan's folders")
        local a, b = X.dirs["media/lua/client/ZeD"] or 0, X.dirs["media/lua/client/zed"] or 0
        -- before: the scan asked for "media/lua/client/zed", a folder a Linux disk does not have
        check(met and a > 0 and b == 0, "c36-B8 the scan asks for a mod's folder by its true name",
            "client/ZeD asked " .. a .. " times, client/zed " .. b .. " times, " .. K.count(X.dirs) .. " folders in all, scan done " .. K.b(MS.res.done))
    end)
end

-- ----------------------------------------------------------------------------
-- The list while nothing changes (c32-S2), and the About tab's turn-off line (c33-S2, c36-S1)
-- ----------------------------------------------------------------------------
local function partRows()
    after(200, M(function(w)
        X.rows, X.inc = w:rows(), K.model().incompatibles
    end))
    after(1400, M(function(w)
        local now, inc = w:rows(), K.model().incompatibles
        -- before: half a second after it was made the list was made again, twice a second for as long as the screen was up
        check(now == X.rows, "c32-S2 the list's rows stand while nothing changes",
            "after 1.4 s the same list " .. K.b(now == X.rows) .. ", " .. #now .. " rows, the game walked its mods meanwhile " .. K.b(inc ~= X.inc))
    end))
end

-- ZeD-GUI picked, with a second mod on beside it (so there is one to be asked what it needs)
local function partTurnOff()
    after(80, M(function(w)
        X.a, X.f0 = S.free[1], nil
        w.dtab, w.dscroll = "about", 0
        X.whyOn = X.a and K.pick(w, X.a) or nil
    end))
    after(150, M(function(w)
        if X.a then X.whyOn = X.whyOn or K.press(w, "toggle") end
    end))
    after(300, M(function(w)
        X.on2 = X.a ~= nil and K.isOn(X.a)
        X.why = K.pick(w, OWN)
        local SF = ZeD.ModSafety
        local was = SF.forTurnOff
        X.asked, X.req = 0, 0
        SF.forTurnOff = function(m, d)
            X.asked = X.asked + 1
            local o = X.on2 and m.mods[X.a]
            if not o or o == d then return was(m, d) end
            -- (for this one call the second mod's record answers through a table that counts)
            local real = o.modInfo
            o.modInfo = { getRequire = function() X.req = X.req + 1; return real:getRequire() end }
            local ok, r = pcall(was, m, d)
            o.modInfo = real
            if not ok then error(r) end
            return r
        end
        K.stand("the turn-off count", function() SF.forTurnOff = was end)
        w:dirty()
        X.f0 = S.frames
    end))
    -- (counted over 30 drawn frames, however long the game takes for them)
    waitFor(function() return S.dead or not X.f0 or S.frames - X.f0 >= 30 end, 6000, M(function(w)
        local frames = S.frames - X.f0
        K.unstand("the turn-off count")
        -- before: the walk over every mod that is on ran again for each frame the About tab was drawn
        check(X.why == nil and w.dtab == "about" and frames >= 10 and X.asked >= 1 and X.asked <= 2,
            "c33-S2 the About tab works out what turning a mod off does once, not every frame",
            X.asked .. " times in " .. frames .. " frames, tab " .. tostring(w.dtab) .. ", mod " .. tostring(w.sel) .. K.but(X.why))
        if not X.a then skip("c36-S1", "no installed mod that is off and free to use"); return end
        -- before: each mod that is on was asked what it needs, and all of them again for every mod found that needs the picked one
        check(X.whyOn == nil and X.on2 and X.asked >= 1 and X.req == 0, "c36-S1 the About tab does not ask every mod that is on what it needs",
            X.a .. ", on beside " .. OWN .. " " .. K.b(X.on2) .. ", asked " .. X.req .. " times while the line was worked out " .. X.asked .. " times" .. K.but(X.whyOn))
    end))
    after(150, M(function(w) if X.a then K.undo(w, X.a) end end))
end

-- ----------------------------------------------------------------------------
-- Sort by kind (c32-B2, c32-B3; 1.2 only)
-- ----------------------------------------------------------------------------
local function partKinds()
    -- a list of the game's records (the sorts of names and paths do not count)
    local function records(t) return type(t) == "table" and type(t[1]) == "table" and t[1].modId ~= nil and t[1].modInfo ~= nil end
    after(80, M(function(w)
        if not (w.nextSort and ZeD.ModKinds) then
            skip("c32-B2", "no Sort here (the stable line)"); skip("c32-B3", "no Sort by kind here (the stable line)")
            X.over = true
            return
        end
        local ts, os = table.sort, O.sort
        X.ts, X.os = 0, 0
        table.sort = function(t, f)
            if records(t) then X.ts = X.ts + 1 end
            if f then return ts(t, f) end
            return ts(t)
        end
        O.sort = function(t, f)
            if records(t) then X.os = X.os + 1 end
            return os(t, f)
        end
        K.stand("the two sorts", function() table.sort = ts; O.sort = os end)
        X.why = K.press(w, "sort")
    end))
    after(300, M(function(w)
        K.unstand("the two sorts")
        -- before: the game's own table.sort put the mods in order, slowest when they are nearly in order already
        check(X.why == nil and w:sortMode() == "kind" and X.ts == 0 and X.os >= 1, "c32-B2 Sort puts the mods in order without the game's table.sort",
            "sorted by " .. tostring(w:sortMode()) .. "; the game's sort ran " .. X.ts .. " times over the mods, ZeD's " .. X.os .. " times" .. K.but(X.why))
    end))
    waitFor(function() local w = K.W(); return X.over or S.dead or (w._rowsC ~= nil and w._rowsC.known == true) end, 20000, M(function(w, met)
        if not met then note("not every mod's kind was read in 20 s: the rows may still move") end
        local v = w:kindView()
        X.e = nil
        for i = #v.ents, 1, -1 do
            local e = v.ents[i]
            -- (the old way: the row's height alone, as if there were no headings)
            if not X.e and e.k == "mod" and v.rows[math.floor((e.y + e.h / 2) / e.h) + 1] ~= e.d then X.e = e end
        end
        if X.e then w._fScrollTo = X.e.sid end
    end))
    after(150, M(function(w)
        local v = w:kindView()
        local e = X.e and v.at[X.e.sid] and v.ents[v.at[X.e.sid]]
        if not e then check(false, "c32-B3 set-up: a row under a heading", #v.ents .. " entries, wanted " .. tostring(X.e and X.e.sid)); return end
        local old = v.rows[math.floor((e.y + e.h / 2) / e.h) + 1]
        w.msel = nil
        local sx, sy = K.spot(w, e)
        local how = K.rclick(w, sx, sy)
        -- before: the row was taken by its height alone, so another mod's menu opened, or none
        check(MM.ctx.open == "modFolder" and w.sel == e.d.modId, "c32-B3 Sort by kind: a right-click on a mod opens that mod's menu",
            "row " .. tostring(e.d.modId) .. ", picked " .. tostring(w.sel) .. ", menu " .. tostring(MM.ctx.open) .. ", by height alone "
            .. tostring(old and old.modId) .. ", " .. how)
        MM.ctx.open = nil
        w.scroll = 0
    end))
    after(150, M(function(w)
        local v = w:kindView()
        local e, sel = v.ents[1], w.sel
        if not (e and e.k == "kind") then check(false, "c32-B3 set-up: a heading first in the list", "the first entry is " .. tostring(e and e.k)); return end
        local sx, sy = K.spot(w, e)
        local how = K.rclick(w, sx, sy)
        -- before: the menu of the first mod under the heading opened
        check(MM.ctx.open == nil and w.sel == sel, "c32-B3 Sort by kind: a right-click on a heading opens nothing",
            "heading " .. tostring(e.name) .. ", menu " .. tostring(MM.ctx.open) .. ", picked before " .. tostring(sel) .. ", now " .. tostring(w.sel) .. ", " .. how)
        MM.ctx.open = nil
    end))
    after(80, M(function(w)
        -- (Sort goes round its four orders: on to the one it had)
        for _ = 1, 5 do
            if (w.sort or "name") ~= (keep.sort or "name") then K.press(w, "sort") end
        end
        w.scroll = 0
    end))
end

-- ----------------------------------------------------------------------------
-- A color option's palette by controller (c33-B2): opened on a made-up option, as A on its row opens it
-- ----------------------------------------------------------------------------
local function partPalette()
    local function at(w) return w._palette and w._palette.at end
    after(80, M(function(w)
        MM.ctx.open, MM.deskAt, MM.deskBack = nil, nil, nil
        MM.forceGamepad = true
        K.stand("the controller", function() MM.forceGamepad = keep.pad0 end)
        X.row = { kind = "color", control = { backgroundColor = { r = 1, g = 1, b = 1, a = 1 } } }
        ZeD_MMOptions.activateRow(w, X.row)
        local a0 = at(w)
        MM.joyDir(K.ms(), "right")
        local a1 = at(w)
        MM.joyDir(K.ms(), "down")
        local a2 = at(w)
        X.palOk = a0 == 1 and a1 == 2 and a2 == 16
        -- before: the D-pad moved the focus on the window behind the palette, which had no cursor
        check(X.palOk, "c33-B2 the D-pad moves the cursor in a color option's palette",
            "opened on " .. tostring(a0) .. ", right to " .. tostring(a1) .. ", down to " .. tostring(a2) .. " (wanted 1, 2 and 16)")
    end))
    after(150, M(function()
        if X.palOk then getCore():TakeFullScreenshot("zqa_fm_mods_1_palette.png") end
    end))
    after(600, M(function(w)
        if not (X.palOk and at(w) == 16) then
            check(false, "c33-B2 A takes the color under the cursor", "A not pressed: the palette's cursor is at " .. tostring(at(w)) .. ", not at 16")
            return
        end
        MM.joyDown(K.ms(), Joypad.AButton)
        local c = X.row.control.backgroundColor
        -- before: A pressed the button that had the focus behind the palette
        check(w._palette == nil and K.near(c, 0.6, 0, 0), "c33-B2 A takes the color under the cursor",
            "color now " .. K.rgb(c) .. " (wanted 0.6 0.0 0.0), palette shut " .. K.b(w._palette == nil))
    end))
    after(80, M(function(w)
        if X.palOk then ZeD_MMOptions.activateRow(w, X.row) end
    end))
    after(150, M(function(w)
        local n, bad, open = 0, {}, w._palette
        if X.palOk and open then
            local snd = MM.clickSound
            MM.clickSound = function() end       -- (168 clicks in one frame)
            local ok, e = pcall(function()
                for i = 1, 84 do
                    local h = K.hit(w, "mods:pal:" .. i)
                    if h and h.fn then
                        n = n + 1
                        w._palette = { row = X.row, anchor = open.anchor, at = i, near = i }
                        h.fn()
                        local a = X.row.control.backgroundColor
                        w._palette = { row = X.row, anchor = open.anchor, at = i, near = i }
                        MM.joyDown(K.ms(), Joypad.AButton)
                        local b = X.row.control.backgroundColor
                        if not K.near(a, b.r, b.g, b.b) then bad[#bad + 1] = i .. " (" .. K.rgb(a) .. " and " .. K.rgb(b) .. ")" end
                    end
                end
            end)
            MM.clickSound = snd
            if not ok then bad[#bad + 1] = tostring(e) end
        end
        w._palette = nil
        K.unstand("the controller")
        -- before: the palette's last two lines held other colors than the list A picks by
        check(n == 84 and #bad == 0, "c33-B2 all 84 colors: a click and A take the same one",
            n .. " colors tried, " .. #bad .. " differ" .. (#bad > 0 and (": " .. table.concat(bad, ", ", 1, math.min(3, #bad))) or ""))
    end))
end

-- ----------------------------------------------------------------------------
-- The Sandbox tab (c37-B2): ZeD-GUI's own settings, then a made-up file with every way of writing them
-- ----------------------------------------------------------------------------
K.SANDBOX = {
    "VERSION = 1,", "",
    "option ZeDQAfm.Chance", "{", "\ttype = integer, min = 1, max = 999, default = 100,",
    "\tpage = ZeDQAfm, translation = ZeDQAfm_Chance,", "}", "",
    "option ZeDQAfm.Switch", "{ type = boolean,", "\tdefault = true, page = ZeDQAfm, translation = ZeDQAfm_Switch }", "",
    "option ZeDQAfm.Rate { type = double, min = 0.5, max = 2.5, default = 1.5, page = ZeDQAfm, translation = ZeDQAfm_Rate, }",
}
-- one setting in words: its name, type, value and range
function K.setting(s)
    if not s then return "none" end
    local v = s.on
    if v == nil then v = s.value end
    return tostring(s.name) .. " " .. tostring(s.type) .. " " .. tostring(v) .. (s.range and (" " .. tostring(s.range[1]) .. " to " .. tostring(s.range[2])) or "")
end
function K.settings(s)
    if not s then return "nothing read" end
    local t = {}
    for i, o in ipairs(s.list) do if i <= 5 then t[#t + 1] = K.setting(o) end end
    return #s.list .. " settings (" .. table.concat(t, ", ") .. "), " .. #s.pages .. " page(s)"
end
local function partSandbox()
    after(80, M(function(w)
        ZeD.ModSettings.reset()
        X.why = K.pick(w, OWN)
    end))
    after(150, M(function(w) X.why = X.why or K.tap(w, "mods:dtab:sandbox") end))
    after(200, M(function(w)
        local s = ZeD.ModSettings.sandbox(OWN)
        local flag, host
        for _, o in ipairs(s and s.list or {}) do
            if o.name == "ZeD.TaxiFlagDrop" then flag = o elseif o.name == "ZeD.HostHelper" then host = o end
        end
        -- before: the rest of the line was taken for the type, with no value and no range, and a page for each setting
        check(X.why == nil and w.dtab == "sandbox" and K.spec(w, "msb:1") ~= nil and flag ~= nil and host ~= nil
            and K.setting(flag) == "ZeD.TaxiFlagDrop double 1.5 0.0 to 50.0" and K.setting(host) == "ZeD.HostHelper boolean false" and #s.pages == 1,
            "c37-B2 ZeD-GUI's own sandbox settings read right",
            K.settings(s) .. ", first row drawn " .. K.b(K.spec(w, "msb:1") ~= nil) .. K.but(X.why))
        getCore():TakeFullScreenshot("zqa_fm_mods_2_sandbox.png")
    end))
    after(600, M(function(w)
        X.who = S.free[1] or OWN
        local was = getModFileReader
        getModFileReader = function(id, path, create)
            if id == X.who and path == "media/sandbox-options.txt" then
                local i = 0
                return { readLine = function() i = i + 1; return K.SANDBOX[i] end, close = function() end }
            end
            return was(id, path, create)
        end
        K.stand("the made-up sandbox file", function()
            getModFileReader = was
            ZeD.ModSettings.reset()
            ZeD.ModSafety.reset()
        end)
        ZeD.ModSettings.reset()
        ZeD.ModSafety.reset()
        w.dtab = "sandbox"
        X.why = K.pick(w, X.who)
    end))
    after(200, M(function(w)
        local s = ZeD.ModSettings.sandbox(X.who)
        local got = {}
        for i, o in ipairs(s and s.list or {}) do got[i] = K.setting(o) end
        local rows = 0
        for i = 1, 6 do if K.spec(w, "msb:" .. i) then rows = rows + 1 end end
        -- before: of a line with several fields only the first was read, with the rest of the line for its value
        check(X.why == nil and #got == 3 and rows == 3 and #s.pages == 1 and got[1] == "ZeDQAfm.Chance integer 100 1 to 999"
            and got[2] == "ZeDQAfm.Switch boolean true" and got[3] == "ZeDQAfm.Rate double 1.5 0.5 to 2.5",
            "c37-B2 several fields on one line are each read", K.settings(s) .. ", " .. rows .. " rows drawn" .. K.but(X.why))
        K.unstand("the made-up sandbox file")
        w.dtab, w.sel = "about", OWN
    end))
    -- (to look at: ZeD-GUI's own page with its cover)
    after(400, M(function(w) getCore():TakeFullScreenshot("zqa_fm_mods_3_about_cover.png") end))
end

-- ----------------------------------------------------------------------------
-- A folder's box (c32-S1): a folder of the free mods, its box ticked and cleared
-- ----------------------------------------------------------------------------
local function partFolder()
    after(80, M(function(w)
        if #S.free < 2 then skip("c32-S1", "needs two installed mods that are off and free to use; found " .. #S.free); X.over = true; return end
        local ok, id = F.create("QA fm box")
        if not (ok and id) then check(false, "c32-S1 set-up: a folder made", tostring(ok) .. ", " .. tostring(id)); X.over = true; return end
        F.assign(S.free, id)
        X.fid = id
        w.scroll = 0
    end))
    after(200, M(function(w)
        X.why = K.tap(w, "mods:fbox:" .. tostring(X.fid))
        X.onN = K.onCount(S.free)
    end))
    after(200, M(function(w)
        local class, n = ModSelector.Model, 0
        local was = class.refreshMods
        class.refreshMods = function(self) n = n + 1; return was(self) end
        local why = K.tap(w, "mods:fbox:" .. tostring(X.fid))
        class.refreshMods = was
        local left = K.onCount(S.free)
        -- before: the game walked every installed mod once for each mod the box turned off
        check(X.why == nil and why == nil and X.onN == #S.free and left == 0 and n == 1, "c32-S1 a folder's box turns its mods off in one walk over the list",
            #S.free .. " mods in the folder, " .. X.onN .. " on after the first press, " .. left .. " on after the second, " .. n .. " walks"
            .. K.but(X.why) .. K.but(why))
        F.writeLines({}, TESTF)
        F.load()
        w.fsel, w.sel = nil, OWN
    end))
end

-- ----------------------------------------------------------------------------
-- A mod arriving from Steam while the list is up (c32-B4): the game's own event, with a change and a star waiting
-- ----------------------------------------------------------------------------
local function partReread()
    after(80, M(function(w)
        X.a = S.free[1]
        if not X.a then skip("c32-B4", "no installed mod that is off and free to use"); X.over = true; return end
        w.dtab = "about"
        X.why = K.pick(w, X.a)
    end))
    after(150, M(function(w)
        X.star = not K.model().mods[X.a].favorite
        X.why = X.why or K.press(w, "toggle") or K.press(w, "fav")
        X.was = K.isOn(X.a)
        X.n0 = S.accepts
        triggerEvent("OnModsModified")
    end))
    after(300, M(function(w)
        local m = K.model()
        local d = m.mods[X.a]
        -- before: the list was read again as if just opened: the mod counted as on from the start and the new star was gone
        check(X.why == nil and X.was and d ~= nil and d.isActive == true and not d.defaultActive and w:changed()
            and (d.favorite and true or false) == X.star and (m.favs[X.a] and true or false) == X.star,
            "c32-B4 a mod arriving while the list is up leaves the changes as changes",
            tostring(X.a) .. ": on " .. K.b(d and d.isActive) .. ", counted as on from the start " .. K.b(d and d.defaultActive) .. ", star "
            .. K.b(d and d.favorite) .. " (wanted " .. K.b(X.star) .. "), changed " .. K.b(w:changed()) .. K.but(X.why))
        local why = K.press(w, "back")
        -- before: Back found nothing changed and left the way Accept does
        check(why == nil and w.confirm == "back" and S.accepts == X.n0, "c32-B4 Back still asks about them",
            "question " .. tostring(w.confirm) .. ", left as Accept does " .. K.b(S.accepts ~= X.n0) .. K.but(why))
    end))
    after(150, M(function(w)
        if w.confirm then
            if K.press(w, "confirm:no") then w:setConfirm(false) end
        end
    end))
    after(150, M(function(w)
        K.undo(w, X.a)
        local d = K.model().mods[X.a]
        if d and (d.favorite and true or false) == X.star then w:toggleFav(d) end
    end))
end

-- ----------------------------------------------------------------------------
-- A pasted profile (c32-B7): the text the game's own Share gives, which ends in a line break
-- ----------------------------------------------------------------------------
local function partPaste()
    after(80, M(function(w)
        local m = K.model()
        m.saveModDataToFile = function() end
        K.stand("the game's profile file", function() m.saveModDataToFile = nil end)
        X.why = K.press(w, "profiles")
    end))
    after(150, M(function(w) X.why = X.why or K.press(w, "more") end))
    after(150, M(function(w)
        X.why = X.why or K.choose(ZeD.tr("UI_ZeD_Mods_MorePaste"))
        if w.confirm == "paste" then w.field:setText(PNAME .. ":" .. OWN .. ";\n") end
    end))
    after(150, M(function(w)
        X.why = X.why or K.press(w, "confirm:yes")
        local p = K.model().presets[PNAME]
        local r = p and w:profileDiff({ name = PNAME })
        -- before: the line break at the end was kept as a mod with no name (two mods, one of them not installed)
        check(X.why == nil and r ~= nil and r.count == 1 and #r.missing == 0, "c32-B7 a pasted profile text has no nameless mod",
            (r and (r.count .. " mods, " .. #r.missing .. " not installed") or "no profile " .. PNAME) .. K.but(X.why))
        X.why = nil
        w.psel = p and PNAME or nil
    end))
    after(150, M(function(w) if w.psel == PNAME then X.why = K.press(w, "more") end end))
    after(150, M(function(w)
        if w.psel == PNAME then X.why = X.why or K.choose(ZeD.tr("UI_ZeD_Mods_MoreDelete", PNAME)) end
    end))
    after(150, M(function(w)
        local m = K.model()
        if w.confirm == "delete" then X.why = X.why or K.press(w, "confirm:yes") end
        if m.presets[PNAME] then
            note("the pasted profile was taken away by hand" .. K.but(X.why))
            m.presets[PNAME] = nil
        end
        if O.entries()[PNAME] then O.entries()[PNAME] = nil; O.save() end
        K.unstand("the game's profile file")
        if w.confirm then w:setConfirm(false) end
        w:dirty()
    end))
    after(150, M(function(w)
        if w.page == "profiles" and K.press(w, "back") then w:leaveProfiles() end
    end))
end

-- ----------------------------------------------------------------------------
-- The load order page: Auto (c36-B3) and a right-click with a separator picked (c33-B1), on made-up mods
-- ----------------------------------------------------------------------------
local function partOrder()
    local A, Z = "zqa_aaa", "zqa_zzz"
    local function info() local I = { [A] = K.fakeOne(A, "QA fm A"), [Z] = K.fakeOne(Z, "QA fm Z") }; I[Z].before = { A }; return I end
    after(80, M(function(w) X.why = K.press(w, "order") end))
    after(150, M(function(w)
        if w.page ~= "order" then
            check(false, "c36-B3 set-up: the load order page opens", "page " .. tostring(w.page) .. K.but(X.why))
            X.over = true
            return
        end
        w.sepMatchActive = false         -- (the made-up mods must not be matched to the real list on the way out)
        K.stage(w, { A, Z }, info())
    end))
    after(150, M(function(w)
        local why = K.press(w, "auto")
        -- before: a mod that must load before another was put behind it when the other already stood in the list
        check(why == nil and K.join(w.order) == Z .. ";" .. A, "c36-B3 Auto puts a mod in front of the one it must load before",
            K.join(w.order) .. " (wanted " .. Z .. ";" .. A .. ")" .. K.but(why))
        X.uid = O.newUid()
        K.stage(w, { A, Z }, info(), K.lo({ { uid = X.uid, name = "QA fm", on = true, open = true, ids = { A, Z } } }))
    end))
    after(150, M(function(w)
        X.why = K.tap(w, "mods:osep:" .. tostring(X.uid))
        X.picked = w.oSepSel == X.uid
    end))
    after(150, M(function(w)
        local v = w:orderView()
        local e = v.byPlace[1] and v.ents[v.byPlace[1]]
        if not (X.picked and e) then
            check(false, "c33-B1 set-up: a separator picked and a mod's row under it", "picked " .. K.b(X.picked) .. ", row " .. K.b(e ~= nil) .. K.but(X.why))
            return
        end
        local sx, sy = K.spot(w, e)
        local how = K.rclick(w, sx, sy)
        -- before: the separator stayed picked, and its own menu (sepRow) opened on the mod
        check(MM.ctx.open == "orderRow" and w.oSepSel == nil and w.oSel == 1, "c33-B1 a right-click on a mod opens the mod's menu with a separator picked before",
            "menu " .. tostring(MM.ctx.open) .. ", separator still picked " .. K.b(w.oSepSel ~= nil) .. ", row " .. tostring(w.oSel) .. ", " .. how)
        MM.ctx.open = nil
    end))
    after(80, M(function() K.home() end))
end

-- the load order page opened on a list whose first mod is under a closed separator (c33-B5)
local function partClosedSep()
    after(80, M(function(w)
        local m = K.model()
        local key = O.listKey(m)
        local had, lo0 = O.entries()[key] ~= nil, O.getLo(key)
        K.stand("the list's separators", function()
            if had then O.putLo(key, lo0, false) else O.entries()[key] = nil; O.gen = O.gen + 1 end
        end)
        O.putLo(key, K.lo({ { uid = O.newUid(), name = "QA fm closed", on = true, open = false, ids = K.activeList() } }), false)
        X.why = K.press(w, "order")
    end))
    after(150, M(function(w)
        local v = w.page == "order" and w:orderView()
        local sp = w.oLo and w.oLo.seps and w.oLo.seps[1]
        -- before: the first mod was the picked one though no row shows it, and moves acted on it unseen
        check(v and sp ~= nil and v.byPlace[1] == nil and w.oSepSel == sp.uid, "c33-B5 the load order page opens on the closed separator, not on a mod out of sight",
            "page " .. tostring(w.page) .. ", separators " .. tostring(w.oLo and w.oLo.seps and #w.oLo.seps) .. ", the first mod's row shown "
            .. K.b(v and v.byPlace[1] ~= nil) .. ", separator picked " .. K.b(w.oSepSel ~= nil) .. K.but(X.why))
        K.home()
        K.unstand("the list's separators")
    end))
end

-- ----------------------------------------------------------------------------
-- A save's own list (c33-B3): a made-up save, in memory only; a mod its world may hold, moved under a separator that is off
-- ----------------------------------------------------------------------------
local function partSave()
    local OFFNAME = "QA fm off"
    after(80, function()
        if S.dead then return end
        X.a = S.free[1]
        if not X.a then skip("c33-B3", "no installed mod that is off and free to use"); X.over = true; return end
        K.toMain()
    end)
    after(200, function()
        if S.dead or X.over then return end
        X.off = O.newUid()
        K.openSave({ OWN, X.a }, K.lo({
            { uid = O.newUid(), name = "QA fm on", on = true, open = true, ids = { X.a } },
            { uid = X.off, name = OFFNAME, on = false, open = true, ids = {} },
        }, { OWN }))
    end)
    waitFor(function() return S.dead or X.over or K.up() end, 10000, function(met)
        if S.dead or X.over then return end
        if not met then check(false, "c33-B3 set-up: a save's list opens", "view " .. tostring(MM.view)); X.over = true; return end
        X.why = K.press(K.W(), "order")
    end)
    after(200, M(function(w)
        local v = w.page == "order" and w:orderView()
        local i = v and w:orderIndexOf(X.a)
        local e = i and v.byPlace[i] and v.ents[v.byPlace[i]]
        if not e then X.why = X.why or ("no row of " .. X.a .. " on page " .. tostring(w.page)); return end
        local sx, sy = K.spot(w, e)
        K.rclick(w, sx, sy)
    end))
    after(150, M(function() X.why = X.why or K.choose(ZeD.tr("UI_ZeD_Seps_MenuMoveTo")) end))
    after(150, M(function() X.why = X.why or K.choose(ZeD.tr("UI_ZeD_Seps_MenuOffName", OFFNAME)) end))
    after(150, M(function(w)
        local kept = ZeD.tr("UI_ZeD_Folders_SayKeptOn", O.nameOf(K.model(), w._infoAll, X.a))
        local says = w.note and tostring(w.note.text) or ""
        local under = w.oSec ~= nil and w.oSec[X.a] == X.off
        -- before: the band said it was off and its row was a turned-off mod's, while the save's list kept it on
        check(X.why == nil and under and K.isOn(X.a) and w.oHeldSel == nil and string.find(says, kept, 1, true) ~= nil,
            "c33-B3 a mod a save keeps on, moved under a separator that is off, is said to be on",
            tostring(X.a) .. ": on in the list " .. K.b(K.isOn(X.a)) .. ", under the separator " .. K.b(under) .. ", picked as a mod that is off "
            .. K.b(w.oHeldSel ~= nil) .. ", the band says \"" .. says .. "\", wanted in it \"" .. kept .. "\"" .. K.but(X.why))
        K.home()
        K.unstand("a save's list")
    end))
    after(150, function() if not S.dead then K.unstand("a save's list") end end)
end

-- ----------------------------------------------------------------------------
-- Discard changes (c32-B1, grade A) in a save's list and in a new game's: a mod turned off, Back, Discard changes
-- ----------------------------------------------------------------------------
-- (X.t the mod, X.want the order the list was given, X.before the order it opened with)
local function offBackDiscard(kind, there)
    after(200, M(function(w) X.why = X.why or K.press(w, "toggle") end))
    after(200, M(function(w)
        -- (a save's list asks first about a mod its world may hold)
        if w.confirm == "turnoff" then X.why = X.why or K.press(w, "confirm:off") end
    end))
    after(200, M(function(w)
        X.offOk = not K.isOn(X.t)
        X.why = X.why or K.press(w, "back")
        if w.confirm ~= "back" then X.why = X.why or ("Back asked " .. tostring(w.confirm)) end
    end))
    after(200, M(function(w)
        X.why = X.why or K.press(w, "confirm:discard")
        local now = K.join(K.activeList())
        -- before: Discard changes wrote the main menu's running order into this list (ZeD_UI first)
        check(X.why == nil and X.before == X.want and X.offOk and there() and now == X.want, "c32-B1 Discard changes gives " .. kind .. " the order it opened with",
            "opened with " .. X.before .. " (given " .. X.want .. "), after Discard changes " .. now .. ", " .. tostring(X.t) .. " was turned off " .. K.b(X.offOk)
            .. K.but(X.why))
        w:setConfirm(false)
    end))
end

local function partSaveBack()
    after(80, function()
        if S.dead then return end
        X.t = S.free[1]
        if not X.t then skip("c32-B1 a save's list", "no installed mod that is off and free to use"); X.over = true; return end
        K.toMain()
    end)
    after(200, function()
        if S.dead or X.over then return end
        X.want = X.t .. ";" .. OWN
        K.openSave({ X.t, OWN })
    end)
    waitFor(function() return S.dead or X.over or K.up() end, 10000, function(met)
        if S.dead or X.over then return end
        if not met then check(false, "c32-B1 set-up: a save's list opens", "view " .. tostring(MM.view)); X.over = true; return end
        local w = K.W()
        w.dtab = "about"
        X.before = K.join(K.activeList())
        X.why = K.pick(w, X.t)
    end)
    offBackDiscard("a save's list", function() return K.model().loadGameFolder == SAVE end)
    after(100, function() if not S.dead then K.unstand("a save's list") end end)
end

local function partNewGame()
    after(80, function()
        if S.dead then return end
        X.a, X.b = S.free[1], S.free[2]
        if not X.a then skip("c32-B1 a new game's list", "no installed mod that is off and free to use"); X.over = true; return end
        X.t = X.b or X.a
        K.toMain()
        K.restoreOwn()
    end)
    after(200, function()
        if S.dead or X.over then return end
        K.stand("a new game's list", function() K.toMain(); K.restoreOwn() end)
        MM.act.newGame()
    end)
    waitFor(function() return S.dead or X.over or (MM.view == "newgame" and K.spec(MM.root.newWin, "mods") ~= nil) end, 10000, function(met)
        if S.dead or X.over then return end
        if not met then check(false, "c32-B1 set-up: New Game opens", "view " .. tostring(MM.view)); X.over = true; return end
        local l = ActiveMods.getById("currentGame"):getMods()
        l:clear(); l:add(X.a)
        if X.b then l:add(X.b) end
        l:add(OWN)
        X.want = K.join(K.jlist(l))
        X.why = K.press(MM.root.newWin, "mods")
    end)
    waitFor(function() return S.dead or X.over or K.up() end, 10000, function(met)
        if S.dead or X.over then return end
        if not met then check(false, "c32-B1 set-up: a new game's list opens", "view " .. tostring(MM.view) .. K.but(X.why)); X.over = true; return end
        local w = K.W()
        w.dtab = "about"
        X.before = K.join(K.activeList())
        X.why = X.why or K.pick(w, X.t)
    end)
    offBackDiscard("a new game's list", function() return K.model().isNewGame == true end)
    after(100, function() if not S.dead then K.unstand("a new game's list") end end)
end

-- ----------------------------------------------------------------------------
-- Undo picks on 42.23 (c36-B4, and the open mods-1 and mods-2): two made-up conflicts of ZeD-GUI with a mod, each picked
-- ----------------------------------------------------------------------------
local function partPicks()
    local P1, P2 = "media/lua/client/zqa_fm_one.lua", "media/lua/client/zqa_fm_two.lua"
    after(80, function()
        if S.dead then return end
        K.toMain()
        K.restoreOwn()
        local why = (P.canWrite() and "this game still lets a mod write another mod's files") or (not P.helper() and "ZeD picks is not installed")
            or (not S.free[1] and "no installed mod that is off and free to use") or nil
        if why then
            skip("c36-B4", why); skip("mods-2 (open)", why); skip("mods-1 (open)", why)
            X.over = true
            return
        end
        X.a = S.free[1]
        K.stand("ZeD picks in the list", function() K.toMain(); K.restoreOwn() end)
        ActiveMods.getById("default"):setModActive(HELPER, true)
        -- (the picks' own file is not written)
        local was = ZeD.Compat.fileWriter
        ZeD.Compat.fileWriter = function(name, ...)
            if name == "ZeD_picks.txt" then return { write = function() end, close = function() end } end
            return was(name, ...)
        end
        K.stand("the picks file", function() ZeD.Compat.fileWriter = was end)
    end)
    after(200, function() if not S.dead and not X.over then MM.act.mods() end end)
    waitFor(function() return S.dead or X.over or (K.up() and MS.res.done == true) end, 30000, function(met)
        if S.dead or X.over then return end
        if not met then check(false, "c36-B4 set-up: Mods opens with ZeD picks on", "view " .. tostring(MM.view) .. ", scan done " .. K.b(MS.res.done)); X.over = true; return end
        local w = K.W()
        local function one(path, key) return { kind = "file", loser = OWN, winner = X.a, things = { path }, nouns = {}, key = key, same = 0, sameAll = false } end
        local was = MS.res.byMod[OWN]
        MS.res.byMod[OWN] = { one(P1, "zqa fm 1"), one(P2, "zqa fm 2") }
        K.stand("two conflicts", function()
            P.commit({ P1, P2 }, {})
            MS.res.byMod[OWN] = was
            MS.dirtyCounts()
            w:dirty()
        end)
        P.commit({ P1, P2 }, { [P1] = OWN, [P2] = OWN })
        MS.dirtyCounts()
        w:dirty()
        X.why = K.pick(w, OWN)
    end)
    after(200, M(function(w) X.why = X.why or K.tap(w, "mods:dtab:conflicts") end))
    after(200, M(function(w)
        local on, b1, b2 = K.isOn(HELPER), K.spec(w, "cf:unpick:1"), K.spec(w, "cf:unpick:2")
        if X.why or not (on and b1 and b2) then
            check(false, "c36-B4 set-up: two picked conflicts, each with Undo picks",
                "ZeD picks on " .. K.b(on) .. ", tab " .. tostring(w.dtab) .. ", buttons " .. K.b(b1) .. " and " .. K.b(b2) .. K.but(X.why))
            X.over = true
            return
        end
        X.why = K.press(w, "cf:unpick:1")
        -- before: ZeD picks stayed on, and its old copy with it, while the band said load order rules again
        check(X.why == nil and not K.isOn(HELPER), "c36-B4 Undo picks turns ZeD picks off where its copies cannot be written",
            "ZeD picks on after Undo picks: " .. K.b(K.isOn(HELPER)) .. K.but(X.why))
        X.offNow = not K.isOn(HELPER)
    end))
    after(200, M(function(w)
        local b2, n = K.spec(w, "cf:unpick:2"), (P.countIn({ P2 }))
        -- open: the other conflict still counts as picked and says its picked copy runs, though ZeD picks is off
        check(X.offNow and b2 == nil and n == 0, "mods-2 (open) with ZeD picks off the other conflict no longer says it is picked",
            "ZeD picks off " .. K.b(X.offNow) .. ", its card has Undo picks " .. K.b(b2) .. ", files counted as picked " .. tostring(n))
        X.why = K.press(w, "revert")
    end))
    after(200, M(function(w)
        local on, b1 = K.isOn(HELPER), K.spec(w, "cf:unpick:1")
        -- open: ZeD picks is on again with its copy, but the undone pick is gone, so the card names the other mod's copy
        check(X.why == nil and on and b1 ~= nil, "mods-1 (open) after Undo changes the first conflict is picked again",
            "ZeD picks on again " .. K.b(on) .. ", its card has Undo picks " .. K.b(b1) .. K.but(X.why))
        w.dtab = "about"
        K.unstand("two conflicts"); K.unstand("the picks file"); K.unstand("ZeD picks in the list")
    end))
    after(100, function()
        if S.dead then return end
        K.unstand("two conflicts"); K.unstand("the picks file"); K.unstand("ZeD picks in the list")
    end)
end

-- ----------------------------------------------------------------------------
-- Everything as it was, and the count
-- ----------------------------------------------------------------------------
local function partEnd()
    S.markAt = #S.stages + 1                 -- (out of time: the runner of the stages goes on from here)
    after(50, function()
        K.unstandAll(true)
        local w = K.W()
        if w and keep.filter then
            w.filter, w.hideInc = keep.filter, keep.hide
            if w.nextSort then w.sort = keep.sort or "name" end
            w.dtab = keep.dtab or "about"
            w._rowsC = nil
        end
        if not S.dead then K.toMain() end
        if keep.own0 then K.restoreOwn() end
    end)
    after(300, function() if not S.dead then MM.act.mods() end end)
    waitFor(function() return S.dead or K.up() end, 15000, function(met)
        if not S.dead then
            local w = K.W()
            local list, favs, pre = K.join(K.activeList()), K.join(K.favs()), K.join(K.presetNames())
            check(met and w ~= nil and list == K.join(keep.own0) and favs == keep.favs0 and pre == keep.presets0 and not w:changed() and F.FILE == keep.file,
                "put back: the mods that are on, their order, the stars and the profiles",
                "on " .. list .. " (was " .. K.join(keep.own0) .. "), stars " .. favs .. " (was " .. tostring(keep.favs0) .. "), profiles " .. pre
                .. " (was " .. tostring(keep.presets0) .. "), folders file " .. tostring(F.FILE))
            K.toMain()
        end
        K.unstand("the note about mods")
    end)
    after(200, function()
        if keep.errs and getLuaDebuggerErrorCount then note("Lua errors while it ran: " .. (getLuaDebuggerErrorCount() - keep.errs)) end
        note("Accept was asked for " .. S.accepts .. " times, each time stood in for; skipped " .. S.skips .. "; "
            .. math.floor((getTimestampMs() - S.start) / 1000) .. " s")
        say("VERDICT " .. (S.fail > 0 and ("FAIL " .. S.fail) or ("PASS " .. S.pass)))
        say("DONE")
    end)
end

-- ----------------------------------------------------------------------------
-- The order of the parts, and what runs them
-- ----------------------------------------------------------------------------
partOpen()
part(partRows)
part(partTurnOff)
part(partKinds)
part(partPalette)
part(partSandbox)
part(partFolder)
part(partReread)
part(partPaste)
part(partOrder)
part(partClosedSep)
part(partSave)
part(partSaveBack)
part(partNewGame)
part(partPicks)
partEnd()

local function tickFn()
    local s = S.stages[S.si]
    if not s then Events.OnFETick.Remove(tickFn); return end
    S.frames = S.frames + 1
    local now = getTimestampMs()
    local late = now - S.start > S.maxMs
    if S.si < S.markAt and (late or S.dead) then
        if late then S.fail = S.fail + 1; say("ERR out of time at stage " .. S.si .. " of " .. #S.stages .. ": on to the put-back") end
        S.si = S.markAt
        S.t0 = nil
        return
    end
    if not S.t0 then S.t0 = now; S.n = 0 end
    S.n = S.n + 1
    local el, go, met = now - S.t0, false, false
    if s.cond then
        if S.n >= 2 then
            local ok, r = pcall(s.cond)
            met = ok and r and true or false
            if not ok and not s.said then s.said = true; S.fail = S.fail + 1; say("ERR stage " .. S.si .. " (its wait): " .. tostring(r)) end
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
