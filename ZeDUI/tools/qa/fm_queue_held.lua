-- ZeDUI/tools/qa/fm_queue_held.lua  (Dec 23 2026, QA; tag fm_queue_held): MAIN MENU ONLY. Punch 347 point 1: on 42.23 ZeD picks
-- still holds a copy made on an older version of the game. Both lines, once and unattended. Start it with fm_queue.txt, which says how.
--
-- STAGED IN THE TEST FOLDER by the mods of fm_queue_mods: ZeDQA_HeldA and ZeDQA_HeldB ship the same file, HeldB loads later and
-- wins, and a stand-in for ZeD picks holds an old copy of it, which the game runs over both. No version of ZeD can make such a
-- copy on 42.23 any more, so it comes with the folder. ZeD's list of picks is written by ZeD's own call.
-- CHECKS: the losing mod's Conflicts card says that the old copy is held and offers Undo picks, both while the file is picked
-- and when only the copy is left; the winning mod's Files tab says "never runs" on that file, and its card says why; with Large
-- text every button of the card lies inside the pane; Undo picks turns ZeD picks off in the list; Reload, and the game loads
-- its Lua again for real. The second half is in the mod ZeDQA_HeldB (ZeDQA_HeldB_check.lua), which the reload brings back: the
-- winner's own copy runs, the card is the plain one, "never runs" is gone.
-- Large text by the setting's own call; the presses by the answers their own clicks run.
-- PUTS BACK: the text size. The list of mods is left without ZeD picks: the runner puts its own list back.
-- SEVEN PICTURES, with the screen's size at the end: zqa_fm_queue_held_1_picked, _2_held, _3_files, _4_large_conflicts,
-- _5_undone, _6_after_conflicts, _7_after_files.
if not (ZEDQA_HELD and ZeD and ZeD.MainMenu and ZeD.ModPicks and ZeD.ModScan and getPlayer() == nil) then
    print("ZEDQA fm_queue_held FAIL set-up: the main menu with ZeD-GUI and the mods of fm_queue_mods.txt on")
    print("ZEDQA fm_queue_held VERDICT FAIL 1")
    print("ZEDQA fm_queue_held DONE")
    return
end
local E, P, MM = ZEDQA_HELD, ZeD.ModPicks, ZeD.MainMenu
local H = E.kit()
local X = {}
local SAY = "punch 347 point 1: "

local function size(i)
    local o = PZAPI.ModOptions:getOptions("ZeD_UI"):getOption("textSize")
    o:setValue(i)
    if o.onChange then o.onChange(o, i) end
    if o.onChangeApply then o.onChangeApply(o, i) end
end
local function sizeNow() return PZAPI.ModOptions:getOptions("ZeD_UI"):getOption("textSize"):getValue() end
-- the card on the losing mod's Conflicts tab: does it name the held copy, and offer the way out?
local function card(when)
    local w = H.win()
    local said, undo = H.said(H.heldWords(X.path)), H.find(w._specs, "cf:unpick:1")
    H.check(said and undo ~= nil and not undo.disabled, SAY .. when .. " the losing mod's card says the old copy is held and offers Undo picks",
        "the words drawn " .. tostring(said) .. ", Undo picks " .. tostring(undo ~= nil))
end

