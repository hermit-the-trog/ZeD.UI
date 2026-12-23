-- ZeDUI/tools/qa/lifestyle_popups.lua  (Dec 3 2026, QA; tag lsp): IN GAME, with ZeD and Lifestyle: Hobbies, ONLY ON
-- THE THROWAWAY SAVE Saves/Sandbox/ZeD-Shots-LsZed (lifestyle_side_run.ps1 -Popups makes and deletes it).
-- Build b2175d21d, punch 284 piece 2 (Hermit, Dec 3: "Pop-ups and messages being caught"): while ZeD setup's
-- Messages catch is on, the mod's three pop-ups (its note LSNote, its warning LSWarn, its ambition note LSAmbtNote)
-- come as ZeD's notices: a balloon out of the belt's Messages note and a line in Messages under the mod's name.
--   1. a note (as a level-up's): no LSNote, a balloon in the mod's words, a line kept
--   2. a tutorial with ? and X, queued behind it: it comes a game minute after the first is done; More Info... adds
--      the tutorial to the line and the button goes; Don't show this again takes the buttons and the tutorial never
--      comes back (LSNoteExclude.ini; the QA name is taken out of the file again at the end)
--   3. the same kind twice: one line, the newest words
--   4. an ambition unlocked, then completed: no LSAmbtNote, "<ambition>: Ambition Unlocked/Completed"
--   5. a warning: no LSWarn, "<title>: <text>"
--   6. catch off, then the mod let pop up: the mod's own note comes back (both put back)
--   7. no new errors in Messages
-- Pictures lspz_NN_<what>.png in Zomboid/Screenshots. grep "ZEDQA lsp".
local TAG = "lsp"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("lspz_%02d_%s", S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
-- a step runs after n frames; returning "wait" runs it again next frame
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local p = getPlayer()
local pn = p and p:getPlayerNum() or 0
local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
local function now() return getTimestampMs() end

local L = ZeD and ZeD.ModSupport and ZeD.ModSupport.Lifestyle
local M = ZeD and ZeD.Messages
local W = ZeD and ZeD.MessagesWindow
local PERM = "ZeDQA_noteAmbt"     -- the tutorial's X name (not the mod's own noteAmbt: the player's file keeps that)
local AMBT = "LSBladeMaster"

local function uiOfType(names)
    local out = {}
    pcall(function()
        local ui = UIManager.getUI()
        for i = 0, ui:size() - 1 do
            local t = ui:get(i):getTable()
            if t and t.Type and names[t.Type] then out[#out + 1] = t end
        end
    end)
    return out
end
local function onScreen(t)
    local ok, d = false, "?"
    pcall(function()
        local x, y, w, h = t:getAbsoluteX(), t:getAbsoluteY(), t:getWidth(), t:getHeight()
        d = string.format("%s %d,%d %dx%d visible %s", tostring(t.Type), x, y, w, h, tostring(t:isVisible()))
        ok = t:isVisible() and x >= 0 and y >= 0 and x + w <= sw and y + h <= sh and w > 0 and h > 0
    end)
    return ok, d
end
local function closeAll(names)
    for _, t in ipairs(uiOfType(names)) do
        pcall(function() if t.close then t:close() end end)
        pcall(function() t:setVisible(false); t:removeFromUIManager() end)
    end
end
local POPS = { LSNote = true, LSWarn = true, LSAmbtNote = true }
local function popsShowing()
    local out = {}
    for _, t in ipairs(uiOfType(POPS)) do
        local v = false
        pcall(function() v = t:isVisible() end)
        if v then out[#out + 1] = t.Type end
    end
    return out
end

-- the mod's lines in Messages, newest first
local function lines()
    local out = {}
    local s = M and M.sources and L and M.sources[L.modName()]
    for _, it in ipairs(s and s.items or {}) do if it.k == "notice" then out[#out + 1] = it end end
    return out
end
local function lineWith(words)
    for _, it in ipairs(lines()) do
        if tostring(it.text or ""):find(words, 1, true) then return it end
    end
    return nil
end
local function lineKey(key)
    local n, it1 = 0, nil
    for _, it in ipairs(lines()) do if it.key == key then n = n + 1; it1 = it1 or it end end
    return n, it1
end
-- the balloon for the mod with these words
local function balloon(words)
    for _, t in ipairs(M and M.toasts or {}) do
        if L and t.source == L.modName() and tostring(t.text or ""):find(words, 1, true) then return t end
    end
    return nil
end
local function anchorText()
    local ax, ay, tail = nil, nil, nil
    pcall(function() ax, ay, tail = W.noticeAnchor(pn) end)
    return tail == true, string.format("balloon from %s,%s, tail %s", tostring(ax), tostring(ay), tostring(tail))
end
local function errCounts()
    local E = ZeD and ZeD.ErrorBox
    local out = {}
    pcall(function() out = E.errorsBySource() end)
    return out
end
-- (read and written through the mod's own LS_FileMng: from 42.23 on each mod's files are in a folder of its own, and
-- a call made here goes to ZeD's, where this file is not; the check said "file false" for that alone. Dec 22 2026)
local function exclFileHas(name)
    local has = false
    pcall(function()
        local r = LS_FileMng and LS_FileMng.readOrCreate("LSNoteExclude.ini", true) or getFileReader("LSNoteExclude.ini", true)
        if not r then return end
        local l = r:readLine()
        while l do
            if l == name .. "=TRUE" then has = true end
            l = r:readLine()
        end
        r:close()
    end)
    return has
end
-- the note as the mod makes it (LSUtil.doNote: text, queue type, picture, seconds, X's name, ?'s text, noSpam)
local function note(text, kind, secs, perm, help)
    pcall(function() LSUtil.doNote(p, { text, kind, nil, secs or 4, perm, help, false }) end)
end
local function standIn(owner) return owner and L and L.isStand and L.isStand(owner.NotePanel) end
local function msgWin() local w = nil; pcall(function() w = W.get(pn) end); return w end
local function cardBtn(it, label)
    local win = msgWin()
    if not win then return nil end
    for _, b in ipairs(win:cardButtons()) do
        if b.card and b.card.it == it and b.act and b.act.label == label then return b end
    end
    return nil
end
local function btnsOn(it)
    local win, out = msgWin(), {}
    for _, b in ipairs(win and win:cardButtons() or {}) do
        if b.card and b.card.it == it then out[#out + 1] = tostring(b.label) end
    end
    return out
end

local INFO, XOUT = getText("Tooltip_Note_Info"), getText("Tooltip_Note_ClosePerm")
local W1 = "QA: Music went up a level, as the mod's level-up note says."
local W2 = getText("IGUI_T_Ambt_Note")
local HELP = " <LINE><H1> " .. getText("IGUI_T_Ambt_Title") .. " <LINE> <TEXT> " .. getText("IGUI_T_Ambt_Body")
local W3 = "QA: Music went up again, the same kind of note."

-- 0. the save, the mod, ZeD's catch on
step(30, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    S.ok = (w == "ZeD-Shots-LsZed") and L ~= nil and M ~= nil and W ~= nil
    check(S.ok, "the game is the throwaway copy with ZeD and the mod", tostring(w) .. ", ZeD's Lifestyle support " .. tostring(L ~= nil))
    check(LSNoteMng ~= nil and LSUtil ~= nil and LSAmbtMng ~= nil and LSWarn ~= nil, "Lifestyle: Hobbies is loaded")
    if not S.ok then return end
    pcall(function() p:setGodMod(true) end)
    pcall(function() p:setZombiesDontAttack(true) end)
    if getGameSpeed() <= 0 then pcall(setGameSpeed, 1) end
    pcall(function() if ZeD_CharacterWindow.isOpen() then ZeD_CharacterWindow.toggleBothPaired(pn) end end)
    closeAll(POPS)
    LSNoteMng.queue = {}
    LSNoteMng.NotePanel = nil
    LSAmbtMng.NotePanel = nil
    LSNoteMng[PERM] = nil
    pcall(function() M.clear(L.modName()) end)
    S.catchWas = ZeD.Settings.messagesCatchOption:getValue()
    S.popWas = M.popupsFor(L.modName())
    ZeD.Settings.messagesCatchOption:setValue(2)
    if S.popWas then M.setPopups(L.modName(), false) end
    S.err0 = errCounts()
    say("0. Messages catch was " .. tostring(S.catchWas) .. ", the mod let pop up " .. tostring(S.popWas) .. "; the mod's name " .. tostring(L.modName()))
    check(L.catching(), "0. with the catch on ZeD takes the mod's pop-ups", "L.catching() " .. tostring(L.catching()))
end)

-- 1. a note, and two more behind it in the mod's queue (a tutorial with ? and X, the same kind as the first again)
step(10, function()
    if not S.ok then return end
    note(W1, "ZeDQA_lvl", 4)
    S.t1 = now()
    note(W2, "tutorialAmbt", 4, PERM, HELP)
    note(W3, "ZeDQA_lvl", 4)
    say("1. three notes made; the mod's queue holds " .. tostring(#LSNoteMng.queue))
end)
step(20, function()
    if not S.ok then return end
    local shown = popsShowing()
    check(#shown == 0, "1. the mod's own note does not show", #shown == 0 and "none" or table.concat(shown, ", "))
    check(standIn(LSNoteMng), "1. ZeD's stand-in keeps the mod's place in its queue", tostring(LSNoteMng.NotePanel and LSNoteMng.NotePanel.kind))
    local it = lineWith(W1)
    check(it ~= nil, "1. a line is kept in Messages under the mod's name, in its words", it and tostring(it.text) or (#lines() .. " lines"))
    local b = balloon(W1)
    check(b ~= nil, "1. a balloon comes with the mod's words", b and (tostring(b.source) .. ": " .. tostring(b.text)) or "none")
    local tail, d = anchorText()
    check(tail, "1. the balloon comes out of the belt's Messages note", d)
    check(#lines() == 1, "1. one note at a time: the two behind it wait", #lines() .. " lines, the queue " .. #LSNoteMng.queue)
    shot("note_balloon")
end)

-- 2 and 3. the queue moves at the mod's pace: the tutorial, then the same kind again
step(1, function()
    if not S.ok then return end
    if not S.t2 and lineWith(W2) then S.t2 = now() end
    if not S.t3 and lineWith(W3) then S.t3 = now() end
    if not (S.t2 and S.t3) and now() - S.t1 < 60000 then return "wait" end
    check(S.t2 ~= nil, "2. the tutorial comes next", S.t2 and string.format("%.1f s after the first", (S.t2 - S.t1) / 1000) or "not in 60 s")
    check(S.t2 ~= nil and S.t2 - S.t1 >= 4000, "2. not before the first note's time is up (4 s)", S.t2 and string.format("%.1f s", (S.t2 - S.t1) / 1000) or "-")
    check(S.t3 ~= nil and S.t2 ~= nil and S.t3 > S.t2, "3. the same kind again comes after it", S.t3 and string.format("%.1f s after the first", (S.t3 - S.t1) / 1000) or "not in 60 s")
    local n, it = lineKey("ls note ZeDQA_lvl")
    check(n == 1 and it ~= nil and tostring(it.text):find(W3, 1, true) ~= nil, "3. the same kind twice makes one line, with the newest words", n .. " lines of the kind: " .. tostring(it and it.text))
    check(#lines() == 2, "3. two lines in all", #lines() .. " lines")
    check(#popsShowing() == 0, "2. none of the mod's own pop-ups shows", table.concat(popsShowing(), ", "))
end)

-- 2. Messages open on the mod's lines: the tutorial's More Info... and Don't show this again
step(5, function() if S.ok then pcall(function() W.open(pn, L.modName()) end) end end)
step(30, function()
    if not S.ok then return end
    local win = msgWin()
    check(win ~= nil and win:isVisible(), "2. Messages opens on the mod's lines", win and "open" or "not open")
    local it = lineWith(W2)
    S.tut = it
    local bs = it and btnsOn(it) or {}
    check(cardBtn(it, INFO) ~= nil and cardBtn(it, XOUT) ~= nil, "2. the tutorial's line has More Info... and Don't show this again", table.concat(bs, ", "))
    shot("messages_lines")
    local b = cardBtn(it, INFO)
    if b then win:pressCard(b) end
end)
step(20, function()
    if not (S.ok and S.tut) then return end
    local it = S.tut
    check(it.helpOpen == true and tostring(it.text):find(getText("IGUI_T_Ambt_Body"), 1, true) ~= nil, "2. More Info... adds the tutorial to the line", "helpOpen " .. tostring(it.helpOpen) .. ", " .. #tostring(it.text) .. " characters")
    check(not it.done and cardBtn(it, INFO) == nil and cardBtn(it, XOUT) ~= nil, "2. the line stays open and its More Info... goes", table.concat(btnsOn(it), ", "))
    shot("messages_more_info")
    local b = cardBtn(it, XOUT)
    if b then msgWin():pressCard(b) end
end)
step(20, function()
    if not (S.ok and S.tut) then return end
    local it = S.tut
    check(it.done == true and #btnsOn(it) == 0, "2. Don't show this again answers the line and its buttons go", "done " .. tostring(it.done) .. ", buttons " .. table.concat(btnsOn(it), ", "))
    check(LSNoteMng[PERM] == true and exclFileHas(PERM), "2. the mod sets it aside for good (LSNoteExclude.ini)", "LSNoteMng " .. tostring(LSNoteMng[PERM]) .. ", file " .. tostring(exclFileHas(PERM)))
    shot("messages_dont_show")
    S.nBefore = #lines()
    note(W2 .. " (QA: again)", "tutorialAmbt2", 4, PERM, HELP)
    S.qBefore = #LSNoteMng.queue
end)
step(120, function()
    if not S.ok then return end
    check(lineWith("(QA: again)") == nil and #lines() == S.nBefore, "2. the tutorial set aside does not come back", #lines() .. " lines, the queue " .. #LSNoteMng.queue)
    pcall(function() msgWin():close() end)
end)

-- 4. an ambition unlocked, then completed
step(10, function()
    if not S.ok then return end
    LSAmbtMng.NotePanel = nil
    S.aName = getText("IGUI_LSAmbitions_" .. AMBT)
    S.aWhat = getText("IGUI_LSAmbitions_Text_Ambition") .. " " .. getText("IGUI_LSAmbitions_Text_Unlocked")
    local ok, err = pcall(function() LSAmbtMng.doUnlock(p, { name = AMBT, texture = AMBT }) end)
    if not ok then say("ERR doUnlock: " .. tostring(err)) end
end)
step(20, function()
    if not S.ok then return end
    local shown = popsShowing()
    check(#shown == 0, "4. the mod's own ambition note does not show", #shown == 0 and "none" or table.concat(shown, ", "))
    local want = S.aName .. ": " .. S.aWhat
    local b = balloon(want)
    check(b ~= nil, "4. a balloon: <ambition>: Ambition Unlocked", b and tostring(b.text) or ("wanted " .. want))
    check(lineWith(S.aName) ~= nil, "4. a line in Messages for it", tostring(lineWith(S.aName) and lineWith(S.aName).text))
    shot("ambition_unlocked")
end)
step(30, function()
    if not S.ok then return end
    S.cWhat = getText("IGUI_LSAmbitions_Text_Ambition") .. " " .. getText("IGUI_LSAmbitions_Text_Completed")
    local ok, err = pcall(function() LSAmbtMng.doComplete(p, { name = AMBT, texture = AMBT }) end)
    if not ok then say("ERR doComplete: " .. tostring(err)) end
end)
step(20, function()
    if not S.ok then return end
    check(#popsShowing() == 0, "4. completed: the mod's own note does not show", table.concat(popsShowing(), ", "))
    local b = balloon(S.aName .. ": " .. S.cWhat)
    check(b ~= nil, "4. a balloon: <ambition>: Ambition Completed", b and tostring(b.text) or "none")
    check(lineWith(S.cWhat) ~= nil, "4. a line in Messages for it", tostring(#lines()) .. " lines")
end)

-- 5. a warning (as the workbench's)
step(10, function()
    if not S.ok then return end
    local ok, err = pcall(function()
        local w = LSWarn:new(p, 400, 200, "QA warning", "The gadget failed, as the workbench says.", nil)
        w:initialise()
        w:addToUIManager()
    end)
    if not ok then say("ERR LSWarn: " .. tostring(err)) end
end)
step(20, function()
    if not S.ok then return end
    check(#popsShowing() == 0, "5. the mod's own warning does not show", table.concat(popsShowing(), ", "))
    local b = balloon("QA warning: The gadget failed")
    check(b ~= nil, "5. a balloon: <title>: <text>", b and tostring(b.text) or "none")
    check(lineWith("The gadget failed") ~= nil, "5. a line in Messages for it", tostring(#lines()) .. " lines")
    shot("warning_balloon")
end)

-- 5b. (Build a0cc5f690, the director's call) a line carries the note's picture at the words' left, about 40 px, its
-- shape kept, the words wrapped beside it: a real level-up (the mod's own Music 3 note, its icon) and the ambition's
-- picture; the warning line has none
step(1, function()
    if not S.ok then return end
    if standIn(LSNoteMng) and LSNoteMng.NotePanel.untilMs and now() < LSNoteMng.NotePanel.untilMs + 500 then return "wait" end
    S.mus = getText("IGUI_perks_Music")
    local ok, err = pcall(function() ls_PerkUpdate.onLvlUp_General(p, 3, "Music") end)
    if not ok then say("ERR the mod's level-up note: " .. tostring(err)) end
    S.t5b = now()
end)
step(1, function()
    if not S.ok then return end
    local it = lineWith(S.mus .. ":")
    if not it and now() - S.t5b < 30000 then return "wait" end
    S.lvl = it
    local function pic(x)
        if not (x and x.pic) then return "none" end
        local d = "?"
        pcall(function() d = string.format("%s %dx%d", tostring(x.pic:getName()), x.pic:getWidth(), x.pic:getHeight()) end)
        return d
    end
    check(it ~= nil and it.pic ~= nil, "5b. the mod's level-up line has the skill's icon", it and pic(it) or "no level-up line in 30 s")
    S.amb = lineWith(S.aName)
    check(S.amb ~= nil and S.amb.pic ~= nil, "5b. the ambition's line has its picture", pic(S.amb))
    S.warn = lineWith("The gadget failed")
    check(S.warn ~= nil and S.warn.pic == nil, "5b. the warning's line has no picture", pic(S.warn))
    pcall(function() W.open(pn, L.modName()) end)
end)
step(30, function()
    if not S.ok then return end
    local win = msgWin()
    local g = win and win._g
    local px = ZeD.T.px
    local P, PAD = px(40), px(10)
    local function cardOf(it)
        for _, c in ipairs(g and g.cards or {}) do if c.it == it then return c end end
        return nil
    end
    for _, x in ipairs({ { S.lvl, "the level-up" }, { S.amb, "the ambition" } }) do
        local c = x[1] and cardOf(x[1])
        if not c then
            check(false, "5b. " .. x[2] .. "'s line is drawn in Messages", "no card")
        else
            local widest, room = 0, c.w - PAD - P - PAD - PAD
            for _, l in ipairs(c.lines or {}) do
                pcall(function() widest = math.max(widest, ZeD.TM:MeasureStringX(l.font, l.text)) end)
            end
            check(widest <= room + 1, "5b. " .. x[2] .. "'s words wrap beside the picture", string.format("widest line %d, room %d (card %d, picture %d)", widest, room, c.w, P))
            check(c.h >= P, "5b. " .. x[2] .. "'s card is tall enough for the picture", string.format("card %dx%d, picture %d", c.w, c.h, P))
        end
    end
    shot("messages_pictures")
    pcall(function() win:close() end)
end)

-- 5c. (Build 9ee1cbcd7) a moodle notice with Messages open: Messages goes on top as it opens, so the moodle note
-- layer lifts itself back over it (every half second at most) and the balloon shows whole; it takes no pointer, so
-- Messages still takes clicks. Zen falls, then rises, with ZeD setup's moodle notices on (put back after).
local function uiIndex(el)
    local i = -1
    pcall(function() i = UIManager.getUI():indexOf(el.javaObject) end)
    return i
end
step(5, function()
    if not S.ok then return end
    pcall(function() W.open(pn, L.modName()) end)
    pcall(function() local o = ZeD.Settings.moodleNoticesOption; S.mnWas = o:getValue(); o:setValue(2) end)
    pcall(function() LSMoodleManager.setValue("Zen", 0.0) end)
end)
step(40, function()
    if not S.ok then return end
    pcall(function() LSMoodleManager.setValue("Zen", 0.55) end)
    S.t5c = now()
end)
step(1, function()
    if not S.ok then return end
    local ML = nil
    pcall(function() ML = ZeD.Moodles.getLayer(pn) end)
    local showing = false
    pcall(function() for _, k in ipairs(ML._notices or {}) do if k == "LS:Zen" or (type(k) == "table" and k.key == "LS:Zen") then showing = true end end end)
    if not showing and now() - S.t5c < 5000 then return "wait" end
    if now() - S.t5c < 1200 then return "wait" end   -- (the layer lifts itself at most every half second)
    local win, note = msgWin(), ML and ML._note
    local wi, ni = win and uiIndex(win) or -1, note and uiIndex(note) or -1
    check(showing, "5c. Zen rising shows its moodle notice with Messages open", showing and "LS:Zen in the notices" or "no notice in 5 s")
    check(win ~= nil and win:isVisible() and ni > wi, "5c. the moodle note layer draws over the open Messages window", string.format("note layer at %d, Messages at %d in the game's list", ni, wi))
    local passes = false
    pcall(function() passes = note:onMouseDown(1, 1) == false end)
    check(passes, "5c. the note layer takes no clicks, so Messages keeps them", "onMouseDown gives " .. tostring(not passes and "true or nothing" or "false"))
    shot("moodle_balloon_over_messages")
end)
step(5, function()
    pcall(function() msgWin():close() end)
    pcall(function() ZeD.Settings.moodleNoticesOption:setValue(S.mnWas or 1) end)
end)

-- 6. catch off: the mod's own note comes back
step(1, function()
    if not S.ok then return end
    if standIn(LSNoteMng) and LSNoteMng.NotePanel.untilMs and now() < LSNoteMng.NotePanel.untilMs + 500 then return "wait" end
    ZeD.Settings.messagesCatchOption:setValue(1)
    check(not L.catching(), "6. with the catch off ZeD lets the mod's pop-ups be", "L.catching() " .. tostring(L.catching()))
    S.n6 = #lines()
    note("QA: the catch is off, the mod's own note.", "ZeDQA_off", 6)
end)
step(45, function()
    if not S.ok then return end
    local w = uiOfType({ LSNote = true })[1]
    local ok, d = false, "not shown"
    if w then ok, d = onScreen(w) end
    check(ok, "6. catch off: the mod's own note shows", d)
    check(#lines() == S.n6, "6. catch off: no line is kept", #lines() .. " lines")
    shot("catch_off_mod_note")
end)
step(5, function()
    closeAll({ LSNote = true })
    if LSNoteMng then LSNoteMng.NotePanel = nil; LSNoteMng.queue = {} end
    if not S.ok then return end
    ZeD.Settings.messagesCatchOption:setValue(2)
    M.setPopups(L.modName(), true)
    check(not L.catching(), "6. the mod let pop up: ZeD lets its pop-ups be", "L.catching() " .. tostring(L.catching()))
    S.n6 = #lines()
    note("QA: the mod is let pop up, its own note.", "ZeDQA_pop", 6)
end)
step(45, function()
    if not S.ok then return end
    local w = uiOfType({ LSNote = true })[1]
    local ok, d = false, "not shown"
    if w then ok, d = onScreen(w) end
    check(ok, "6. let pop up: the mod's own note shows", d)
    check(#lines() == S.n6, "6. let pop up: no line is kept", #lines() .. " lines")
    say("6. safe mode: not tried here (it needs the game started in safe mode)")
end)

-- 7. no new errors; everything put back
step(5, function()
    closeAll({ LSNote = true })
    if LSNoteMng then LSNoteMng.NotePanel = nil; LSNoteMng.queue = {} end
    if not S.ok then return end
    local e1, grew = errCounts(), {}
    for k, v in pairs(e1) do
        if v > ((S.err0 or {})[k] or 0) then grew[#grew + 1] = k .. " +" .. (v - ((S.err0 or {})[k] or 0)) end
    end
    check(#grew == 0, "7. no new errors in Messages' error list", #grew == 0 and "none" or table.concat(grew, ", "))
    -- put back: the catch, the mod's pop-up choice, the QA name out of the mod's exclusions file
    pcall(function() ZeD.Settings.messagesCatchOption:setValue(S.catchWas or 1) end)
    pcall(function() M.setPopups(L.modName(), S.popWas == true) end)
    pcall(function()
        local keep = LSNoteMng.getExclusions(PERM)
        if keep then
            local w = LS_FileMng and LS_FileMng.write("LSNoteExclude.ini", false) or getFileWriter("LSNoteExclude.ini", true, false)
            for _, l in ipairs(keep) do w:write(l .. "\n") end
            w:close()
        end
        LSNoteMng[PERM] = nil
    end)
    say("7. put back: catch " .. tostring(ZeD.Settings.messagesCatchOption:getValue()) .. ", let pop up " .. tostring(M.popupsFor(L.modName())) .. ", QA name in the file " .. tostring(exclFileHas(PERM)))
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
        local ok, r = pcall(st.fn)
        if not ok then check(false, "step " .. S.i .. " ran without an error", r) end
        if ok and r == "wait" then return end
        frames = 0
        S.i = S.i + 1
    end
end
Events.OnRenderTick.Add(tick)
