-- ZeDQA_HeldB_check.lua  (Dec 23 2026, QA; dev only): what fm_queue_held.lua works with, and the second half of its check. The
-- first half ends in a real reload of the game's Lua, which ends the script with it. This file is loaded again with the mods,
-- finds the note the first half left (fm_queue_held_after.txt), and carries on in its name: its lines, its count, its DONE.
ZEDQA_HELD = { TAG = "fm_queue_held", FLAG = "fm_queue_held_after.txt", A = "ZeDQA_HeldA", B = "ZeDQA_HeldB" }
local E = ZEDQA_HELD
local function say(s) print("ZEDQA " .. E.TAG .. " " .. tostring(s)) end

--- The first half's note: "pass|fail|start". nil when there is none.
function E.readFlag()
    local ok, l = pcall(function()
        local r = ZeD.Compat.fileReader(E.FLAG)
        if not r then return nil end
        local s = r:readLine()
        r:close()
        return s
    end)
    local p, f, t = nil, nil, nil
    if ok and l then p, f, t = string.match(tostring(l), "^(%d+)|(%d+)|(%d+)") end
    return tonumber(p), tonumber(f), tonumber(t)
end
function E.writeFlag(s)
    local w = ZeD.Compat.fileWriter(E.FLAG)
    w:write(s .. "\n")
    w:close()
end

