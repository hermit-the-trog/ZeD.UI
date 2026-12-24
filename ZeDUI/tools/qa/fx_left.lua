-- ZeDUI/tools/qa/fx_left.lua  (Dec 23 2026, QA; tag fx_left): what nobody had pressed of the pause screen's windows in 1.1.9 and 1.2.5.
--   punch 345  an Apply that fails, as the answer to leaving, leaves no way back waiting: Back only goes to the pause screen (leave-4)
--   punch 345  Escape and Apply with a new Main menu key: on to the game, and the new key is the pause screen's (leave-5)
--   punch 345  B and the close box at "Restart the game to apply" are its OK, after leaving and after Apply alone
--   punch 345  Discard after an Apply puts two volumes and the rain's speed back to what was applied (leave-6). The volumes are the engine's
--              and the jump scares', so nothing is heard; the game keeps the others in the same way
--   punch 344  Start with a key being set takes that alone away; a way back still held is gone when Options opens fresh
--   punch 342  Apply at the question in Sandbox options asks its own question and stays there, with the mouse and with the controller
--   punch 339  ZeD setup: a switch and a slider changed and not applied, then Escape and then Start
--   punch 339  Escape while a key is being set is that key, and the pause screen stays
-- The keys of the last two parts are real ones: this script asks for them with a line "ZEDQA KEY <scan code>" and key_post.ps1, started
-- beside it, sends them to this game's window. zedqa_prelude.lua, rt_kit.lua, fx_pad.lua first. Puts back what it changes.
if not (RT and QAPAD) then error("fx_left: rt_kit.lua and fx_pad.lua first") end
local Q = RT.make("fx_left")
Q.maxMs = 420000
local MM, P, Qc = ZeD.MainMenu, QAPAD, ZeD.QuickChords
local S = { ok = true }
local function step(n, fn) Q.step(n, function() if S.ok then fn() end end) end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() return not S.ok or cond() end, function(ok) if S.ok then fn(ok) end end)
end
local function need(ok, what, detail)
    if not ok then S.ok = false; Q.check(false, what, detail) end
    return ok
end
local core = getCore()
local function up() local m = MainScreen.instance; return m ~= nil and m.inGame and m:isVisible() and true or false end
local function opts() return MainScreen.instance.mainOptions end
local function esc() ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end
local function mainKey() return core:getKey(KeybindId.MAIN_MENU) end
local function storm() return core:getOptionDisableLightningDuringStorms() == true end
local function tex() return core:getOptionMaxVehicleTextureSize() end
local function win() return MM.pauseView == "sandbox" and MM.pauseSandbox or MM.pauseOpts end
local function words()
    local w, f = win(), P.jd and P.jd.focus
    return "pause " .. tostring(up()) .. ", view " .. tostring(MM.pauseView) .. ", question " .. tostring(w and w.confirm) .. ", on " .. tostring(w and w.focusId)
        .. ", counted as changed " .. tostring(MM.pauseOpts:changedCount())
        .. ", the controller is with " .. tostring(f and (f == MainScreen.instance and "the pause screen" or f.Type))
end
-- an answer or a button of the band, through its own click
local function press(id)
    for _, b in ipairs(win()._specs or {}) do if b.id == id and b.fn and not b.disabled then b.fn(); return true end end
    need(false, "set-up: " .. id .. " is there to press", words())
    return false
end
-- a row of Options as the window lists it, by the game's option name or by the control it works
local function rowOf(name, control, entry)
    local w = MM.pauseOpts
    for _, p in ipairs(w:pages()) do
        if not p.heading then
            for _, r in ipairs(w:rowsFor(p)) do
                if (name and r.opt and r.opt.name == name) or (control and r.control == control) or (entry and r.entry == entry) then return r end
            end
        end
    end
    return nil
