-- ZeDUI/tools/qa/ig_328.lua  (Dec 22 2026, QA; tag g328): IN GAME, single player. Punch 328 pressed through with the game's own
-- text boxes: the admin's Edit item card (a click in a field, Save, Cancel, Escape), the quick note under a notebook and
-- the log box with a notebook picked, each with more typed while the character writes. Puts back what it gave.
local tag = "g328"
local function say(s) print("ZEDQA " .. tag .. " " .. tostring(s)) end
local passes, fails = 0, 0
local function check(ok, what, d) if ok then passes = passes + 1 else fails = fails + 1 end; say((ok and "PASS " or "FAIL ") .. what .. (d ~= nil and (" | " .. tostring(d)) or "")) end
local function errs() local n = 0; pcall(function() n = getLuaDebuggerErrorCount() end); return n end
local e0, shotN = errs(), 0
local function shot(n) shotN = shotN + 1; getCore():TakeFullScreenshot("zqa_g328_" .. shotN .. "_" .. n) end
local p = getPlayer()
local inv = p:getInventory()
local X = {}
local JT, JR = ZeD.JournalTab, ZeD.JournalReaders
local function win() return ZeD_CharacterWindow.getWindow(0) end
local function card() for c in pairs(ZeD.FormCard.up) do if not c._done then return c end end end
local function hit(c, id) for _, h in ipairs(c._hits or {}) do if (h.row and h.row.id == id) or (h.btn and h.btn.id == id) then return h end end end
local function down(id) local c = X.card; local h = hit(c, id); if not h then error("nothing to press for " .. tostring(id)) end; X.at = { h.x + h.w / 2, h.y + h.h / 2 }; c:onMouseDown(X.at[1], X.at[2]) end
local function up() X.card:onMouseUp(X.at[1], X.at[2]) end
local function nameRow(c) for _, r in ipairs(c._rows or {}) do if r.k == "field" and not r.numbers then return r end end end
local function busy() return ISTimedActionQueue.getTimedActionQueue(p).queue[1] ~= nil end
local steps = {}
local function st(n, f, cond) steps[#steps + 1] = { n, f, cond } end
-- the card
st(30, function()
    X.item = inv:AddItem("Base.Hammer"); X.name0 = X.item:getName()
    check(ZeD.MpLeftovers.openItemEditor(p, X.item) == true, "the Edit item card opens")
end)
st(40, function() X.card = card(); X.row = nameRow(X.card); say("fields " .. #X.card._rows .. ", hits " .. #X.card._hits); down(X.row.id) end)
st(8, up)
st(8, function() local e = X.card:field(X.row); check(e:isFocused(), "a click in the name's field starts typing there"); e:setText("QA hammer"); shot("card") end)
st(20, function() down("save") end)
st(8, up)
st(10, function() check(X.card._done == true and X.item:getName() == "QA hammer", "a click on Save saves and closes", X.item:getName()) end)
st(20, function() ZeD.MpLeftovers.openItemEditor(p, X.item) end)
st(30, function() X.card = card(); X.row = nameRow(X.card); X.card:field(X.row):setText("not this"); down("cancel") end)
st(8, up)
st(10, function() check(X.card._done == true and X.item:getName() == "QA hammer", "a click on Cancel closes, nothing saved", X.item:getName()) end)
st(20, function() ZeD.MpLeftovers.openItemEditor(p, X.item) end)
st(30, function() X.card = card(); down("save") end)
st(8, function() X.card:onMouseUp(X.at[1], X.card:getHeight() - 2 - X.card:getHeight() / 2) end)
st(10, function() check(not X.card._done, "pressed on Save, let go elsewhere: nothing"); triggerEvent("OnKeyPressed", Keyboard.KEY_ESCAPE) end)
st(20, function()
    local ms = MainScreen.instance
    check(X.card._done == true and not (ms and ms:isVisible()), "Escape closes the card, no pause menu", tostring(X.card._done) .. " " .. tostring(ms and ms:isVisible()))
    if ms and ms:isVisible() then ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end
    inv:Remove(X.item)
end)
-- the quick note
st(20, function()
    X.hour = getGameTime():getTimeOfDay(); getGameTime():setTimeOfDay(12)
    X.pen, X.nb = inv:AddItem("Base.Pencil"), inv:AddItem("Base.Notebook")
    ZeD_CharacterWindow.openTab(0, "journal")
end)
st(60, function() say("tab " .. tostring(win()._activeTab)); JT.setPage(win(), 2) end)
st(60, function()
    local w = win(); local e = w._jrNote
    check(e ~= nil and e:isVisible(), "the quick note is up"); e:setText("Meet at the river"); JR.writeNote(w)
    check(busy(), "it is being written")
end)
st(25, function() win()._jrNote:setText("Meet at the river and bring rope"); shot("note_writing") end)
st(20, function()
    check(X.nb:seePage(1) == "Meet at the river", "the line is on the page", X.nb:seePage(1))
    check(win()._jrNote:getText() == "and bring rope", "what was typed meanwhile stays", win()._jrNote:getText()); shot("note_after")
end, function() return not busy() end)
st(20, function() JR.writeNote(win()) end)
st(20, function() check(X.nb:seePage(1) == "Meet at the river\nand bring rope" and win()._jrNote:getText() == "", "written too, the box is clear", tostring(X.nb:seePage(1)):gsub("\n", " / ")) end, function() return not busy() end)
-- the log box, into the notebook
st(20, function() JT.setPage(win(), 1) end)
st(60, function()
    local w = win(); local z
    for _, q in ipairs(w._jrZones or {}) do if q.id == "into" then z = q end end
    check(z ~= nil, "Into is there"); if z then z.fn() end
end)
st(20, function() local w = win(); w._journalInput:setText("Two cans left"); check(JT.save(w, w._journalInput:getText()) == true and busy(), "Save writes into the notebook") end)
st(25, function() win()._journalInput:setText("Two cans left Water is low") end)
st(20, function()
    check(win()._journalInput:getText() == "Water is low", "the log box keeps what was typed meanwhile", win()._journalInput:getText())
    check(tostring(X.nb:seePage(1)):find("Two cans left", 1, true) ~= nil or tostring(X.nb:seePage(2)):find("Two cans left", 1, true) ~= nil, "the line is in the notebook"); shot("log_after")
end, function() return not busy() end)
st(20, function() local w = win(); w._journalInput:setText("Two cans left"); JT.save(w, "Two cans left") end)
st(25, function() ISTimedActionQueue.clear(p) end)
st(30, function() check(win()._journalInput:getText() == "Two cans left", "stopped half way: the words stay in the box", win()._journalInput:getText()); win()._journalInput:setText("") end)
st(20, function()
    inv:Remove(X.pen); inv:Remove(X.nb); getGameTime():setTimeOfDay(X.hour)
    if ZeD_CharacterWindow.isOpen(0) then ZeD_CharacterWindow.toggleBothPaired(0) end
    say("errors new: " .. (errs() - e0) .. "; end: " .. passes .. " pass, " .. fails .. " fail")
end)
local i, n, on = 1, 0, nil
on = function()
    n = n + 1
    local s = steps[i]
    if not s then Events.OnPostUIDraw.Remove(on); say("DONE"); return end
    if n < s[1] or (s[3] and n < 1500 and not s[3]()) then return end
    n, i = 0, i + 1
    local ok, err = pcall(s[2])
    if not ok then fails = fails + 1; say("ERR step " .. (i - 1) .. ": " .. tostring(err)) end
end
pcall(function() if isGamePaused() then UIManager.getSpeedControls():SetCurrentGameSpeed(1) end end)
Events.OnPostUIDraw.Add(on)