--- The stages and the hands both halves use. pass, fail, start: carried on from the first half.
function E.kit(pass, fail, start)
    local MM, H = ZeD.MainMenu, { heard = {}, tags = {} }
    local S = { pass = pass or 0, fail = fail or 0, stages = {}, si = 1, start = start or getTimestampMs(), from = getTimestampMs(), maxMs = 110000 }
    H.S, H.say = S, say
    H.size = getCore():getScreenWidth() .. "x" .. getCore():getScreenHeight()
    function H.check(ok, what, detail)
        if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
        say((ok and "PASS " or "FAIL ") .. what .. (detail ~= nil and (" | " .. tostring(detail)) or ""))
        return ok and true or false
    end
    function H.note(s) say("NOTE " .. tostring(s)) end
    function H.need(ok, what, detail)
        if ok then return true end
        H.check(false, what, detail)
        S.over = true
        return false
    end
    function H.after(ms, fn) S.stages[#S.stages + 1] = { ms = ms, fn = function() if not S.over then fn() end end } end
    function H.waitFor(cond, most, fn)
        S.stages[#S.stages + 1] = { ms = most, cond = function() return S.over or cond() end, fn = function(met) if not S.over then fn(met) end end }
    end
    -- from here on the stages run whatever failed before
    function H.tail(ms, fn)
        S.tail = S.tail or #S.stages + 1
        S.stages[#S.stages + 1] = { ms = ms, fn = fn }
    end
    function H.deskUp()
        local m = MainScreen.instance
        return m ~= nil and MM.root ~= nil and MM.isUp(m) and not MM.waking and not MM.poweringOn() and not MM.powerOff and (m.delay or 0) <= 0
            and MM.root:isVisible() and not (ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on())
    end
    function H.win() return MM.root and MM.root.modsWin end
    function H.find(list, id) for _, h in ipairs(list or {}) do if h.id == id then return h end end return nil end
    function H.press(list, id)
        local h = H.find(list, id)
        if not (h and h.fn) or h.disabled then return false end
        h.fn()
        return true
    end
    -- the Mods screen up, its list read and its conflicts looked for; every word its right side draws is written down
    function H.openMods()
        H.after(300, function()
            if not getCore():isModsPopupDone() then getCore():setModsPopupDone(true) end
            local z = MM._life and MM._life.zap
            if z then z.t0, z.nextAt = nil, 1e15 end
            MM.act.mods()
        end)
        H.waitFor(function()
            local w = H.win()
            return MM.view == "mods" and w:isVisible() and w.page == "list" and #(ModSelector.instance.model.sortedMods or {}) > 0 and H.find(w._specs, "accept") ~= nil
        end, 20000, function(met)
            if not H.need(met, "set-up: the Mods screen is up", "view " .. tostring(MM.view)) then return end
            local w = H.win()
            w._view = nil
            if w:simple() then w.simple = function() return false end end
            w.filter, w.hideInc, w.dtab, w._rowsC = "all", false, "about", nil
            local real = w.paneText
            w.paneText = function(self, text, x, y, wd, font, color)
                H.heard[#H.heard + 1] = tostring(text)
                return real(self, text, x, y, wd, font, color)
            end
            local tag = ZeD.Molecules.drawTag
            ZeD.Molecules.drawTag = function(p, x, y, text, a, b)
                if p == w then H.tags[#H.tags + 1] = tostring(text) end
                return tag(p, x, y, text, a, b)
            end
        end)
        H.waitFor(function() return ZeD.ModScan.res ~= nil and ZeD.ModScan.res.done == true end, 20000, function(met)
            H.need(met, "set-up: the Mods screen has looked for conflicts")
        end)
    end
    -- one mod's tab, as clicks pick them, then a moment in which the words are listened to
    function H.show(id, tab)
        H.after(600, function()
            local w = H.win()
            w._lastClick, w.fsel, w.msel, w.dscroll = nil, nil, nil, 0
            if not H.press(w._hits, "mods:row:" .. id) then w:clickRow(ModSelector.instance.model.mods[id]) end
        end)
        H.after(250, function()
            local w = H.win()
            H.need(w.sel == id and H.press(w._hits, "mods:dtab:" .. tab), "set-up: the tab " .. tab .. " of " .. id .. " takes a press", "picked " .. tostring(w.sel))
        end)
        H.listen()
    end
    function H.listen()
        H.after(250, function() H.heard, H.tags = {}, {} end)
        H.after(350, function() end)
    end
    function H.said(text)
        for _, t in ipairs(H.heard) do if t == text or string.find(t, text, 1, true) then return true end end
        return false
    end
    -- the tag "never runs" on a row of the Files tab: drawn in the listened moment?
    function H.never()
        local want = ZeD.tr("UI_ZeD_Mods_FileTagOther")
        for _, t in ipairs(H.tags) do if t == want then return true end end
        return false
    end
    function H.heldWords(path) return ZeD.tr("UI_ZeD_Mods_HeldWhy", path) end
    -- the conflict of the two mods over their file, as ZeD found it
    function H.conflict()
        for _, e in ipairs(ZeD.ModScan.forMod(E.A)) do
            if e.kind == "file" and e.loser == E.A and e.winner == E.B then return e end
        end
        return nil
    end
    function H.shoot(name)
        H.after(300, function() getCore():TakeFullScreenshot("zqa_fm_queue_held_" .. name .. "_" .. H.size .. ".png") end)
        H.after(2000, function() end)
    end
    function H.finish()
        H.tail(300, function()
            H.note(math.floor((getTimestampMs() - S.start) / 1000) .. " s, " .. H.size)
            say("VERDICT " .. (S.fail > 0 and ("FAIL " .. S.fail) or ("PASS " .. S.pass)))
            say("DONE")
        end)
    end
    function H.run()
        local tick
        tick = function()
            local s = S.stages[S.si]
            if not s then Events.OnFETick.Remove(tick); return end
            local now = getTimestampMs()
            if S.si < S.tail and now - S.from > S.maxMs then
                H.check(false, "set-up: out of time at stage " .. S.si .. " of " .. #S.stages, "view " .. tostring(MM.view))
                S.si, S.t0, S.over = S.tail, nil, true
                return
            end
            if not S.t0 then S.t0, S.n = now, 0 end
            S.n = S.n + 1
            local go, met = false, false
            if s.cond then
                if S.n >= 2 then
                    local ok, r = pcall(s.cond)
                    if ok then met = r and true or false
                    elseif not s.said then s.said = true; H.check(false, "stage " .. S.si .. " waits without an error", r) end
                end
                go = met or now - S.t0 >= s.ms
            else
                go = now - S.t0 >= s.ms and S.n >= 3
            end
            if not go then return end
            S.si, S.t0 = S.si + 1, nil
            local ok, e = pcall(s.fn, met)
            if not ok then S.over = true; H.check(false, "stage " .. (S.si - 1) .. " ran without an error", e) end
        end
        Events.OnFETick.Add(tick)
    end
    return H
end

-- ----------------------------------------------------------------------------
-- The second half: after the reload
-- ----------------------------------------------------------------------------
local function second(pass, fail, start)
    local H = E.kit(pass, fail, start)
    local path
    H.say("NOTE the game has loaded its Lua again: the second half")
    H.waitFor(H.deskUp, 60000, function() end)
    H.after(2000, function() end)
    H.waitFor(H.deskUp, 30000, function(met) H.need(met, "set-up: the main menu is up again after the reload") end)
    H.after(100, function()
        H.check(ZeDQA_HELD_COPY == "second", "punch 347 point 1: after Undo picks and the reload the winning mod's own copy runs", "the copy that ran: " .. tostring(ZeDQA_HELD_COPY)
            .. " (second: the winning mod's; old: the one ZeD picks held)")
    end)
    H.openMods()
    H.show(E.A, "conflicts")
    H.after(60, function()
        local e, w = H.conflict(), H.win()
        path = e and e.things[1]
        if not H.need(path, "set-up: the two mods' file is still a conflict after the reload") then return end
        H.check(not ZeD.ModPicks.helperOn() and not H.said(H.heldWords(path)) and H.find(w._specs, "cf:unpick:1") == nil and H.find(w._specs, "cf:hide:1") ~= nil,
            "punch 347 point 1: after the reload the card is the plain one, with no held copy and no Undo picks",
            "ZeD picks on " .. tostring(ZeD.ModPicks.helperOn()) .. ", the card names a held copy " .. tostring(H.said(H.heldWords(path))) .. ", Undo picks " .. tostring(H.find(w._specs, "cf:unpick:1") ~= nil))
    end)
    H.shoot("6_after_conflicts")
    H.show(E.B, "files")
    H.after(60, function()
        H.check(not H.never(), "punch 347 point 1: after the reload no file of the winning mod says it never runs")
    end)
    H.shoot("7_after_files")
    H.tail(100, function()
        local MM = ZeD.MainMenu
        MM.ctx.open = nil
        if MM.view ~= "main" then MM.leaveRun(function() MM.showView("main") end) end
    end)
    H.finish()
    H.run()
end
local first
first = function()
    Events.OnFETick.Remove(first)
    if not (ZeD and ZeD.Compat and ZeD.MainMenu) then return end
    local pass, fail, start = E.readFlag()
    if not pass then return end
    E.writeFlag("done")
    second(pass, fail, start)
end
Events.OnFETick.Add(first)