end
local function tick() local r = rowOf("disableLightningDuringStorms"); if need(r, "set-up: the storms' row") then MM.pauseOpts:activateRow(r) end end
local function texture() local r = rowOf("maxVehicleTextureSize"); if need(r, "set-up: the texture size's row") then MM.pauseOpts:nudge(r, tex() == 1 and 1 or -1) end end
local function tidy()
    if S.fail then S.fail.apply, S.fail = S.failWas, nil end
    core:setOptionMaxVehicleTextureSize(S.tex)
    if up() then
        local w, x = MM.pauseOpts, MM.pauseSandbox
        if w.confirm then w:setConfirm(false) end
        if x.confirm then x:setConfirm(false) end
        if x:isVisible() and x:anyChanged() then x:undoAll() end
        opts():toUI()
        opts().gameOptions.changed = false
        w:snapshot()
        ZeD.openPauseScreen()
    end
end
local function part() Q.step(5, function() if not S.dead then tidy(); S.ok = true end end); Q.step(30, function() end) end
local function pause(what, pad)
    if pad then P.tap(step, "Start") else step(5, esc) end
    waitFor(1, 200, up, function(ok) need(ok, "set-up: " .. what .. ": the pause screen is up", words()) end)
    step(20, function() end)
end
local function options(what, pad)
    pause(what, pad)
    step(1, function() MM.openOptions() end)
    waitFor(5, 200, function() return MM.pauseView == "options" and MM.pauseOpts:isVisible() end, function(ok) need(ok, "set-up: " .. what .. ": Options is up", words()) end)
    step(30, function() end)
end
local function asks(what, pad)
    if pad then P.tap(step, "Start") else step(5, esc) end
    step(10, function() need(up() and MM.pauseOpts.confirm == "back", "set-up: " .. what .. ": it asks", words()) end)
end
local function played(what, good, detail)
    waitFor(5, 150, function() return not up() end, function() end)
    step(20, function() Q.check(not up() and not MM.pauseOpts.confirm and (not good or good()), what, words() .. (detail and (", " .. detail()) or "")) end)
end

Q.step(1, function()
    ZEDQA_HOME("fx_left")
    S.was, S.st, S.tex, S.key = RT.isOpen(), storm(), tex(), mainKey()
    S.eng, S.scare, S.rain = core:getOptionVehicleEngineVolume(), core:getOptionJumpScareVolume(), core:getOptionPrecipitationSpeedMultiplier()
    RT.pairShut()
    if getGameSpeed() == 0 then ZEDQA_SPEED(1) end
end)
Q.step(30, function()
    if not (MM.pauseOpts and MM.pauseSandbox and not up() and P.on()) then S.dead, S.ok = true, false; Q.check(false, "set-up: the pause windows and the stand-in controller", words()) end
end)

-- ===================================================================== leave-4: an Apply that fails
part()
options("an Apply that fails")
step(1, tick)
asks("an Apply that fails")
step(1, function()
    for _, g in ipairs(opts().gameOptions.options) do if g.name == "disableLightningDuringStorms" then S.fail, S.failWas = g, g.apply end end
    S.fail.apply = function() error("QA: this option cannot be applied") end
    local ok, err = pcall(press, "confirm:apply")
    S.fail.apply, S.fail = S.failWas, nil
    need(not ok and up(), "set-up: that Apply fails, and the pause screen is still up", tostring(err) .. ", " .. words())
end)
step(10, function() S.after = words(); press("back") end)
step(10, function() if MM.pauseOpts.confirm == "back" then press("confirm:yes") end end)
step(30, function()
    Q.check(up() and MM.pauseView == "pause" and not MM.pauseOpts.confirm and storm() == S.st, "punch 345 leave-4 Back after an Apply that failed: the pause screen, not the game",
        words() .. ", after the failed Apply: " .. S.after)
end)

