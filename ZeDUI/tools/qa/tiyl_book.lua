-- ZeDUI/tools/qa/tiyl_book.lua  (Dec 1 2026, QA; tag tiylb): IN GAME WITH ZeD, This Is Your Life's Survivor Journal as
-- ZeD's book (Build 769438b2c, TIYL_Journal.lua and TIYL_JournalBook.lua) and its voice lines and action labels
-- (59b4a58a6, TIYL_Voice.lua). ONLY ON THE THROWAWAY SAVE Saves/Sandbox/ZeD-Shots-TiylZed (the character dies at the end
-- for the preserved journal). Checks:
--   the K key (the game's own OnKeyPressed with the mod's binding) opens ZeD's book, not the mod's window; the game
--   pauses; Life with the 3D figure inside its frame; the four tabs; Milestones' cards; Health, a body part picked;
--   Diary: New, a title and words typed into ZeD's boxes, Save (the entry is in the mod's own data); Delete asks first;
--   the entry shows in the mod's own window in safe mode (safe mode closes the book and gives back the mod's window);
--   Escape closes the book with no pause menu; the pad: RB / LB the tabs, Y Life, B closes;
--   the place is a town's name or coordinates, never a zone's id; a year under 1000 reads from 1993;
--   a voice line goes into ZeD's speech bubble; the design brief's action is named in ZeD's bar;
--   after the death, the preserved journal's Read opens the book read only.
-- Pictures tiylb_NN_<what>.png (the size in the name). grep "ZEDQA tiylb".
local TAG = "tiylb"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0, given = {} }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local SZ = (getCore():getScreenWidth() >= 3000) and "4k" or "deck"
local function shot(what)
    S.n = S.n + 1
    local name = string.format("tiylb_%s_%02d_%s", SZ, S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local p = getPlayer()
local J = ZeD and ZeD.TIYLJournal
local function book() return J and J.books and J.books[0] end
local function bookUp() local b = book(); return b ~= nil and b:isReallyVisible() end
local function modWindowUp()
    local up = false
    pcall(function()
        local list = UIManager.getUI()
        for i = 0, list:size() - 1 do
            local t = list:get(i):getTable()
            if t and t.Type == "TIYLSurvivorJournal" and list:get(i):isVisible() then up = true end
        end
    end)
    return up
end
local function entries() local e = nil; pcall(function() e = p:getModData().TIYL.journal.entries end); return e or {} end
local function safeSet(v) local o = ZeD.Settings and ZeD.Settings.safeModeOption; pcall(function() o:setValue(v) end); pcall(function() ZeD.Safe.reread() end) end

step(30, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    S.ok = (w == "ZeD-Shots-TiylZed")
    check(S.ok, "the game is the throwaway copy with the mod and ZeD", tostring(w))
    check(J ~= nil and J.openBook ~= nil, "ZeD's journal book is loaded (ZeD.TIYLJournal)")
    SandboxVars.ThisIsYourLife = SandboxVars.ThisIsYourLife or {}
    for _, k in ipairs({ "EnableOriginTraits", "EnableSurvivorJournal", "EnableThisIsYourVoice", "EnableMilestonePopups",
                         "EnableCustomProfession", "EnableCustomAppearance" }) do SandboxVars.ThisIsYourLife[k] = true end
    pcall(function() S.safeWas = ZeD.Settings.safeModeOption:getValue() end)
    S.n0 = #entries()
end)
-- the K key
step(10, function()
    if not S.ok then return end
    local key = getCore():getKey("Open Survivor Journal")
    say("the journal key " .. tostring(key) .. " (" .. tostring(Keyboard.getKeyName and Keyboard.getKeyName(key)) .. ")")
    local msg = nil; pcall(function() msg = UIManager.isShowPausedMessage() end)
    say("before the book: speed " .. tostring(getGameSpeed()) .. ", paused " .. tostring(isGamePaused()) .. ", showPausedMessage " .. tostring(msg))
    pcall(function() triggerEvent("OnKeyPressed", key) end)
end)
step(60, function()
    check(bookUp(), "K opens ZeD's journal book")
    check(not modWindowUp(), "and not the mod's own window")
    local paused = false
    pcall(function() paused = isGamePaused() or getGameSpeed() == 0 end)
    check(paused, "the game pauses while the book is open", "speed " .. tostring(getGameSpeed()))
    local msg = nil; pcall(function() msg = UIManager.isShowPausedMessage() end)
    check(msg == false, "the game's Game Paused box is switched off while the book is open", "showPausedMessage " .. tostring(msg))
    local b = book()
    check(b and b.page == 1, "it opens on Life", tostring(b and b.page))
end)
step(30, function()
    local b = book()
    if not b then return end
    local m, r = b.figure, b._figRect
    local inside = false
    pcall(function() inside = m:getIsVisible() and m:getX() >= r.x - 1 and m:getY() >= r.y - 1 and m:getX() + m:getWidth() <= r.x + r.w + 1 and m:getY() + m:getHeight() <= r.y + r.h + 1 end)
    check(inside, "Life: the 3D figure sits inside its frame", r and string.format("frame %d,%d %dx%d", r.x, r.y, r.w, r.h) or "no frame")
    local life = nil
    pcall(function() life = J.lifeOf(p) end)
    local place = life and life.record and life.record[#life.record] and life.record[#life.record][2]
    check(place ~= nil and not J.looksLikeId(tostring(place)), "Life: the place is a name or coordinates, not a zone's id", tostring(place))
    -- (the row with a date, by its value: the labels are translated, so "Record began" is not always English)
    local began = nil; for _, r in ipairs((life and life.rows) or {}) do if not began and tostring(r[2]):find("%d+, %d%d%d%d") then began = r[2] end end
    say("record began: " .. tostring(began))
    check(began ~= nil and tostring(began):find("1993", 1, true) ~= nil, "Life: the year reads 1993 (a save's small year counts from 1993)", tostring(began))
    shot("life")
end)
for pg = 2, 4 do
    step(10, function() local b = book(); if b then b:setPage(pg) end end)
    step(40, function()
        local b = book()
        check(b and b.page == pg, "tab " .. pg .. " opens", tostring(b and b.page))
        if pg == 3 and b then
            local r = b._partRects and b._partRects[1]
            if r then b.part = r.part end
        end
        shot(({ "", "milestones", "health", "diary" })[pg])
    end)
    if pg == 3 then
        step(30, function()
            local b = book()
            check(b and b.part ~= nil, "Health: a body part picked shows its injuries", tostring(b and b.part))
            shot("health_part")
        end)
    end
end
-- Diary: New, typed, Save
step(10, function()
    local b = book()
    if not b then return end
    b:press("new")
end)
step(20, function()
    local b = book()
    if not b then return end
    pcall(function() b.titleBox:setText("QA entry") end)
    pcall(function() b.bodyBox:setText("Written by the QA check: a line typed into ZeD's box.") end)
    shot("diary_typed")
    b:press("save")
end)
step(30, function()
    local e = entries()
    local found = false
    for _, x in pairs(e) do if tostring(x.title or ""):find("QA entry", 1, true) then found = true end end
    check(#e == (S.n0 or 0) + 1 and found, "Save keeps the entry in the mod's own data", (S.n0 or 0) .. " -> " .. #e)
    shot("diary_saved")
end)
-- the entry in the mod's own window, in safe mode
step(10, function()
    safeSet(2)
end)
step(40, function()
    check(not bookUp(), "safe mode closes ZeD's book")
    local ok = pcall(function()
        local j = TIYL.SurvivorJournal:new(0)
        j:initialise(); j:addToUIManager(); j:setVisible(true); j:bringToTop()
        TIYL.SurvivorJournal.instance = j
        S.modJ = j
    end)
    check(ok and S.modJ ~= nil and S.modJ:isVisible() and not bookUp(), "in safe mode the mod's own window opens (not ZeD's book)")
end)
step(20, function() if S.modJ then pcall(function() S.modJ:switchPage(4) end) end end)
step(90, function()
    local listed = false
    pcall(function()
        for _, e in ipairs(S.modJ.diaryEntries or entries()) do if tostring(e.title or ""):find("QA entry", 1, true) then listed = true end end
    end)
    check(listed, "the mod's own Diary has the entry written in ZeD's book")
    shot("safe_mode_mod_diary")
    pcall(function() S.modJ:setVisible(false); S.modJ:removeFromUIManager() end)
    TIYL.SurvivorJournal.instance = nil
    safeSet(S.safeWas or 1)
end)
-- Delete asks first
step(40, function()
    J.openBook(0)
end)
step(30, function()
    local b = book()
    if not b then return end
    b:setPage(4)
end)
step(20, function()
    local b = book()
    if not b then return end
    -- the saved entry picked
    pcall(function() b:diaryDo("select", 1) end)
    b:press("ask")
end)
step(30, function()
    local b = book()
    check(b and b._askDelete == true, "Delete asks first")
    check(#entries() == (S.n0 or 0) + 1, "asking removes nothing yet")
    shot("diary_delete_ask")
    if b then b:press("delete") end
end)
step(30, function()
    check(#entries() == (S.n0 or 0), "yes deletes the entry", #entries() .. " left")
end)
-- Escape closes, no pause menu
step(10, function()
    local b = book()
    if b then b:onKeyPress(Keyboard.KEY_ESCAPE) end
end)
step(40, function()
    local pause = false
    pcall(function() pause = MainScreen.instance and MainScreen.instance:isVisible() end)
    check(not bookUp() and not pause, "Escape closes the book with no pause menu", "book " .. tostring(bookUp()) .. ", pause " .. tostring(pause))
    J.openBook(0)
end)
-- the pad
step(30, function()
    local b = book()
    if not b then return end
    local seq = {}
    b:onJoypadDown(Joypad.RBumper, {}); seq[#seq + 1] = b.page
    b:onJoypadDown(Joypad.RBumper, {}); seq[#seq + 1] = b.page
    b:onJoypadDown(Joypad.LBumper, {}); seq[#seq + 1] = b.page
    b:onJoypadDown(Joypad.YButton, {}); seq[#seq + 1] = b.page
    check(seq[1] == 2 and seq[2] == 3 and seq[3] == 2 and seq[4] == 1, "pad: RB, RB, LB walk the tabs and Y goes to Life", table.concat(seq, " > "))
    b:onJoypadDown(Joypad.BButton, {})
end)
step(30, function() check(not bookUp(), "pad: B closes the book") end)
-- voice and the design brief's label
step(10, function()
    local ok = pcall(function() TIYV.Engine.react("very_hungry", p) end)
    say("voice reacted: " .. tostring(ok))
end)
step(40, function() shot("voice_bubble") end)
step(10, function()
    for _, t in ipairs({ "Base.Notebook", "Base.Pen", "Base.ElectronicsScrap", "Base.ElectronicsScrap" }) do
        pcall(function() local it = p:getInventory():AddItem(t); S.given[#S.given + 1] = it end)
    end
    local ok, a, b = pcall(function() return TIYL.DesignBrief.begin(p) end)
    say("design brief: " .. tostring(a) .. " " .. tostring(b))
end)
step(60, function()
    local lab = nil
    pcall(function()
        local q = ISTimedActionQueue.getTimedActionQueue(p)
        local act = q and q.queue and q.queue[1]
        lab = act and ZeD.ActionBar and ZeD.ActionBar.label and ZeD.ActionBar.label(act)
        if not lab and act then lab = act.Type end
    end)
    say("the action's label: " .. tostring(lab))
    shot("design_brief_label")
    pcall(function() ISTimedActionQueue.clear(p) end)
    for _, it in ipairs(S.given) do pcall(function() p:getInventory():Remove(it) end) end
end)
-- for Build: the Survival Guide's book from the same running game, to compare the Game Paused box
step(10, function()
    pcall(function() ZeD.GuideBook.open(0) end)
end)
step(60, function()
    local msg = nil; pcall(function() msg = UIManager.isShowPausedMessage() end)
    say("the guide open: speed " .. tostring(getGameSpeed()) .. ", showPausedMessage " .. tostring(msg))
    shot("guide_compare")
    pcall(function() ZeD.GuideBook.close(0) end)
end)
step(30, function()
    local msg = nil; pcall(function() msg = UIManager.isShowPausedMessage() end)
    say("the guide closed: speed " .. tostring(getGameSpeed()) .. ", showPausedMessage " .. tostring(msg))
    -- for Build: the game's own GLOBAL setShowPausedMessage (JoyPadSetup.lua:310), with the book open
    pcall(function() J.openBook(0) end)
end)
step(30, function()
    local ok = pcall(function() setShowPausedMessage(false) end)
    say("the global setShowPausedMessage(false) called: " .. tostring(ok))
end)
step(30, function()
    shot("paused_box_global_probe")
    pcall(function() J.closeBook(0) end)
    pcall(function() setShowPausedMessage(true) end)
end)
-- the death, then the preserved journal read only (the living journal item is the one the death fills: kept first)
step(20, function()
    if not S.ok then return end
    pcall(function()
        local items = p:getInventory():getItems()
        for i = 0, items:size() - 1 do
            local it = items:get(i)
            local ft = it:getFullType()
            if ft:find("ThisIsYourLife.", 1, true) == 1 and ft:find("Journal", 1, true) then S.jItem = it end
        end
    end)
    say("the journal item: " .. tostring(S.jItem and S.jItem:getFullType()))
    pcall(function() p:setGodMod(false) end)
    pcall(function() p:setHealth(0) end)
    pcall(function() p:getBodyDamage():setOverallBodyHealth(0) end)
    pcall(function() p:Kill(nil) end)
    say("the character dies (throwaway save)")
end)
step(240, function()
    local arch = nil
    pcall(function() arch = S.jItem and S.jItem:getModData().TIYLArchive end)
    check(arch ~= nil, "the death preserved the journal (its item carries the archive)")
    S.arch = arch
    if arch then
        pcall(function()
            local j = TIYL.SurvivorJournal:new(0, arch)
            j:initialise(); j:addToUIManager(); j:setVisible(true); j:bringToTop()
        end)
    end
end)
step(60, function()
    local b = book()
    check(bookUp() and b and b.archive ~= nil, "the preserved journal's Read opens ZeD's book on that life")
    shot("archive_life")
    if b then b:setPage(4) end
end)
step(40, function()
    local b = book()
    local boxes = false
    pcall(function() boxes = (b.titleBox and b.titleBox:isReallyVisible()) or (b.bodyBox and b.bodyBox:isReallyVisible()) end)
    local before = #((S.arch and S.arch.entries) or {})
    pcall(function() b:press("new") end)
    local after = #((S.arch and S.arch.entries) or {})
    pcall(function() boxes = boxes or (b.titleBox and b.titleBox:isReallyVisible()) or (b.bodyBox and b.bodyBox:isReallyVisible()) end)
    check(not boxes and after == before, "the preserved Diary is read only (no text boxes, New adds nothing)", "boxes " .. tostring(boxes) .. ", entries " .. before .. " -> " .. after)
    shot("archive_diary")
    pcall(function() J.closeBook(0) end)
end)

local frames, fin = 0, 0
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnRenderTick.Remove(tick); say("DONE") end
        return
    end
    local st = S.steps[S.i]
    if not st then
        say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
        say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
        fin = 1
        return
    end
    frames = frames + 1
    if frames >= st.n then
        frames = 0
        S.i = S.i + 1
        local ok, err = pcall(st.fn)
        if not ok then check(false, "step " .. (S.i - 1) .. " ran without an error", err) end
    end
end
Events.OnRenderTick.Add(tick)
