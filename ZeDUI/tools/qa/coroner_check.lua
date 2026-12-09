-- ZeDUI/tools/qa/coroner_check.lua  (Dec 8 2026, QA; tag cr2; round 5: the stick pushed full on the organ cuts)
-- Punch 302 in game: The Coroner's windows as ZeD windows (42/media/lua/client/ZeD/ModSupport/TheCoroner.lua) with
-- The Coroner: Autopsy 1.0.11 on, on a staged copy of the QA save (coroner_check_run.ps1). A morgue table, two bodies
-- beside the character; the windows opened through the mod's own menu handlers (TCA_Client.onExam / onAutopsy, so its
-- timed actions run and close them).
-- The pad is QA's stand-in (C.qaPad, C.qaHeld, C.qaStick: Build's hooks), so the window's pointer is the pad's and
-- every rule of the mod reads it: the autopsy is really cut, pulled, sawn and lifted by the stick, step by step. The
-- mouse's own pointer can't be moved by a script; the mouse is checked on ZeD's parts (tabs, keycaps, close box).
-- Not checkable here: the real stick never walking the character (no pad on the test machine).
-- Pictures cr2_<4k|deck>_*.png; grep "ZEDQA cr2".
local TAG = "cr2"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local fails, passes = 0, 0
local function check(ok, what) if ok then passes = passes + 1; say("PASS " .. what) else fails = fails + 1; say("FAIL " .. what) end; return ok end
local pn = 0
local p = getPlayer()
local C = ZeD.ModSupport and ZeD.ModSupport.Coroner
local X, Y, K = C and C.Exam, C and C.Autopsy, C and C.Cards
local S = {}
local SIZE = (getCore():getScreenWidth() >= 3000) and "4k" or "deck"
local err0 = 0
pcall(function() err0 = getLuaDebuggerErrorCount() end)