-- ===================================================================== 344: a way back held, and the window opened fresh
part()
options("a way back held")
step(1, tick)
asks("a way back held")
step(1, function() S.held = MM.pauseOpts._leaveGo ~= nil; ZeD.openPauseScreen() end)
waitFor(5, 150, function() return not up() end, function(ok) need(ok and S.held, "set-up: a way back was held, and the pause screen was shut past the question", words()) end)
step(30, function() end)
options("the window opened fresh")
step(1, function()
    Q.check(not MM.pauseOpts.confirm and MM.pauseOpts._leaveGo == nil and MM.pauseOpts:changedCount() == 0, "punch 344 Options opened fresh: no question, no way back held, nothing changed",
        words() .. ", held " .. tostring(MM.pauseOpts._leaveGo))
    tick()
end)
step(10, function() press("back") end)
step(10, function() if need(MM.pauseOpts.confirm == "back", "set-up: Back asks", words()) then press("confirm:apply") end end)
step(40, function()
    Q.check(up() and MM.pauseView == "pause" and storm() ~= S.st, "punch 344 Back and Apply in the fresh window: applied, and the pause screen stays", words())
    core:setOptionDisableLightningDuringStorms(S.st)
end)

-- ===================================================================== leave-6: Discard after an Apply, two volumes and the rain's speed
local LIVE = {
    { "vehicleEngineVolume", "the engine's volume", function() return core:getOptionVehicleEngineVolume() end },
    { "jumpscareVolume", "the jump scares' volume", function() return core:getOptionJumpScareVolume() end },
    { "precipitationSpeedMultiplier", "the rain's speed", function() return core:getOptionPrecipitationSpeedMultiplier() end },
}
part()
options("Discard after an Apply")
step(1, function()
    S.rows, S.first, S.set, S.last = {}, {}, {}, {}
    for i, l in ipairs(LIVE) do
        S.rows[i], S.first[i] = rowOf(l[1]), l[3]()
        if not need(S.rows[i], "set-up: the row of " .. l[2]) then return end
        local dir = S.rows[i].kind == "slider" and S.first[i] > 0.5 and -1 or (S.first[i] >= 8 and -1 or 1)
        S.rows[i].qaDir = dir
        MM.pauseOpts:nudge(S.rows[i], dir); MM.pauseOpts:nudge(S.rows[i], dir)
    end
end)
step(10, function()
    MM.pauseOpts:apply(false)
    for i, l in ipairs(LIVE) do S.set[i] = l[3]() end
end)
step(20, function()
    for i, l in ipairs(LIVE) do need(S.ok and math.abs(S.set[i] - S.first[i]) > 0.005, "set-up: " .. l[2] .. " is changed and applied", tostring(S.first[i]) .. " to " .. tostring(S.set[i])) end
    if not S.ok then return end
    for i, l in ipairs(LIVE) do
        local r = rowOf(l[1])
        MM.pauseOpts:nudge(r, S.rows[i].qaDir); MM.pauseOpts:nudge(r, S.rows[i].qaDir)
        S.last[i] = l[3]()
    end
end)
step(10, function() press("discard") end)
step(10, function() if need(MM.pauseOpts.confirm == "discard", "set-up: Discard changes asks", words()) then press("confirm:yes") end end)
step(10, function()
    for i, l in ipairs(LIVE) do
        local now = l[3]()
        Q.check(math.abs(now - S.set[i]) < 0.005 and math.abs(S.last[i] - S.set[i]) > 0.005, "punch 345 leave-6 Discard after an Apply: " .. l[2] .. " goes back to what was applied",
            "first " .. tostring(S.first[i]) .. ", applied " .. tostring(S.set[i]) .. ", then " .. tostring(S.last[i]) .. ", after Discard " .. tostring(now))
    end
    Q.check(up() and MM.pauseView == "options" and MM.pauseOpts:changedCount() == 0, "punch 345 ... and the window stays, with nothing counted as changed", words())
end)

-- ===================================================================== 344: Start with a key being set
-- a key of the game's own list that is set, and one that nothing uses
local function entryOf(id)
    for _, e in ipairs(MainOptions.keyText or {}) do
        if not e.value and e.txt and (e.txt:getName() == id or tostring(e.txt:getName()) == tostring(id)) then return e end
    end
    return nil