H.waitFor(H.deskUp, 30000, function() end)
H.after(1500, function() end)
H.waitFor(H.deskUp, 30000, function(met)
    if not H.need(met, "set-up: the main menu's desk is up", "view " .. tostring(MM.view)) then return end
    if not H.need(not P.canWrite(), "set-up: a game that lets no mod write another's files (42.23); on an older one the point does not exist") then return end
    H.need(ZeDQA_HELD_COPY == "old", "set-up: the old copy in ZeD picks is the one the game ran", "the copy that ran: " .. tostring(ZeDQA_HELD_COPY))
end)
H.openMods()
H.after(60, function()
    local e = H.conflict()
    X.path = e and e.things[1]
    if not H.need(X.path and #e.things == 1, "set-up: ZeD found the two mods' file as a conflict", "things " .. tostring(e and #e.things)) then return end
    -- picked from the losing mod, as before the update
    P.commit({ X.path }, { [X.path] = E.A })
    ZeD.ModScan.dirtyCounts()
    H.win():dirty()
    H.need(P.pickOf(X.path) == E.A and P.helperOn(), "set-up: the file is picked and ZeD picks is on in the list", "picked from " .. tostring(P.pickOf(X.path)))
end)
H.show(E.A, "conflicts")
H.after(60, function() card("while the file is picked") end)
H.shoot("1_picked")
-- the pick undone, the copy still there (what 1.1.9 left behind)
H.after(60, function()
    P.commit({ X.path }, {})
    ZeD.ModScan.dirtyCounts()
    H.win():dirty()
    H.need(P.pickOf(X.path) == nil and P.held()[X.path] == true, "set-up: no pick any more, and the copy still held")
end)
H.listen()
H.after(60, function() card("with no pick left") end)
H.shoot("2_held")

H.show(E.B, "files")
H.after(60, function()
    H.check(H.never(), SAY .. "the winning mod's Files tab says that the file never runs")
    local want = string.lower(tostring(X.path))
    for i, f in ipairs(ZeD.ModFiles.files(E.B)) do if string.lower(f.path) == want then X.row = i end end
    local w = H.win()
    w.fileSel = nil
    H.need(X.row and H.press(w._hits, "mods:mfile:" .. X.row), "set-up: the file's row takes a press", "row " .. tostring(X.row))
end)
H.listen()
H.after(60, function()
    H.check(H.said(H.heldWords(X.path)), SAY .. "the file's card there says why: the old copy that ZeD picks holds")
end)
H.shoot("3_files")

-- Large text
H.after(60, function()
    X.size0 = sizeNow()
    for i, k in ipairs(ZeD.Settings.sizeKeys) do if k == "large" then X.large = i end end
    if not H.need(X.large, "set-up: Large is one of the text sizes") then return end
    H.note("text size before: " .. tostring(ZeD.Settings.sizeKeys[X.size0]))
    size(X.large)
end)
H.after(900, function() end)
H.show(E.A, "conflicts")
H.after(60, function()
    local w = H.win()
    local d, n, out = w._detail, 0, {}
    for _, s in ipairs(w._specs or {}) do
        if string.find(s.id, "cf:", 1, true) == 1 then
            n = n + 1
            if s.x < d.x or s.x + s.w > d.x + d.w then out[#out + 1] = tostring(s.text) .. " at " .. math.floor(s.x) .. " to " .. math.floor(s.x + s.w) end
        end
    end
    H.check(n >= 2 and #out == 0 and H.said(H.heldWords(X.path)), SAY .. "with Large text the card says the same, its buttons inside the pane",
        n .. " buttons, the pane from " .. math.floor(d.x) .. " to " .. math.floor(d.x + d.w) .. (#out > 0 and (", outside: " .. table.concat(out, ", ")) or ""))
end)
H.shoot("4_large_conflicts")
H.after(60, function() size(X.size0); X.size0 = nil end)
H.after(900, function() end)

-- Undo picks, and Reload
H.show(E.A, "conflicts")
H.after(60, function() H.need(H.press(H.win()._specs, "cf:unpick:1"), "set-up: Undo picks takes a press") end)
H.listen()
H.after(60, function()
    local w = H.win()
    local told = w.note and w.note.text
    H.check(not P.helperOn() and told == ZeD.tr("UI_ZeD_Mods_SayPicksOff") and not H.said(H.heldWords(X.path)) and H.find(w._specs, "cf:unpick:1") == nil,
        SAY .. "Undo picks turns ZeD picks off in the list, says so, and the card is the plain one", "ZeD picks on " .. tostring(P.helperOn()) .. ", the line: " .. tostring(told))
end)
H.shoot("5_undone")
H.after(60, function()
    local w = H.win()
    local s = H.find(w._specs, "accept")
    if not H.need(s and s.fn and not s.disabled, "set-up: Reload can be pressed") then return end
    E.writeFlag(H.S.pass .. "|" .. H.S.fail .. "|" .. string.format("%.0f", H.S.start))
    X.flag = true
    H.note("Reload is pressed: the game loads its Lua again, this script ends here and the mod ZeDQA_HeldB goes on")
    -- (pressed where a click is answered, in the window's own update, and not in this event)
    w.update = function(self)
        self.update = nil
        s.fn()
    end
end)
H.after(25000, function() H.need(false, SAY .. "Reload loads the game's Lua again", "still the old one 25 s after the press") end)

-- only a run that never came to its reload gets here
H.tail(100, function()
    if X.flag then E.writeFlag("done") end
    if X.size0 then size(X.size0) end
    MM.ctx.open = nil
    if MM.view ~= "main" then MM.leaveRun(function() MM.showView("main") end) end
end)
H.finish()
H.run()
H.say("start (" .. #H.S.stages .. " stages, " .. H.size .. ")")