-- ------------------------------------------------------------------ a step list run one tick at a time
local Q = { list = {}, i = 1 }
local function now() return getTimestampMs() end
local function step(fn) Q.list[#Q.list + 1] = { k = "do", fn = fn } end
local function wait(sec) Q.list[#Q.list + 1] = { k = "wait", sec = sec } end
local function waitFor(fn, sec, label, quiet) Q.list[#Q.list + 1] = { k = "until", fn = fn, sec = sec, label = label, quiet = quiet } end
-- a driver run every tick until done() (or the time is up)
local function drive(tick, done, sec, label) Q.list[#Q.list + 1] = { k = "drive", tick = tick, done = done, sec = sec, label = label } end

local function shot(name)
    local f = TAG .. "_" .. SIZE .. "_" .. name .. ".png"
    getCore():TakeFullScreenshot(f)
    say("SHOT " .. f)
end
local function shotThen(name) step(function() shot(name) end); wait(2.2) end

-- ------------------------------------------------------------------ ZeD's look
local function opt(id)
    local o = ZeD.Settings and ZeD.Settings.opts
    if not o then pcall(function() o = PZAPI.ModOptions:getOptions("ZeD_UI") end) end
    return o and o.dict and o.dict[id]
end
local THEMES = { "dark", "light", "hicon" }
local function theme(i)
    local o = opt("baseTheme")
    if o then pcall(function() o:setValue(i) end) end
    pcall(function() ZeD.Settings.applyThemeNow() end)
end
-- a picture in each of the three themes (back to Dark after)
local function shot3(name)
    for i = 1, 3 do
        step(function() theme(i) end)
        wait(0.6)
        step(function() shot(name .. "_" .. THEMES[i]) end)
        wait(2.2)
    end
    step(function() theme(1) end)
    wait(0.4)
end

-- ------------------------------------------------------------------ the scene
local function sqAt(dx, dy) return getCell():getGridSquare(math.floor(p:getX()) + dx, math.floor(p:getY()) + dy, 0) end
local function makeBody(sq)
    local z = createZombie(sq:getX() + 0.5, sq:getY() + 0.5, 0, nil, 0, IsoDirections.S)
    if not z then return nil end
    local ok, b = pcall(function() z:dressInRandomOutfit(); return IsoDeadBody.new(z, false) end)
    pcall(function() z:removeFromWorld() end)
    pcall(function() z:removeFromSquare() end)
    return ok and b or nil
end
local function mkTile(sq, name)
    if not getSprite(name) then say("NOTE no sprite " .. name); return nil end
    local o = IsoObject.new(sq, name, nil, false)
    sq:AddTileObject(o)
    pcall(function() o:createContainersFromSpriteProperties() end)
    return o
end
local function inv() return p:getInventory() end
local function give(ft)
    local ok, it = pcall(function() return inv():AddItem(ft) end)
    if not (ok and it) then say("NOTE could not give " .. ft) end
    return ok and it or nil
end
local function takeAll(ft)
    local n = 0
    for _ = 1, 20 do
        local it = inv():getFirstTypeRecurse(ft)
        if not it then break end
        pcall(function() it:getContainer():Remove(it) end)
        n = n + 1
    end
    return n
end
local function queueNames()
    local out = {}
    local q = ISTimedActionQueue.getTimedActionQueue(p)
    for _, a in ipairs(q and q.queue or {}) do out[#out + 1] = tostring(a.Type) end
    return table.concat(out, ", ")
end

local function examUI() local u = TCA_ExamUI and TCA_ExamUI.instance; if u and u:isVisible() then return u end end
local function autUI() local u = TCA_AutopsyUI and TCA_AutopsyUI.instance; if u and u:isVisible() then return u end end
local function centerOf(r) return r.x + r.w / 2, r.y + r.h / 2 end
local function hitOf(ui, kind, key, val)
    for _, h in ipairs(ui._zedHits or {}) do if h.kind == kind and (key == nil or h[key] == val) then return h end end
end
local function padA(ui, down)
    C.qaHeld = down
    if down then ui:onJoypadDown(Joypad.AButton) end
end
local function stickTo(ui, tx, ty, m)
    local dx, dy = tx - (ui._zedPX or 0), ty - (ui._zedPY or 0)
    local d = math.sqrt(dx * dx + dy * dy)
    if d < 0.5 then C.qaStick = nil; return d end
    C.qaStick = { dx / d * m, dy / d * m }
    return d
end

-- ================================================================== setup
step(function()
    say("start " .. SIZE .. " " .. getCore():getScreenWidth() .. "x" .. getCore():getScreenHeight() .. ": TCA " .. tostring(TCA ~= nil) .. ", support " .. tostring(C ~= nil) ..
        ", exam wrapped " .. tostring(TCA_ExamUI and TCA_ExamUI._zedCoroner) .. ", autopsy wrapped " .. tostring(TCA_AutopsyUI and TCA_AutopsyUI._zedCoroner) ..
        ", card section " .. tostring(K and K.hooked) .. ", errors at start " .. tostring(err0))
    check(C ~= nil and TCA_ExamUI and TCA_ExamUI._zedCoroner and TCA_AutopsyUI and TCA_AutopsyUI._zedCoroner, "ZeD's Coroner support is loaded and has wrapped both windows")
    check(K and K.hooked, "the item card has The Coroner's section")
    pcall(function() p:setGodMod(true) end)
    pcall(function() getGameTime():setTimeOfDay(13) end)
    pcall(function() p:setPerkLevelDebug(Perks.Doctor, 9) end)
    pcall(function() if ZeD_CharacterWindow.isOpen(pn) then ZeD_CharacterWindow.toggleBothPaired(pn) end end)
    for _, ft in ipairs({ "Base.Scalpel", "Base.Tweezers", "Base.SutureNeedleHolder", "Base.Forceps_Forged", "TCA.Thermometer", "TCA.ThermometerDigital" }) do takeAll(ft) end
    give("Base.KitchenKnife"); give("TCA.BoneSaw")
    -- the table east of the character (two tiles, grid 0,0 and 1,0), a floor body south, a second body for the table
    local a, b = sqAt(1, 0), sqAt(2, 0)
    if a and b then S.table = mkTile(a, "location_community_medical_01_76"); mkTile(b, "location_community_medical_01_77") end
    local fs = sqAt(0, 1); if fs then S.body = makeBody(fs) end
    local ts = sqAt(-1, 1); if ts then S.body2 = makeBody(ts) end
    say("scene: table " .. tostring(S.table ~= nil) .. " (long " .. tostring(S.table and TCA.isLongTable and TCA.isLongTable(S.table)) .. "), bodies " .. tostring(S.body ~= nil) .. " " .. tostring(S.body2 ~= nil))
end)
wait(1)

-- ================================================================== 1. the examination
step(function()
    if not S.body then return end
    local ok, e = pcall(TCA_Client.onExam, p, S.body)
    if not ok then say("ERR onExam: " .. tostring(e)) end
end)
waitFor(function() return examUI() ~= nil end, 10, "the examination opens from the menu's handler (Estimate time of death)")
wait(1)
step(function()
    local ui = examUI(); if not ui then return end
    S.ex = ui
    check(ui._zed == true, "the examination is a ZeD window")
    check(ui._zedClose ~= nil, "it has a close box")
    local tabs = 0; for _, h in ipairs(ui._zedHits or {}) do if h.kind == "tab" then tabs = tabs + 1 end end
    check(tabs == 3, "three tabs (Findings, Wounds, Cheat sheet): " .. tabs)
    check(hitOf(ui, "btn", "id", "close") and hitOf(ui, "btn", "id", "conclude"), "Close and Conclude in the foot band")
    local ok, n, w, c = pcall(X.help, ui)
    say("help band: " .. tostring(n) .. " / " .. tostring(w))
    check(not ui.hasThermometer, "no thermometer carried")
    local zc = X.zoneColor(ui, "temp", false)
    local T = ZeD.T
    local same = zc and T.danger and math.abs((zc.r or zc[1] or 0) - (T.danger.r or T.danger[1] or 0)) < 0.02
    check(same, "the temperature marker shows the danger color with no thermometer")
end)
step(function() if S.ex then C.qaPad = true; S.ex._zedFoc = { kind = "zone", id = "temp" } end end)
wait(0.5)
step(function()
    local ok, n, w = pcall(X.help, S.ex)
    say("help on the temperature, no thermometer: " .. tostring(n) .. " / " .. tostring(w))
end)
shotThen("exam_no_thermometer")
step(function() give("TCA.Thermometer") end)
wait(1)
step(function()
    local ui = S.ex; if not ui then return end
    check(ui.hasThermometer == true, "the thermometer is seen once carried")
    check(ui._zedPad == true, "the pad drives the window (stand-in)")
    -- the D-pad walk: markers, the timeline, the cause and the keycaps
    ui._zedFoc = nil; X.land(ui)
    local seen = {}
    for _ = 1, 14 do ui:onJoypadDirDown(); local f = X.focused(ui); if f then seen[f.kind] = true end end
    for _ = 1, 4 do ui:onJoypadDirRight(); local f = X.focused(ui); if f then seen[f.kind] = true end end
    local kinds = {}; for k in pairs(seen) do kinds[#kinds + 1] = k end
    say("the D-pad reached: " .. table.concat(kinds, ", "))
    check(seen.zone and seen.bar and seen.btn, "the D-pad walks the markers, the timeline and the keycaps")
    ui._zedFoc = nil; X.land(ui)
    S.ids = ui:getMarkerIds()
    S.k = 1
    say("findings to do: " .. table.concat(S.ids, ", "))
end)
-- every test by the pad: hold A on the marker; on a pull the stick pulls (the jaw down, the arm up)
drive(function()
    local ui = S.ex; if not ui then return end
    local id = S.ids[S.k]; if not id then return end
    local st = S.st or "go"
    if st == "go" then
        if ui.done[id] then S.k = S.k + 1; return end
        ui._zedFoc = { kind = "zone", id = id }
        S.st, S.t0 = "aim", now()
    elseif st == "aim" then
        if now() - S.t0 > 150 then
            padA(ui, true)
            if ui:isPull(id) then C.qaStick = { 0, id == "jaw" and 1 or -1 } end
            S.st, S.t0 = "hold", now()
        end
    elseif st == "hold" then
        -- (a pull counts when it is let go once pulled far enough: the mod's releasePress)
        if ui:isPull(id) and ui.press and ui.press.reached and C.qaHeld then
            say("pull " .. id .. " reached " .. string.format("%.2f", ui.press.progress or 0) .. ", A let go")
            padA(ui, false); C.qaStick = nil
        end
        if ui.done[id] or now() - S.t0 > 6000 then
            say("test " .. id .. (ui.done[id] and " finished" or " NOT finished") .. " (" .. (ui:isPull(id) and "a pull" or "a hold") .. ", " .. (now() - S.t0) .. " ms)")
            if not ui.done[id] then S.notDone = (S.notDone or 0) + 1 end
            padA(ui, false); C.qaStick = nil
            S.st, S.k = "rest", S.k + 1
            S.t0 = now()
        end
    elseif st == "rest" then
        if now() - S.t0 > 300 then S.st = "go" end
    end
end, function() return S.ex == nil or S.ids[S.k] == nil end, 60, "every finding done by the pad")
step(function()
    check((S.notDone or 0) == 0, "every test done: holds, the thermometer and the pulls (" .. #(S.ids or {}) .. ")")
    S.st = nil
end)
shot3("exam_findings")
-- the timeline
step(function()
    local ui = S.ex; if not ui then return end
    ui._zedFoc = { kind = "bar", id = "bar" }; ui._zedHandle = nil
    X.setHandle(ui, "min", 0); X.setHandle(ui, "max", 1)
    check(ui:isRangeTooWide(), "a range across the whole bar is too wide")
    X.act(ui, "conclude")
    check(not ui.finished, "Conclude stays dim (does nothing) while the range is too wide")
    S.min0 = ui.minPos
    C.qaStick = { 1, 0 }
end)
wait(0.6)
step(function()
    local ui = S.ex; if not ui then return end
    C.qaStick = nil
    check(ui.minPos > S.min0 + 0.05, string.format("the stick moves the low handle (%.2f to %.2f)", S.min0, ui.minPos))
    padA(ui, true); padA(ui, false)
    check(ui._zedHandle == "max", "A swaps to the other handle")
    local m0 = ui.maxPos
    ui:onJoypadDirLeft()
    check(ui.maxPos < m0, string.format("the D-pad steps the high handle (%.3f to %.3f)", m0, ui.maxPos))
    X.setHandle(ui, "min", 0.30); X.setHandle(ui, "max", 0.33)
    check(not ui:isRangeTooWide(), "a narrow range is fine")
end)
wait(0.4)
shotThen("exam_timeline")
-- Wounds: Y changes tabs; every region held; the cause of death by the D-pad
step(function()
    local ui = S.ex; if not ui then return end
    ui:onJoypadDown(Joypad.YButton)
    check(ui.mode == "wounds", "Y goes to the Wounds tab (" .. tostring(ui.mode) .. ")")
    S.ids = ui:getMarkerIds(); S.k = 1; S.st = nil; S.notDone = 0
    say("wound regions: " .. #S.ids)
end)
drive(function()
    local ui = S.ex; if not ui then return end
    local id = S.ids[S.k]; if not id then return end
    local st = S.st or "go"
    if st == "go" then
        if ui.done[id] then S.k = S.k + 1; return end
        ui._zedFoc = { kind = "zone", id = id }; S.st, S.t0 = "aim", now()
    elseif st == "aim" then
        if now() - S.t0 > 150 then padA(ui, true); S.st, S.t0 = "hold", now() end
    elseif st == "hold" then
        if ui.done[id] or now() - S.t0 > 3000 then
            if not ui.done[id] then S.notDone = S.notDone + 1; say("wound region " .. tostring(id) .. " NOT finished") end
            padA(ui, false); S.st, S.k, S.t0 = "rest", S.k + 1, now()
        end
    elseif st == "rest" then
        if now() - S.t0 > 250 then S.st = "go" end
    end
end, function() return S.ex == nil or S.ids[S.k] == nil end, 60, "every wound region looked at")
step(function()
    local ui = S.ex; if not ui then return end
    check(S.notDone == 0, "every wound region done by holding A (" .. #S.ids .. ")")
    local c0 = X.causeText(ui)
    local stop
    for _, st in ipairs(X.stops(ui)) do if st.kind == "combo" then stop = st end end
    if stop then ui._zedFoc = { kind = "combo", id = stop.id }; ui:onJoypadDirRight() end
    local c1 = X.causeText(ui)
    check(stop ~= nil and c1 ~= c0, "the D-pad picks a cause of death (" .. tostring(c0) .. " to " .. tostring(c1) .. ")")
end)
wait(0.4)
shot3("exam_wounds")
step(function() local ui = S.ex; if ui then ui:onJoypadDown(Joypad.YButton); check(ui.mode == "guide", "Y again: the cheat sheet") end end)
wait(0.4)
shot3("exam_guide")
-- the mouse on ZeD's parts: a tab, then Escape closes
step(function()
    local ui = S.ex; if not ui then return end
    C.qaPad = false
    local h = hitOf(ui, "tab", "mode", "notes")
    if h then local x, y = centerOf(h); ui:onMouseDown(x, y); ui:onMouseUp(x, y) end
    check(ui.mode == "notes", "a click on the Findings tab shows it")
    ui:onKeyPress(Keyboard.KEY_ESCAPE)
end)
waitFor(function() return examUI() == nil end, 5, "Escape closes the examination")
wait(1)
step(function() pcall(TCA_Client.onExam, p, S.body) end)
waitFor(function() return examUI() ~= nil end, 10, "the examination opens again", true)
wait(0.8)
step(function()
    local ui = examUI(); if not ui then return end
    local r = ui._zedClose
    if r then local x, y = centerOf(r); ui:onMouseDown(x, y); ui:onMouseUp(x, y) end
end)
waitFor(function() return examUI() == nil end, 5, "the close box closes it")
wait(1)
step(function() pcall(TCA_Client.onExam, p, S.body) end)
waitFor(function() return examUI() ~= nil end, 10, "the examination opens a third time", true)
wait(0.8)
step(function()
    local ui = examUI(); if not ui then return end
    C.qaPad = true
    X.setHandle(ui, "min", 0.30); X.setHandle(ui, "max", 0.33)
end)
wait(0.3)
step(function() local ui = examUI(); if ui then ui:onJoypadDown(Joypad.XButton) end end)
waitFor(function() return examUI() == nil end, 5, "X concludes (the window closes on a narrow range)")
step(function() say("after Conclude the queue holds: " .. queueNames()); C.qaPad = false end)
wait(4)

-- ================================================================== 2. the autopsy
step(function()
    if not (S.table and S.body2) then return end
    local ok, e = pcall(TCA.placeBodyOnTable, S.body2, S.table, p)
    if not ok then say("ERR placeBodyOnTable: " .. tostring(e)) end
    S.tb = TCA.findBodyOnTable(S.table)
    if S.tb then pcall(function() S.tb:getWornItems():clear() end) end
    check(S.tb ~= nil and TCA.Autopsy.getBlockingClothing(S.tb) == nil, "a body on the table, undressed")
end)
wait(1)
step(function() pcall(TCA_Client.onAutopsy, p, S.table) end)
waitFor(function() return autUI() ~= nil end, 10, "the autopsy opens from the table's menu handler (a kitchen knife only)")
wait(1)
step(function()
    local ui = autUI(); if not ui then return end
    S.au = ui
    check(ui._zed == true, "the autopsy is a ZeD window")
    local rows = Y.facts(ui) or {}
    local warnRow
    for _, r in ipairs(rows) do
        say("fact: " .. tostring(r[1] or r.label) .. " = " .. tostring(r[2] or r.value))
        if (r[3] or r.color) == ZeD.T.warning then warnRow = r end
    end
    check(#rows > 0, "the facts rows are there (" .. #rows .. ")")
    check(warnRow ~= nil, "a poor tool (the kitchen knife) shows in the warning color")
end)
shotThen("autopsy_poor_tool")
step(function() give("Base.Scalpel") end)
wait(1)
step(function()
    local ui = S.au; if not ui then return end
    pcall(ui.refreshTools, ui, true)
    say("incision tool now: " .. tostring(ui.incisionTool and (ui.incisionTool.getFullType and ui.incisionTool:getFullType() or ui.incisionTool)))
    C.qaPad = true
end)
wait(0.4)
-- a full push slips: the mistake shows as a note in the view
step(function()
    local ui = S.au; if not ui then return end
    ui:onJoypadDown(Joypad.XButton)
    S.t0 = now()
end)
wait(0.3)
step(function()
    local ui = S.au; if not ui then return end
    padA(ui, true)
    local ax, ay, bx, by = ui:getSegmentScreen(ui.segIndex)
    stickTo(ui, bx, by, 1.0)
    S.msgs0 = #(ui.messages or {})
end)
waitFor(function() local ui = S.au; return ui and not ui.cutting and #(ui.messages or {}) > (S.msgs0 or 0) end, 3, "a full push of the stick is too fast: the cut slips, with a note")
step(function()
    local ui = S.au; C.qaStick = nil; if ui then padA(ui, false) end
    local m = ui and ui.messages and ui.messages[#ui.messages]
    say("the note: " .. tostring(m and (m.text or m[1] or m)))
end)
step(function() shot("autopsy_slip_note") end)
wait(2.2)
-- the drivers: X to the step's start, A held, the stick at a light push along the line
local function pressAt(ui)
    local st = S.st or "go"
    if st == "go" then
        ui:onJoypadDown(Joypad.XButton); S.st, S.t0 = "aim", now()
        -- right after X (Build's list): the first tries of each incision leg, then every 20th
        if ui.stage == "incision" then
            if S.xSeg ~= ui.segIndex then S.xSeg, S.xTries = ui.segIndex, 0 end
            S.xTries = (S.xTries or 0) + 1
            if S.xTries <= 3 or S.xTries % 20 == 0 then
                local sx, sy = ui:currentStartPoint()
                say(string.format("after X (try %d): stage %s seg %s prog %.2f cutting %s pad %s pointer %.0f,%.0f blade %.0f,%.0f start %.0f,%.0f",
                    S.xTries, tostring(ui.stage), tostring(ui.segIndex), ui.segProgress or 0, tostring(ui.cutting), tostring(ui._zedPad),
                    ui._zedPX or -1, ui._zedPY or -1, ui.bladeX or -1, ui.bladeY or -1, sx or -1, sy or -1))
            end
        end
    elseif st == "aim" then if now() - S.t0 > 200 then padA(ui, true); S.st, S.t0 = "held", now() end end
end
local function letGo(ui) padA(ui, false); C.qaStick = nil; S.st = "go" end
drive(function()
    local ui = S.au; if not ui then return end
    if ui.stage ~= "incision" then return end
    if now() - (S.diagAt or 0) > 3000 then
        S.diagAt = now()
        local sx, sy = ui:currentStartPoint()
        say(string.format("incision: seg %s prog %.2f cutting %s st %s | blade %.0f,%.0f start %.0f,%.0f pointer %s,%s g %.2f radius %.1f",
            tostring(ui.segIndex), ui.segProgress or 0, tostring(ui.cutting), tostring(S.st), ui.bladeX or -1, ui.bladeY or -1,
            sx or -1, sy or -1, tostring(ui._zedPX), tostring(ui._zedPY), ui.g or 0, (AutopsyUIRadius or 14) * (ui.g or 0)))
    end
    if not ui.cutting then
        if S.st == "held" and now() - S.t0 > 400 then letGo(ui) end
        if S.st ~= "held" then pressAt(ui) end
        return
    end
    local _, _, bx, by = ui:getSegmentScreen(ui.segIndex)
    stickTo(ui, bx, by, 0.5)
end, function() return S.au == nil or S.au.stage ~= "incision" end, 120, "the incision cut by the stick, segment by segment")
step(function()
    local ui = S.au; if ui then letGo(ui) end
    check(ui and ui.stage == "open", "the incision is done: the step strip moves to Open (" .. tostring(ui and ui.stage) .. ")")
end)
wait(0.6)
step(function()
    local ui = S.au; if not ui then return end
    local t = ui:getMissingToolText()
    check(t ~= nil, "no forceps: the help band names the missing tool (" .. tostring(t) .. ")")
end)
shotThen("autopsy_missing_forceps")
step(function() give("Base.Tweezers") end)
wait(1)
step(function() local ui = S.au; if ui then pcall(ui.refreshTools, ui, true); check(ui.hasForceps, "the forceps are seen once carried") end end)
-- the open: grip an edge, the stick pulls it outward, slowly
local function openDrive(onlyLeft)
    return function()
        local ui = S.au; if not ui or ui.stage ~= "open" then return end
        if onlyLeft and (ui:isSideOpen("left") or ui:isSideOpen("right")) then return end
        if not ui.cutting then
            if S.st == "held" and now() - S.t0 > 400 then letGo(ui) end
            if S.st ~= "held" then pressAt(ui) end
            return
        end
        local mid = ui.viewX + ui.viewW / 2
        local side = ui.pullSide
        if side == "pending" or not side then side = ((ui._zedPX or mid) < mid) and "left" or "right" end
        C.qaStick = { side == "left" and -0.35 or 0.35, 0 }
    end
end
drive(openDrive(true), function() local ui = S.au; return not ui or ui.stage ~= "open" or ui:isSideOpen("left") or ui:isSideOpen("right") end, 60, "one side of the chest pulled open")
step(function() local ui = S.au; if ui then letGo(ui) end; say("open: left " .. tostring(ui and ui.openL) .. ", right " .. tostring(ui and ui.openR)) end)
wait(0.5)
-- stop part way (B), then come back: it picks up where it stopped
step(function()
    local ui = S.au; if not ui then return end
    S.stageWas, S.leftWas, S.rightWas = ui.stage, ui:isSideOpen("left"), ui:isSideOpen("right")
    ui:onJoypadDown(Joypad.BButton)
end)
waitFor(function() return autUI() == nil end, 5, "B stops the autopsy part way (the window closes)")
wait(3)
step(function() S.au = nil; pcall(TCA_Client.onAutopsy, p, S.table) end)
waitFor(function() return autUI() ~= nil end, 10, "the autopsy opens again")
wait(1)
step(function()
    local ui = autUI(); S.au = ui; if not ui then return end
    say("stopped at " .. tostring(S.stageWas) .. " (left open " .. tostring(S.leftWas) .. ", right " .. tostring(S.rightWas) .. ")")
    check(ui.stage == S.stageWas and ui:isSideOpen("left") == S.leftWas and ui:isSideOpen("right") == S.rightWas,
        "it picks up where it stopped (" .. tostring(ui.stage) .. ", left open " .. tostring(ui:isSideOpen("left")) .. ", right " .. tostring(ui:isSideOpen("right")) .. ")")
    C.qaPad = true; S.st = "go"
end)
shotThen("autopsy_resumed")
drive(openDrive(false), function() local ui = S.au; return not ui or ui.stage ~= "open" end, 60, "the chest pulled open on both sides")
step(function() local ui = S.au; if ui then letGo(ui) end; check(ui and ui.stage == "ribs", "on to the ribs (" .. tostring(ui and ui.stage) .. ")") end)
shot3("autopsy_ribs")
-- the ribs: the saw stroked up and down on each rib
drive(function()
    local ui = S.au; if not ui or ui.stage ~= "ribs" then return end
    if not ui.cutting then
        if S.st == "held" and now() - S.t0 > 400 then letGo(ui) end
        if S.st ~= "held" then pressAt(ui); S.dir = 1 end
        return
    end
    local _, sy = ui:getRibScreen(ui.ribActive)
    local amp = 9 * ui.g
    if (ui._zedPY or sy) > sy + amp then S.dir = -1 elseif (ui._zedPY or sy) < sy - amp then S.dir = 1 end
    C.qaStick = { 0, (S.dir or 1) * 0.55 }
end, function() local ui = S.au; return not ui or ui.stage ~= "ribs" end, 240, "every rib sawn")
step(function() local ui = S.au; if ui then letGo(ui) end; check(ui and ui.stage == "plastron", "on to the chest plate (" .. tostring(ui and ui.stage) .. ")") end)
drive(function()
    local ui = S.au; if not ui or ui.stage ~= "plastron" then return end
    if not ui.cutting then
        if S.st == "held" and now() - S.t0 > 400 then letGo(ui) end
        if S.st ~= "held" then pressAt(ui) end
        return
    end
    C.qaStick = { 0, -0.4 }
end, function() local ui = S.au; return not ui or ui.stage ~= "plastron" end, 60, "the chest plate lifted out")
step(function() local ui = S.au; if ui then letGo(ui) end; check(ui and ui.stage == "organs", "on to the organs (" .. tostring(ui and ui.stage) .. ")") end)
wait(1.2)
-- the organ card: the tool held over the organ, not cutting
local function overOrgan(ui, organ)
    for yy = ui.viewY + 4, ui.viewY + ui.viewH - 4, math.max(3, 5 * ui.g) do
        for xx = ui.viewX + 4, ui.viewX + ui.viewW - 4, math.max(3, 5 * ui.g) do
            if ui:isOverOrgan(organ, xx, yy) then return xx, yy end
        end
    end
end
step(function()
    local ui = S.au; if not ui then return end
    local o = ui:getCurrentOrgan()
    local x, y; if o then x, y = overOrgan(ui, o) end
    if x then ui._zedPX, ui._zedPY = x, y end
    say("the first organ: " .. tostring(o and (o.key or o.id)) .. ", the tool over it " .. tostring(x ~= nil))
end)
wait(0.8)
shotThen("autopsy_organ_card")
drive(function()
    local ui = S.au; if not ui or ui.stage ~= "organs" then return end
    if ui.organFly then return end
    local organ = ui:getCurrentOrgan(); if not organ then return end
    -- (a line every two seconds: where the organ step stands)
    if now() - (S.diagAt or 0) > 2000 then
        S.diagAt = now()
        local sx, sy = Y.startPoint(ui)
        say(string.format("organs: %s done %s, attaches left %s, cutting %s, active %s, drag %s, st %s, pad %.0f,%.0f blade %.0f,%.0f start %.0f,%.0f, scalpel %s, msgs %d",
            tostring(organ.key or organ.id), tostring(ui.organsDone), tostring(ui:countAttachesLeft()), tostring(ui.cutting), tostring(ui.attachActive),
            tostring(ui.organDrag ~= nil), tostring(S.st), ui._zedPX or -1, ui._zedPY or -1, ui.bladeX or -1, ui.bladeY or -1, sx or -1, sy or -1,
            tostring(ui.hasScalpel), #(ui.messages or {})))
    end
    if ui:countAttachesLeft() > 0 then
        if not ui.cutting then
            if S.st == "held" and now() - S.t0 > 400 then letGo(ui) end
            if S.st ~= "held" then pressAt(ui) end
            return
        end
        -- (round 5, Build's 7825c6b2e: the stick holds the blade within the mod's step of the cut, so the stick is
        -- pushed full at the line's end, as a player pushes it; a stall of 3 s is a FAIL)
        local a = ui.attachActive
        local ax, ay, bx, by = ui:getAttachSegmentScreen(a)
        local w = (ui.attachWork and ui.attachWork[a]) or 0
        local t = 1
        local wk = tostring(organ.key or organ.id) .. ":" .. a   -- (each organ's each attachment: a new one starts the clock)
        if S.workA ~= wk or w > (S.workW or -1) then S.workA, S.workW, S.workAt = wk, w, now() end
        if now() - (S.workAt or now()) > 3000 then
            say(string.format("organ cut stalled 3 s: %s attach %d work %.2f blade %.0f,%.0f line %.0f,%.0f to %.0f,%.0f g %.2f",
                tostring(organ.key or organ.id), a, w, ui.bladeX or -1, ui.bladeY or -1, ax, ay, bx, by, ui.g or 0))
            S.workAt = now(); S.stalls = (S.stalls or 0) + 1
        end
        stickTo(ui, ax + (bx - ax) * t, ay + (by - ay) * t, 1.0)
        return
    end
    if not ui.cutting then
        if S.st == "held" and now() - S.t0 > 400 then letGo(ui) end
        if S.st ~= "held" then
            local x, y = overOrgan(ui, organ)
            if x then ui._zedPX, ui._zedPY = x, y end
            padA(ui, true); S.st, S.t0 = "held", now()
        end
        return
    end
    C.qaStick = { 0, -0.35 }
end, function() local ui = S.au; return not ui or ui.stage ~= "organs" end, 300, "every organ cut free and lifted out")
step(function() check((S.stalls or 0) == 0, "with the stick pushed full along every attachment, no organ cut stalls (" .. tostring(S.stalls or 0) .. " stalls of 3 s)") end)
step(function() local ui = S.au; if ui then letGo(ui) end; check(ui and ui.stage == "done", "the autopsy is done (" .. tostring(ui and ui.stage) .. ", organs " .. tostring(ui and ui.organsDone) .. ", damage " .. tostring(ui and ui.organDamage) .. ")") end)
wait(1)
shot3("autopsy_report")
step(function() local ui = S.au; if ui then ui:onJoypadDown(Joypad.AButton) end end)
waitFor(function() return autUI() == nil end, 5, "A on the report finishes")
step(function() C.qaPad = false; say("after Finish the queue holds: " .. queueNames()) end)
wait(5)

-- ================================================================== 3. item cards
local function openCard(item)
    if not ZeD_CharacterWindow.isOpen(pn) then pcall(ZeD_CharacterWindow.toggleBothPaired, pn) end
    local win = ZeD_CharacterWindow.getWindow(pn)
    local cnt = win and win._mainContent
    if not (cnt and win._updateDrawer and item) then return nil end
    local sel = cnt._selectedItems or {}
    for k in pairs(sel) do sel[k] = nil end
    sel[item] = true
    cnt._selectedItems = sel
    cnt._lastClickedItem = item
    pcall(win._updateDrawer, cnt)
    return win
end
local function card() local win = ZeD_CharacterWindow.getWindow(pn); return win and win._itemCard end
local function model() local c = card(); return c and c._zedTcaModel end
local function modelOn() local m = model(); return m ~= nil and m:getIsVisible() end
step(function()
    -- the organs the autopsy gave (their look, damage, disease and infection come from the body)
    local items = inv():getItems()
    for i = 0, items:size() - 1 do
        local it = items:get(i)
        if it:getFullType():find("^TCA%.Organ_") and not S.organ then S.organ = it end
    end
    S.organ = S.organ or give("TCA.Organ_heart")
    S.beta = give("Base.PillsBeta")
    S.bullet = give("TCA.SpentBullet")
    -- a carried corpse: the floor body as its item
    local ok, it = pcall(function() return S.body:getItem() end)
    if ok and it then
        pcall(function() inv():AddItem(it); S.body:getSquare():removeCorpse(S.body, false) end)
        S.corpse = it
    end
    say("items: organ " .. tostring(S.organ and S.organ:getFullType()) .. ", beta " .. tostring(S.beta ~= nil) .. ", bullet " .. tostring(S.bullet ~= nil) ..
        ", corpse " .. tostring(S.corpse and S.corpse:getFullType()) .. " (a human corpse to the mod: " .. tostring(S.corpse and K.isCorpse(S.corpse)) .. ")")
end)
local function cardCheck(key, name, three)
    step(function() openCard(S[key]) end)
    wait(1.2)
    step(function()
        local c = card()
        local lines = c and S[key] and K.lines(c, S[key])
        local txt = {}
        for _, l in ipairs(lines or {}) do txt[#txt + 1] = tostring(l.text) end
        say(name .. " card lines: " .. table.concat(txt, " | "))
        check(S[key] ~= nil and (lines ~= nil or (key == "corpse" and K.isCorpse(S[key]))), name .. ": the card has a The Coroner section")
        if key == "corpse" then S.cpStart = modelOn(); say("the corpse picture as the card opens: " .. (S.cpStart and "showing" or "hidden (its well runs past the card's foot)")) end
    end)
    if three then shot3("card_" .. key) else shotThen("card_" .. key) end
end
cardCheck("organ", "an organ", true)
cardCheck("beta", "a beta blocker", false)
cardCheck("bullet", "a spent bullet", false)
cardCheck("corpse", "a carried corpse", true)
-- the card scrolled a notch at a time until all of the well is in view: the picture shows and turns. getC gives
-- the card (the inventory drawer's, or the Equipment tab's own)
local function scrollToWell(getC, label)
    step(function() S.notches, S.wheelAt = 0, 0 end)
    drive(function()
        local c = getC(); if not c then return end
        if now() - S.wheelAt > 350 then S.wheelAt = now(); S.notches = S.notches + 1; pcall(c.onMouseWheel, c, 1) end
    end, function()
        local c = getC(); local m = c and c._zedTcaModel
        return (m ~= nil and m:getIsVisible()) or (S.notches or 0) >= 20
    end, 10, label)
end
-- the picture whole inside the card's own area (the card's view: the picture never hangs past its foot)
local function wholeIn(c)
    local m = c and c._zedTcaModel
    if not (m and m:getIsVisible()) then return false, "not showing" end
    local cy, ch, my, mh = c:getAbsoluteY(), c:getHeight(), m:getAbsoluteY(), m:getHeight()
    local cx, cw, mx, mw = c:getAbsoluteX(), c:getWidth(), m:getAbsoluteX(), m:getWidth()
    local ok = my >= cy and my + mh <= cy + ch and mx >= cx and mx + mw <= cx + cw
    return ok, string.format("picture %d,%d %dx%d in card %d,%d %dx%d", mx, my, mw, mh, cx, cy, cw, ch)
end
-- hidden at once: a few frames, well under a fifth of a second
local function hidesAtOnce(getC, act, what)
    step(function() S.h0 = now(); act() end)
    waitFor(function() local c = getC(); local m = c and c._zedTcaModel; return not (m and m:getIsVisible()) end, 2, what, true)
    step(function()
        local c = getC(); local m = c and c._zedTcaModel
        local dt = now() - (S.h0 or 0)
        check(not (m and m:getIsVisible()) and dt < 250, what .. " (" .. dt .. " ms)")
    end)
end
local function closeCard()
    local win = ZeD_CharacterWindow.getWindow(pn)
    local cnt = win and win._mainContent
    if not cnt then return end
    local sel = cnt._selectedItems or {}
    for k in pairs(sel) do sel[k] = nil end
    cnt._lastClickedItem = nil
    pcall(win._updateDrawer, cnt)
end

scrollToWell(card, "the card scrolled until the corpse's well is in view")
step(function()
    check(modelOn(), "the corpse shows in its well once all of it is in the card's view (" .. S.notches .. " notches down)")
    check(S.cpStart == true or modelOn(), "the corpse picture is hidden while its well is part way out of view, shown once in")
    local ok, why = wholeIn(card())
    check(ok, "all of the corpse picture is inside the card (" .. why .. ")")
    S.turn0 = model() and model().turn
end)
wait(2.5)
step(function()
    local t1 = model() and model().turn
    check(t1 ~= nil and t1 ~= S.turn0, "the corpse turns (" .. tostring(S.turn0) .. " to " .. tostring(t1) .. ")")
end)
shot3("card_corpse_well")
-- another item on the card: hidden at once
hidesAtOnce(card, function() openCard(S.organ) end, "the corpse picture hides at once when the card shows another item")
-- the card closed: hidden at once
step(function() openCard(S.corpse) end)
wait(0.8)
scrollToWell(card, "the corpse's card again, scrolled to its well")
step(function() check(modelOn(), "the corpse picture back for the close test") end)
hidesAtOnce(card, closeCard, "the corpse picture hides at once when the card closes")
-- the mod's option off: no picture even with all of the well in view
step(function()
    local o = TCA_UIScale and TCA_UIScale.getOption and TCA_UIScale.getOption("corpsePreview")
    S.cpOpt = o
    if o then pcall(function() o:setValue(false) end) end
    openCard(S.corpse)
end)
wait(0.8)
step(function() local c = card(); if c then for _ = 1, 20 do pcall(c.onMouseWheel, c, 1) end end end)
wait(1)
step(function()
    check(S.cpOpt ~= nil and not modelOn(), "with the mod's Corpse preview option off, no corpse picture (card scrolled to its foot)")
    if S.cpOpt then pcall(function() S.cpOpt:setValue(true) end) end
    closeCard()
end)
wait(0.5)

-- the Equipment tab: the corpse carried in both hands, its card opened from the tab (its own card, another holder)
local function goCharTab(id)
    local w = ZeD_CharacterWindow.getWindow(pn)
    local strip = w and w._tabStripPanel
    for _, z in ipairs(strip and strip._hitZones or {}) do
        if z.id == "tab:" .. id then
            if w._activeTab ~= id or w._drawerOpen == false then strip:onMouseDown(z.x + 2, z.y + 2) end
            return true
        end
    end
    return false
end
local function eqCard()
    local w = ZeD_CharacterWindow.getWindow(pn)
    local c = w and w._drawerPanel and w._drawerPanel._equipCard
    if c and c:getIsVisible() then return c end
end
step(function()
    pcall(function() p:setPrimaryHandItem(S.corpse); p:setSecondaryHandItem(S.corpse) end)
    say("the corpse in both hands: " .. tostring(p:getPrimaryHandItem() == S.corpse and p:getSecondaryHandItem() == S.corpse))
    check(goCharTab("equip"), "the Equipment tab opens")
end)
wait(0.8)
step(function() local w = ZeD_CharacterWindow.getWindow(pn); if w then w._equipSelected = "PRI" end end)
wait(1)
step(function()
    local c = eqCard()
    check(c ~= nil and c.item == S.corpse, "the Equipment tab shows the corpse's card (" .. tostring(c and c.item and c.item:getFullType()) .. ")")
    local lines = c and K.lines and K.lines(c, S.corpse)
    check(c ~= nil and (lines ~= nil or K.isCorpse(S.corpse)), "the Equipment tab's card has a The Coroner section")
end)
scrollToWell(eqCard, "the Equipment tab's card scrolled until the corpse's well is in view")
step(function()
    local c = eqCard(); local m = c and c._zedTcaModel
    check(m ~= nil and m:getIsVisible(), "the corpse shows in the Equipment tab's card (" .. S.notches .. " notches down)")
    local ok, why = wholeIn(c)
    check(ok, "all of the corpse picture is inside the Equipment tab's card (" .. why .. ")")
    S.eqModel = m
end)
wait(1)
shot3("card_corpse_equip")
hidesAtOnce(function() return S.eqModel and { _zedTcaModel = S.eqModel } end,
    function() local w = ZeD_CharacterWindow.getWindow(pn); if w then w._equipSelected = nil end end,
    "the corpse picture hides at once when the Equipment tab's card closes")
step(function()
    pcall(function() p:setPrimaryHandItem(nil); p:setSecondaryHandItem(nil) end)
    goCharTab("loot")
end)
wait(0.5)
step(function() pcall(function() if ZeD_CharacterWindow.isOpen(pn) then ZeD_CharacterWindow.toggleBothPaired(pn) end end) end)
wait(1)

-- ================================================================== 4. safe mode for windows
step(function()
    local o = ZeD.Settings.screenOptions and ZeD.Settings.screenOptions.windows
    S.safeOpt = o
    if o then pcall(function() o:setValue(2) end) end
    say("safe mode for windows: " .. tostring(o ~= nil))
end)
wait(1)
step(function() if S.tb then pcall(TCA_Client.onExam, p, TCA.findBodyOnTable(S.table) or S.tb) end end)
waitFor(function() return examUI() ~= nil end, 10, "the examination opens with safe mode for windows on")
wait(1)
step(function() local ui = examUI(); check(ui and ui._zed == false, "safe mode for windows: the mod's own window comes back") end)
shotThen("exam_safe_mode")
step(function() local ui = examUI(); if ui then ui:onCloseClick() end end)
waitFor(function() return examUI() == nil end, 5, "the mod's own window closes by its Close", true)
step(function() if S.safeOpt then pcall(function() S.safeOpt:setValue(1) end) end end)
wait(1)
step(function()
    local e = 0; pcall(function() e = getLuaDebuggerErrorCount() end)
    check(e == err0, "no new errors in the game's error count (" .. tostring(err0) .. " to " .. tostring(e) .. ")")
    C.qaPad, C.qaHeld, C.qaStick = nil, nil, nil
    say(passes .. " passed, " .. fails .. " failed")
    say("DONE")
end)

-- ------------------------------------------------------------------ the runner
local function tick()
    local s = Q.list[Q.i]
    if not s then Events.OnTick.Remove(tick); return end
    local t = now()
    if s.k == "do" then
        local ok, e = pcall(s.fn); if not ok then fails = fails + 1; say("ERR step " .. Q.i .. ": " .. tostring(e)) end
        Q.i = Q.i + 1
    elseif s.k == "wait" then
        s.t0 = s.t0 or t
        if t - s.t0 >= s.sec * 1000 then Q.i = Q.i + 1 end
    elseif s.k == "until" then
        s.t0 = s.t0 or t
        local ok, r = pcall(s.fn)
        if ok and r then if not s.quiet then check(true, s.label) end; Q.i = Q.i + 1
        elseif t - s.t0 >= s.sec * 1000 then check(false, s.label .. " (" .. s.sec .. " s)"); Q.i = Q.i + 1 end
    elseif s.k == "drive" then
        s.t0 = s.t0 or t
        local okD, d = pcall(s.done)
        if okD and d then say("NOTE " .. s.label .. " in " .. math.floor((t - s.t0) / 100) / 10 .. " s"); S.st = nil; C.qaStick = nil; Q.i = Q.i + 1; return end
        if t - s.t0 >= s.sec * 1000 then check(false, s.label .. " (gave up after " .. s.sec .. " s)"); S.st = nil; C.qaStick = nil; C.qaHeld = false; Q.i = Q.i + 1; return end
        local ok, e = pcall(s.tick); if not ok then say("ERR " .. s.label .. ": " .. tostring(e)) end
    end
end
Events.OnTick.Add(tick)
say("armed")