end
local function anyEntry()
    for _, e in ipairs(MainOptions.keyText or {}) do
        if not e.value and e.txt and not e.isModBind and (e.keyCode or 0) > 1 and rowOf(nil, nil, e) then return e end
    end
    return nil
end
part()
step(1, function() RT.pairShut(); P.jd.focus = nil end)
options("Start with a key being set", true)
step(5, function()
    S.e = anyEntry()
    if not need(S.e, "set-up: a key that is set") then return end
    S.code = S.e.keyCode
    MM.pauseOpts:activateRow(rowOf(nil, nil, S.e))
end)
step(10, function() need(MM.pauseOpts.confirm == "key", "set-up: the row waits for its key", words()) end)
P.tap(step, "Start")
step(10, function()
    Q.check(up() and MM.pauseView == "options" and not MM.pauseOpts.confirm and S.e.keyCode == S.code and MM.pauseOpts:changedCount() == 0 and P.jd.focus == MainScreen.instance,
        "punch 344 Start with a key being set: that alone is taken back, the window stays with the old key", words() .. ", key " .. tostring(S.e.keyCode) .. ", it was " .. tostring(S.code))
end)
P.tap(step, "Start")
played("punch 344 (guard) Start once more, with nothing changed: on to the game")

-- ===================================================================== 342: Apply at the question in Sandbox options
local function sandValue() return tostring(getSandboxOptions():getOptionByName(S.name):getValueAsString()) end
local function sandbox(pad)
    local how = pad and "with the controller" or "with the mouse"
    part()
    step(1, function() RT.pairShut(); P.jd.focus = nil end)
    pause("Sandbox options", pad)
    step(1, function() MM.openSandboxIG() end)
    waitFor(5, 200, function() return MM.pauseView == "sandbox" and MM.pauseSandbox:isVisible() end, function(ok) need(ok, "set-up: Sandbox options: the window is up", words()) end)
    step(20, function()
        local w = MM.pauseSandbox
        S.name = nil
        for _, r in ipairs(w:allRows()) do
            if not S.name and r.kind == "tick" and not w:rowDisabled(r) then
                S.name, S.row, S.old = r.name, r, w:rowValue(r)
                w:setRowValue(r, S.old == "true" and "false" or "true")
                w:refreshDiff(true)
            end
        end
        need(S.name ~= nil and w:anyChanged() and sandValue() == S.old, "set-up: a setting is changed and not applied", tostring(S.name))
    end)
    if pad then P.tap(step, "Start") else step(5, esc) end
    step(10, function() need(up() and MM.pauseSandbox.confirm == "close", "set-up: Sandbox options asks", words()) end)
    if pad then P.tap(step, "A") else step(5, function() press("confirm:yes") end) end
    step(10, function()
        S.asked = Q.check(up() and MM.pauseView == "sandbox" and MM.pauseSandbox.confirm == "apply" and sandValue() == S.old,
            "punch 342 Apply at the question in Sandbox options, " .. how .. ": its own question, nothing applied yet", words() .. ", " .. S.name .. " " .. sandValue())
        S.ok = S.asked
    end)
    if pad then
        -- (what a second A does where the mark is left: on the first changed setting, it changes that back)
        step(10, function()
            S.marked = MM.pauseSandbox.focusId == "confirm:yes"
            Q.check(S.marked, "punch 342 with the controller: the mark is on Apply when that question comes", words())
            core:TakeFullScreenshot("zqa_fx_left_2_sandbox_question.png")
        end)
        step(40, function() end)
        P.tap(step, "A")
        step(10, function()
            local w = MM.pauseSandbox
            if not S.marked then
                Q.skip("what A does at that question", words() .. ", still changed: " .. tostring(w:anyChanged()) .. ", " .. S.name .. " in the window " .. tostring(w:rowValue(S.row)) .. ", in the game " .. sandValue())
                if not w:anyChanged() then w:setRowValue(S.row, S.old == "true" and "false" or "true"); w:refreshDiff(true) end
                w.focusId = "confirm:yes"
            end
        end)
        step(10, function() if not S.marked then P.down("A") end end)
        step(5, function() P.up() end)
        step(8, function() end)
    else step(5, function() press("confirm:yes") end) end
    step(20, function()
        Q.check(up() and MM.pauseView == "sandbox" and not MM.pauseSandbox.confirm and not MM.pauseSandbox:anyChanged() and sandValue() ~= S.old,
            "punch 342 ... and Apply there: applied, and the window stays", words() .. ", " .. S.name .. " " .. sandValue() .. ", it was " .. S.old)
    end)
    if pad then P.tap(step, "Start") else step(5, esc) end
    played("punch 342 (guard) then " .. (pad and "Start" or "Escape") .. " goes on to the game at once")
    step(1, function() getSandboxOptions():getOptionByName(S.name):parse(S.old); getSandboxOptions():toLua(); S.name = nil end)
end
sandbox(false)
sandbox(true)

-- ===================================================================== 339: ZeD setup, a switch and a slider
local function zedOption(id)
    for _, md in pairs(PZAPI.ModOptions.Data) do
        local o = md.dict and md.dict[id]
        if o and o.element then return o end
    end
    return nil
end
local function zedRow(id, dir)
    S.o = zedOption(id)
    local r = S.o and rowOf(nil, S.o.element)
    if not need(r, "set-up: ZeD setup's row " .. id) then return end
    S.v = S.o:getValue()
    if dir then MM.pauseOpts:nudge(r, dir) else MM.pauseOpts:activateRow(r) end
    S.v2 = S.o.element.selected
    need(S.v2 ~= S.v and MM.pauseOpts:changedCount() == 1, "set-up: " .. id .. " is changed and not applied", tostring(S.v) .. " to " .. tostring(S.v2) .. ", " .. words())
end
local function vals() return "the value was " .. tostring(S.v) .. ", picked " .. tostring(S.v2) .. ", now " .. tostring(S.o and S.o:getValue()) end
part()
options("a switch of ZeD setup, Escape")
step(5, function() zedRow("putBack") end)
step(5, esc)
step(10, function() S.ok = Q.check(up() and MM.pauseOpts.confirm == "back", "punch 339 a switch of ZeD setup changed: Escape asks", words()) end)
step(5, function() press("confirm:yes") end)
played("punch 339 ... and Discard changes goes on to the game with the old value", function() return S.o:getValue() == S.v and S.o.element.selected == S.v end, vals)
part()
step(1, function() RT.pairShut(); P.jd.focus = nil end)
options("a slider of ZeD setup, Start", true)
step(5, function() S.see = zedOption("hudSee"):getValue(); zedRow("hudSee", S.see > 1 and -1 or 1) end)
P.tap(step, "Start")
step(10, function() S.ok = Q.check(up() and MM.pauseOpts.confirm == "back" and MM.pauseOpts.focusId == "confirm:apply", "punch 339 the slider of the HUD's See-through changed: Start asks", words()) end)
P.tap(step, "A")
played("punch 339 ... and Apply with the controller goes on to the game with the new value", function() return S.o:getValue() == S.v2 and ZeD.Settings.hudSee() == ZeD.Settings.hudSeeKeys[S.v2] end, vals)
options("the slider back, Escape")
step(5, function() zedRow("hudSee", S.v2 < S.see and 1 or -1) end)
step(5, esc)
step(10, function() if need(MM.pauseOpts.confirm == "back", "set-up: Escape asks", words()) then press("confirm:apply") end end)
played("punch 339 the slider put back, Escape and Apply: on to the game with that value", function() return S.o:getValue() == S.see end, vals)

-- ===================================================================== leave-2's other two ways: B and the close box at the restart note
local function noteBy(how, pad)
    local function answer() if pad then P.tap(step, "B") else step(1, function() MM.pauseOpts:close() end) end end
    part()
    step(1, function() RT.pairShut(); P.jd.focus = nil end)
    options("the restart note, " .. how, pad)
    step(1, texture)
    asks("the restart note, " .. how, pad)
    step(5, function() press("confirm:apply") end)
    waitFor(2, 150, function() return MM.pauseOpts.confirm == "restart" end, function(ok) need(ok, "set-up: Apply brings the restart note", words()) end)
    step(20, function() S.now = tex() end)
    answer()
    played("punch 345 " .. how .. " at the restart note, after leaving: on to the game with the new value", function() return tex() == S.now and tex() ~= S.tex end)
    part()
    options("the restart note by Apply alone, " .. how, pad)
    step(1, texture)
    step(5, function() press("apply") end)
    waitFor(2, 150, function() return MM.pauseOpts.confirm == "restart" end, function(ok) need(ok, "set-up: Apply alone brings the restart note", words()) end)
    step(20, function() S.now = tex() end)
    answer()
    step(20, function()
        Q.check(up() and MM.pauseView == "options" and not MM.pauseOpts.confirm and MM.pauseOpts:changedCount() == 0 and tex() == S.now and tex() ~= S.tex,
            "punch 345 " .. how .. " at the restart note, after Apply alone: answered, the window stays with nothing counted as changed", words())
    end)
end
noteBy("B", true)
noteBy("the close box", false)

-- ===================================================================== real keys
local function key(n, scan) step(n, function() print("ZEDQA KEY " .. scan) end) end
part()
step(1, function() RT.pairShut() end)
key(5, 1)
waitFor(1, 600, up, function(ok) S.real = ok; need(ok, "set-up: a real Escape sent to this window brings the pause screen (is key_post.ps1 running?)", words()) end)
step(30, function() MM.openOptions() end)
waitFor(5, 200, function() return MM.pauseView == "options" and MM.pauseOpts:isVisible() end, function(ok) need(ok, "set-up: Options is up", words()) end)
step(30, function()
    S.e = anyEntry()
    if not need(S.e, "set-up: a key that is set") then return end
    S.code = S.e.keyCode
    MM.pauseOpts:activateRow(rowOf(nil, nil, S.e))
end)
step(20, function() need(MM.pauseOpts.confirm == "key", "set-up: the row waits for its key", words()) end)
key(1, 1)
waitFor(1, 600, function() return MM.pauseOpts.confirm ~= "key" or not up() end, function(ok) need(ok, "set-up: the second real Escape came", words()) end)
step(30, function()
    Q.check(up() and MM.pauseView == "options" and MM.pauseOpts.confirm == "dup" and S.e.keyCode == S.code,
        "punch 339 a real Escape while a key is being set: it is taken for that key, the question that it has another use stands, the pause screen stays", words() .. ", key " .. tostring(S.e.keyCode))
end)
step(1, function() core:TakeFullScreenshot("zqa_fx_left_1_escape_as_key.png") end)
step(40, function() end)
key(1, 1)
waitFor(1, 600, function() return not MM.pauseOpts.confirm or not up() end, function(ok) need(ok, "set-up: the third real Escape came", words()) end)
step(30, function()
    Q.check(up() and MM.pauseView == "options" and not MM.pauseOpts.confirm and S.e.keyCode == S.code and MM.pauseOpts:changedCount() == 0,
        "punch 339 ... and a real Escape at that question: the old key, still in Options, nothing changed", words() .. ", key " .. tostring(S.e.keyCode))
end)
key(1, 1)
waitFor(1, 600, function() return not up() end, function() end)
step(20, function() Q.check(not up(), "punch 339 (guard) a real Escape with nothing changed goes on to the game", words()) end)

-- leave-5: a new Main menu key
part()
options("a new Main menu key")
step(5, function()
    local held = {}
    for _, v in ipairs(MainOptions.keyText) do if not v.value and v.keyCode then held[v.keyCode] = true end end
    S.new = nil
    for _, k in ipairs({ Keyboard.KEY_BACKSLASH, Keyboard.KEY_SEMICOLON, Keyboard.KEY_APOSTROPHE, Keyboard.KEY_COMMA, Keyboard.KEY_EQUALS }) do
        if not S.new and not held[k] then S.new = k end
    end
    S.m = entryOf(KeybindId.MAIN_MENU)
    local r = S.m and rowOf(nil, nil, S.m)
    if need(S.new and r and S.real, "set-up: the Main menu key's row, a key that is free, and real keys", tostring(S.new)) then MM.pauseOpts:activateRow(r) end
end)
step(20, function() if need(MM.pauseOpts.confirm == "key", "set-up: the row waits for its key", words()) then print("ZEDQA KEY " .. S.new) end end)
waitFor(1, 600, function() return MM.pauseOpts.confirm ~= "key" end, function(ok) need(ok and S.m.keyCode == S.new and mainKey() == S.key, "set-up: the new key is taken and not applied", words() .. ", key " .. tostring(S.m.keyCode)) end)
key(20, 1)
waitFor(1, 600, function() return MM.pauseOpts.confirm == "back" or not up() end, function(ok) need(ok and up(), "set-up: a real Escape asks", words()) end)
step(10, function() press("confirm:apply") end)
played("punch 345 leave-5 Escape and Apply with a new Main menu key: on to the game", function() return mainKey() == S.new end, function() return "the Main menu key is " .. tostring(mainKey()) .. ", it was " .. tostring(S.key) end)
step(1, function() if up() then need(false, "leave-5: the pause screen stayed, the rest of this part is left") else print("ZEDQA KEY " .. S.new) end end)
waitFor(1, 600, up, function() end)
step(20, function() S.ok = Q.check(up(), "punch 345 leave-5 the new key, a real press: the pause screen comes", words()) end)
step(1, function() print("ZEDQA KEY " .. S.new) end)
waitFor(1, 600, function() return not up() end, function() end)
step(20, function() Q.check(not up(), "punch 345 leave-5 ... and goes with it", words()) end)

Q.mark()
Q.step(5, function() P.up(); tidy() end)
Q.step(20, function()
    P.off()
    ZeD.Input.Detector.setLockedMode(nil)
    core:addKeyBinding(KeybindId.MAIN_MENU, S.key, 0, false, false, false)
    local m = entryOf(KeybindId.MAIN_MENU)
    if m then m.keyCode, m.shift, m.ctrl, m.alt = S.key, nil, nil, nil end
    pcall(MainOptions.saveKeys)
    if S.name then getSandboxOptions():getOptionByName(S.name):parse(S.old); getSandboxOptions():toLua() end
    local o = zedOption("hudSee")
    if S.see and o:getValue() ~= S.see then o:setValue(S.see); PZAPI.ModOptions:save() end
    core:setOptionMaxVehicleTextureSize(S.tex)
    core:setOptionDisableLightningDuringStorms(S.st)
    core:setOptionVehicleEngineVolume(S.eng)
    core:setOptionJumpScareVolume(S.scare)
    core:setOptionPrecipitationSpeedMultiplier(S.rain)
    core:saveOptions()
    opts():toUI()
    opts().gameOptions.changed = false
    Qc.release()
    Q.check(not up() and mainKey() == S.key and tex() == S.tex and storm() == S.st and core:getOptionVehicleEngineVolume() == S.eng and core:getOptionJumpScareVolume() == S.scare
        and math.abs(core:getOptionPrecipitationSpeedMultiplier() - S.rain) < 0.005 and JoypadState.players[1] == nil, "put back: no pause, the key, the settings and no controller", words())
    if S.was then RT.pairOpen() else RT.pairShut() end
end)
Q.start()
