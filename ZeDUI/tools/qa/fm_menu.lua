-- ZeDUI/tools/qa/fm_menu.lua  (Dec 22 2026, QA; tag fm_menu): MAIN MENU ONLY. The hunt's fixes of the lots menu1 and
-- menu2, pressed in the running game at the main menu, both lines (1.2 and stable). No character, no kit (rt_kit.lua):
-- it goes by OnFETick with a check() of its own, once and unattended, with Steam or without.
-- PRESSED, in this order: Load game (Return under the question, the footer, a name asked again, the mods of a save, a
-- delete while the list is read), Join (what each frame costs, the game's list, a second server on one address, the
-- D-pad on the public list), In Memoriam, the desk notes and Documents, Sandbox (Find, a new preset's name), Options (a
-- mod key thrown away, Find, a held arrow, the button map), the Desktop window, the keyboard map, the description
-- editor, the Lua console's scratchpad, the game's file list, Back in traits and spawn, the server settings.
-- Found by the read of the fixes, mended since (what 1.1.8 still has is in ZeDUI/qa/CHECK_release_1_1_8_20261222.md): menu1-1, menu1-3, menu1-4,
-- menu2-1, menu2-2, menu2-5, menu2-6, menu2-9.
-- NO SAVE CAN GO: the game's own Yes and the global delete are held by a stand-in that only writes down which save it was
-- asked for. Notes, reports and console files are kept in memory. The game's list of public servers is not asked for.
-- PUTS BACK: every stand-in, its own saved servers and server settings files (all named QAfm...), the one key it sets on
-- the keyboard map (the game's key file line for line), the console's lists, the controller flag, the main view. The
-- game's own Host screen writes Lua/host.ini again as the server settings open, with what it read from it.
-- ONE PICTURE: zqa_fm_menu_1_desktop_window (the Desktop window while it scrolls, for menu2-6).
local tag = "fm_menu"
local function say(s) print("ZEDQA " .. tag .. " " .. tostring(s)) end
local MM = ZeD and ZeD.MainMenu
local S = { passes = 0, fails = 0, steps = {}, stands = {}, files = {}, ok = true, part = "start", at = 1, n = 0 }
local H = {}

-- THE RUNNER ----------------------------------------------------------------------------------------
local function errs() local n = 0; pcall(function() n = getLuaDebuggerErrorCount() end); return n end
local function check(ok, what, d)
    if ok then S.passes = S.passes + 1 else S.fails = S.fails + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. (d ~= nil and (" | " .. tostring(d)) or ""))
    return ok and true or false
end
local function note(s) say("NOTE " .. s) end
-- a set-up: silent when it is there; when it is not, a failing line, and the rest of its part is passed over
local function need(ok, what, d)
    if ok then return true end
    check(false, what, d)
    S.ok = false
    return false
end
-- a stand-in: v at t[k] until putBack, which goes newest first (to: only down to that many)
local function stand(t, k, v) S.stands[#S.stands + 1] = { t, k, rawget(t, k) }; t[k] = v end
local function putBack(to)
    for i = #S.stands, (to or 0) + 1, -1 do
        local s = S.stands[i]
        S.stands[i] = nil
        s[1][s[2]] = s[3]
    end
    -- the notes and the reports were read from memory: the player's own are read again
    if S.fake and not to then
        S.fake = nil
        ZeD.InMemoriam.reset()
        ZeD.DeskNotes.reset()
        ZeD.DeskNotes.seq = ZeD.DeskNotes.seq + 1
    end
end
-- fn after so many frames (and as many times 16 ms); waitFor: once cond holds, or at the limit (fn gets which); always:
-- also when the part's set-up failed
local function step(ticks, fn, always) S.steps[#S.steps + 1] = { ticks = ticks, fn = fn, always = always } end
local function waitFor(ticks, limit, cond, fn, always)
    S.steps[#S.steps + 1] = { ticks = ticks, limit = limit, cond = cond, fn = fn, always = always }
end
-- a view put up past any window's question about unsaved work
function H.view(v) MM.leaveRun(function() MM.showView(v) end) end
-- each part starts from the bare desktop with nothing stood in
local function part(name, fn)
    step(2, function()
        putBack()
        S.ok, S.part = not S.dead, name
        if S.dead then return end
        MM.forceGamepad = false
        MM.ctx.open = nil
        H.view("desktop")
    end, true)
    fn()
end

-- PRESSES --------------------------------------------------------------------------------------------
local function ms() return MainScreen.instance end
local function key(k) ms():onKeyRelease(k) end
local function pad(b) ms():onJoypadDown(b, nil) end
local function specOf(w, id) for _, s in ipairs(w._specs or {}) do if s.id == id then return s end end return nil end
local function hitOf(w, id) for _, h in ipairs(w._hits or {}) do if h.id == id then return h end end return nil end
local function press(w, id)
    local s = specOf(w, id)
    if s and s.fn and not s.disabled then s.fn(); return true end
    return false
end
-- calls of t[k], and frames a window drew, counted until putBack
local function counted(t, k)
    local c, f = { n = 0 }, t[k]
    stand(t, k, function(...) c.n = c.n + 1; return f(...) end)
    return c
end
local function draws(w)
    local c, f = { n = 0 }, w.prerender
    stand(w, "prerender", function(self) c.n = c.n + 1; return f(self) end)
    return c
end
-- files kept in memory, for the desk notes and In Memoriam (S.blind: another program holds them all)
function H.files(files)
    local f = {}
    f.reader = function(name)
        local text = files[name]
        if S.blind or text == nil then return nil end
        local at = 1
        return {
            readLine = function()
                if at > #text then return nil end
                local e = string.find(text, "\n", at, true) or (#text + 1)
                local l = string.sub(text, at, e - 1)
                at = e + 1
                return l
            end,
            close = function() end,
        }
    end
    f.writer = function(name)
        local got = {}
        return { write = function(_, s) got[#got + 1] = tostring(s) end, close = function() files[name] = table.concat(got) end }
    end
    f.there = function(name) return files[name] ~= nil end
    return f
end

-- 1. LOAD GAME -----------------------------------------------------------------------------------------
-- The two ways a save can go, the game's own Yes and the global delete, are held for this whole part. They are kept apart
-- from the other stand-ins: an error puts those back at once, and these only when no delete can still be on its way.
function H.holdDelete()
    if S.hardYes then return end
    S.hardDel, S.hardYes = deleteSave, LoadGameScreen.onDeleteModalClick
    deleteSave = function(k) S.gone = tostring(k) end
    LoadGameScreen.onDeleteModalClick = function(l)
        local it = l.listbox.items[l.listbox.selected]
        S.gone = it and tostring(it.text) or "no row"
    end
end
function H.deleteBack()
    if not S.hardYes then return end
    deleteSave, LoadGameScreen.onDeleteModalClick = S.hardDel, S.hardYes
    S.hardDel, S.hardYes = nil, nil
end

local function loadPart()
    local w
    step(2, function()
        w = MM.root.loadWin
        local g = ms().loadScreen
        if not need(w and g and g.listbox and ZeD.SaveAccess and LoadGameScreen and LoadGameScreen.onDeleteModalClick,
            "c34-S1 set-up: the Load game window and the game's list") then return end
        H.holdDelete()
        H.view("load")
    end)
    waitFor(60, 1200, function() return MM.view == "load" and w.saves and #w.saves > 1 and w:selected() ~= nil end, function(ok)
        need(ok, "c34-S1 set-up: Load game lists two saves or more", tostring(w.saves and #w.saves) .. " saves, view " .. tostring(MM.view))
    end)

    -- before: Return said yes to "delete this save?" while the hand was on Cancel
    step(10, function()
        S.asked = 0
        stand(ZeD.SaveAccess, "delete", function() S.asked = S.asked + 1 end)
        key(Keyboard.KEY_DELETE)
    end)
    step(10, function()
        if need(w.confirm == "delete", "c34-S1 set-up: Delete asks about the picked save", w.confirm) then key(Keyboard.KEY_RETURN) end
    end)
    step(10, function()
        check(S.asked == 0 and w.confirm == "delete", "c34-S1 Load game: Return under the question deletes nothing, and the question stays",
            S.asked .. " saves asked away, question " .. tostring(w.confirm))
        if w.confirm then key(Keyboard.KEY_ESCAPE) end
        MM.forceGamepad = true
    end)

    -- open: A is Cancel here (the hand is on it), and the footer names it Delete
    step(10, function() pad(Joypad.XButton) end)
    step(10, function()
        if need(w.confirm == "delete" and w.focusId == "confirm:no", "menu1-4 set-up: X asks, the hand on Cancel",
            tostring(w.confirm) .. ", " .. tostring(w.focusId)) then
            local p = w:getFooterPrompts()
            local l = p and p[1] and tostring(p[1].label) or "none"
            check(l ~= "none" and l ~= ZeD.btnCase(getText("UI_btn_delete")), "menu1-4 the footer under the question does not say A deletes while A cancels", "A: " .. l)
            pad(Joypad.BButton)
        end
    end)
    step(10, function() MM.forceGamepad = false; putBack() end)

    -- before: the answer about a name was kept from one Rename to the next, so a name free again was still refused
    local function typeTaken()
        w:moreItems()[1].fn()
        if need(w.confirm == "rename", "c34-B4 set-up: Rename opens its field", w.confirm) then w.renameEntry:setText("QAfmtaken") end
    end
    step(5, function()
        S.looks, S.taken = 0, true
        stand(ZeD.Compat, "saveFolderExists", function() S.looks = S.looks + 1; return S.taken end)
        typeTaken()
    end)
    step(10, function()
        local b = specOf(w, "confirm:yes")
        if need(S.looks > 0 and b and b.disabled, "c34-B4 set-up: a taken name is refused", S.looks .. " looks") then
            S.looks1 = S.looks
            key(Keyboard.KEY_ESCAPE)
        end
    end)
    step(10, function()
        S.taken = false
        if need(not w.confirm, "c34-B4 set-up: Escape closes Rename", w.confirm) then typeTaken() end
    end)
    step(10, function()
        local b = specOf(w, "confirm:yes")
        check(S.looks > S.looks1 and b ~= nil and not b.disabled, "c34-B4 a save's name is looked up again at the next Rename",
            (S.looks - S.looks1) .. " new looks, Rename " .. ((b and not b.disabled) and "ready" or "gray"))
        if w.confirm then key(Keyboard.KEY_ESCAPE) end
        putBack()
    end)

    -- before: each frame asked the game about every mod of the picked save (at least one look-up a frame)
    step(10, function()
        local best, n = nil, nil
        for _, r in ipairs(w.view or {}) do
            local sv = r.save
            local list = sv and sv.activeMods and sv.activeMods:getMods()
            local k = list and list:size() or 0
            if k > 0 and (not n or k < n) then best, n = sv, k end
        end
        S.modN = n
        if best then w._lastClick = nil; w:clickSave(best) else note("c34-S4 passed over: no save here holds a mod") end
    end)
    step(30, function()
        if S.modN then S.c, S.d = counted(_G, "getModInfoByID"), draws(w) end
    end)
    step(60, function()
        if S.modN then
            check(S.d.n > 10 and S.c.n * 4 < S.d.n, "c34-S4 the picked save's mods are not looked up on every frame",
                S.c.n .. " look-ups for " .. S.modN .. " mods in " .. S.d.n .. " frames")
        end
        putBack()
    end)

    -- before: a read of the list still on its way put the game's list on its first row, and that save was deleted
    step(5, function()
        local items = ms().loadScreen.listbox.items
        local it = items[3] or items[2]
        S.want = it and tostring(it.text)
        S.gone = nil
        H.view("desktop")
        H.view("load")                      -- (asks the game to read its list again; the answer comes a moment later)
        local sv = nil
        for _, x in ipairs(w.saves) do if tostring(x.key) == S.want then sv = x end end
        if not need(sv and S.hardYes, "c38-S4 set-up: a save that is not the first one", S.want) then return end
        w._lastClick = nil
        w:clickSave(sv)
        w:askDelete()
        S.pendingDel = true
        w:delete()
    end)
    waitFor(10, 1200, function() return S.gone ~= nil end, function(ok)
        S.pendingDel = not ok
        check(ok and S.gone == S.want, "c38-S4 c34-S8 Delete pressed while the list is read takes the save that was asked about",
            "asked about " .. tostring(S.want) .. ", the game was told " .. tostring(S.gone))
    end)
    step(120, function()
        if S.pendingDel then check(false, "c38-S4 the delete never reached the game: the stand-in stays up for this session")
        else H.deleteBack() end
        MM.forceGamepad = false
        putBack()
    end, true)
end

-- 2. JOIN ----------------------------------------------------------------------------------------------
-- the script's own saved servers, taken away again (the closing steps ask too)
function H.dropServers()
    local m = ms() and ms().multiplayer
    if not (m and m.created and m.accountList) then return 0 end
    local n = 0
    for _, it in ipairs(m.accountList.items) do
        local d = it.item
        if d and d.type == "server" and d.server and string.sub(tostring(d.server:getName()), 1, 4) == "QAfm" then
            deleteServerToAccountList(d.server)
            n = n + 1
        end
    end
    if n > 0 then m:refreshList() end
    return n
end

local function joinPart()
    local w, m
    step(2, function()
        w, m = MM.root.joinWin, ms().multiplayer
        if not need(w and m and m.created and m.accountList and m.internetList, "c31-B1 set-up: the Join window and the game's lists") then return end
        S.rec, S.clear, S.joined = {}, false, true
        stand(m, "requestServerList", function() end)
        stand(m, "onSelectInternetServer", function(_, sv)
            S.rec[#S.rec + 1] = sv
            if S.clear then sv:setMods(""); sv:setDescription("") end      -- (what the game does with Steam on, before it asks)
        end)
        H.view("join")
    end)
    step(90, function()
        if not need(MM.view == "join" and w.page == "list", "c31-B1 set-up: Join shows its list", tostring(MM.view) .. ", " .. tostring(w.page)) then return end
        H.dropServers()
        w:setTab("saved")
        S.mark = #S.stands
        S.c1, S.c2, S.c3 = counted(_G, "getServerList"), counted(m, "updatePublicServers"), counted(m, "updatePingSort")
        S.d = draws(w)
    end)
    step(60, function()
        local n = S.d.n
        -- before: the title and the footer each read the saved servers from the game's database, two reads a frame
        check(n > 10 and S.c1.n * 4 < n, "c31-S1 Join does not read the saved servers on every frame", S.c1.n .. " reads in " .. n .. " frames")
        -- before: neither ran under ZeD (0 of 0), so a list came in only at the next Refresh and pings never sorted it
        check(n > 10 and S.c2.n * 2 > n and S.c3.n * 2 > n, "c31-B1 the game's public list is kept while Join shows",
            "new servers " .. S.c2.n .. ", ping order " .. S.c3.n .. " in " .. n .. " frames")
        putBack(S.mark)
    end)

    -- before: of two saved servers on one address the first was picked after the second was saved
    local function addServer(name)
        step(10, function()
            local h = hitOf(w, "join:new")
            if h and h.fn then h.fn() else w:openServerForm(nil) end
        end)
        step(20, function()
            if not need(w.page == "server", "c31-B7 set-up: the form of a new server", w.page) then return end
            w.fName:setText(name)
            w.fAddr:setText("127.0.0.1")
            w.fPort:setText("16271")
            w.fSrvPwd:setText("")
        end)
        step(20, function() need(press(w, "save"), "c31-B7 set-up: Save in the form of " .. name) end)
    end
    addServer("QAfm one")
    addServer("QAfm two")
    step(20, function()
        local r = nil
        for _, x in ipairs(w:savedRows()) do if x.key == w.sel then r = x end end
        local name = r and r.server and tostring(r.server:getName()) or "none"
        check(name == "QAfm two", "c31-B7 a second server saved on one address is the picked one", "picked " .. name)
        H.dropServers()
    end)

    -- the public list, filled with three servers that are not there (the game's own upkeep would empty it again)
    local function fill(a, b, c)
        m.internetList:clear()
        for _, i in ipairs({ a, b, c }) do m.internetList:addItem("QAfm public " .. i, S.sv[i]) end
    end
    step(10, function()
        stand(m, "updatePublicServers", function() end)
        stand(m, "updateListSort", function() end)
        stand(m, "updatePingSort", function() end)
        S.sv = {}
        for i = 1, 3 do
            local sv = Server.new()
            sv:setName("QAfm public " .. i)
            sv:setIp("127.0.0." .. (i + 1))
            sv:setPort(16270)
            sv:setMods("QAfmModA;QAfmModB")
            sv:setDescription("QAfm words " .. i)
            S.sv[i] = sv
        end
        fill(1, 2, 3)
        MM.forceGamepad = true
        pad(Joypad.RBumper)
    end)
    step(15, function()
        if not need(w.tab == "public" and w._rows and #w._rows == 3, "c31-B5 set-up: three servers on the public list",
            tostring(w.tab) .. ", " .. tostring(w._rows and #w._rows) .. " rows") then return end
        S.rec, S.clear = {}, true
        w.sel, w.focusId = w._rows[1].key, "row:1"
    end)
    step(5, function() ms():onJoypadDirDown(nil) end)
    step(10, function()
        S.clear = false
        local two = S.sv[2]
        -- before: only a click asked for a server's description, mods and last wipe, the D-pad never
        check(#S.rec == 1 and S.rec[1] == two, "c31-B5 the D-pad on a public server asks for its details", #S.rec .. " asked, focus " .. tostring(w.focusId))
        -- open: the game blanks both before it asks, and a server passed before it answers stays blank
        if #S.rec > 0 then
            check(tostring(two:getMods()) ~= "" and tostring(two:getDescription()) ~= "", "menu1-1 a server the hand passes keeps its mods and description",
                "mods '" .. tostring(two:getMods()) .. "', words '" .. tostring(two:getDescription()) .. "'")
        else note("menu1-1 passed over: no details were asked for") end
        if need(w.focusId == "row:2", "c31-B1 set-up: the hand on the second server", w.focusId) then fill(2, 3, 1) end
    end)
    step(10, function()
        -- before: the hand stayed on its place while the list was sorted again, so A joined the server that had moved there
        local sp = specOf(w, w.focusId)
        local on = sp and sp.rowRef and sp.rowRef.server
        check(on ~= nil and on == S.sv[2], "c31-B1 the hand stays with its server when the list is sorted again",
            "focus " .. tostring(w.focusId) .. ", " .. (on and tostring(on:getName()) or "none"))
        pad(Joypad.LBumper)
    end)
    step(10, function()
        MM.forceGamepad = false
        if S.joined then
            S.joined = nil
            H.dropServers()
            if S.sv then m.internetList:clear() end
            w:setTab("saved")
        end
        putBack()
        if S.sv then S.sv, m.listChanged = nil, true end      -- (the game fills its own list again)
    end, true)
end

-- 3. IN MEMORIAM (its file kept in memory) --------------------------------------------------------------
local function memoriamPart()
    local w, IM
    step(2, function()
        w, IM = MM.root.memoriamWin, ZeD.InMemoriam
        if not need(w and IM and IM.io and IM.encode and MM.openMemoriam, "c34-S1 set-up: In Memoriam") then return end
        local t = { IM.HEADER }
        for i = 1, 3 do t[#t + 1] = IM.encode({ id = "qafm" .. i, name = "QA Number " .. i, kills = i }) end
        S.start = table.concat(t, "\n") .. "\n"
        S.files[IM.FILE] = S.start
        S.fake = true
        stand(IM, "io", H.files(S.files))
        IM.reset()
        MM.openMemoriam()
    end)
    step(40, function()
        if need(MM.view == "memoriam" and w.sel and IM.count() == 3, "c34-S1 set-up: three reports in In Memoriam", tostring(MM.view) .. ", " .. IM.count()) then
            key(Keyboard.KEY_DELETE)
        end
    end)
    step(10, function()
        if need(w.confirm == "delete", "c34-S1 set-up: Delete asks about the picked report", w.confirm) then key(Keyboard.KEY_RETURN) end
    end)
    step(10, function()
        -- before: Return deleted the report while the hand was on Cancel (2 left)
        check(IM.count() == 3 and w.confirm == "delete", "c34-S1 In Memoriam: Return under the question deletes nothing", IM.count() .. " reports left, question " .. tostring(w.confirm))
        if w.confirm then key(Keyboard.KEY_ESCAPE) end
    end)
    step(10, function()
        -- before: a file held by another program for a moment read as empty, and the next death wrote over it (1 of 4)
        S.files[IM.FILE] = S.start
        S.blind = true
        IM.reset()
        IM.list()
        S.blind = false
        IM.add({ id = "qafm4", name = "QA Number 4" })
        local text, n = S.files[IM.FILE] or "", 0
        for i = 1, 4 do if string.find(text, "id=qafm" .. i, 1, true) then n = n + 1 end end
        check(n == 4, "c29-B4 a report added after a read that failed keeps the ones before it", n .. " of 4 in the file")
    end)
    step(5, function() S.blind = false; putBack() end, true)
end

-- 4. DESK NOTES AND DOCUMENTS (their files kept in memory) -----------------------------------------------
local function docsPart()
    local w, N, at
    local function fresh() N.reset(); N.seq = N.seq + 1 end
    step(2, function()
        w, N = MM.root.docsWin, ZeD.DeskNotes
        if not need(w and N and N.io and N.create and N.INDEX_FILE and MM.openDocs, "c27-B5 set-up: the desk notes") then return end
        S.fake = true
        stand(N, "io", H.files(S.files))
        fresh()
        -- before: the number that tells two long names apart was cut off at the next start, so both notes had one name
        local long = string.rep("Q", N.NAME_MAX)
        N.create(long, "one")
        N.create(long, "two")
        fresh()
        local l = N.list()
        check(#l == 2 and l[1].name ~= l[2].name, "c27-B5 two notes with one long name still differ after a start",
            #l .. " notes, " .. tostring(l[1] and l[1].name) .. " / " .. tostring(l[2] and l[2].name))
        -- before: a list held by another program read as empty, and the next note made wrote it without the others
        S.blind = true
        fresh()
        local late = N.create("QAfm late", "three")
        S.blind = false
        fresh()
        check(late == nil and #N.list() == 2, "c27-B4 a note made while the list cannot be read does not write over it",
            (late and "made" or "refused") .. ", " .. #N.list() .. " notes in the list")
        MM.openDocs()
    end)
    step(40, function()
        if not need(MM.view == "docs" and w.sel and N.get(w.sel), "c31-B2 set-up: Documents with a picked note", MM.view) then return end
        S.noteId = w.sel
        need(press(w, "rename"), "c31-B2 set-up: Rename in the band")
    end)
    step(10, function()
        if not need(w.confirm == "rename" and w.renameEntry, "c31-B2 set-up: Rename opens its field", w.confirm) then return end
        w.renameEntry:setText("QAfm renamed")
        w.renameEntry.onCommandEntered(w.renameEntry)      -- (Return goes down in the field)
        key(Keyboard.KEY_RETURN)                           -- (and comes up at the menu)
    end)
    step(10, function()
        -- before: the release of that same Return opened the note in the notepad
        local n = N.get(S.noteId)
        check(MM.view == "docs" and n ~= nil and n.name == "QAfm renamed", "c31-B2 Return in Rename gives the name and does not open the note",
            "view " .. tostring(MM.view) .. ", name " .. tostring(n and n.name))
        H.view("desktop")
    end)
    -- sixty notes, more than the window shows (the desk holds 24; the limit is stood in for)
    step(5, function()
        local t = { N.HEADER }
        for i = 1, 60 do t[#t + 1] = i .. "|1000|QAfm note " .. i end
        S.files[N.INDEX_FILE] = table.concat(t, "\n") .. "\n"
        stand(N, "MAX", 60)
        fresh()
        MM.forceGamepad = true
        MM.openDocs()
    end)
    step(40, function()
        local r = specOf(w, "row:1")
        at = (r and w._list) and math.floor(w._list.h / r.h) or 0
        if need(at > 2 and at < 54 and #N.list() == 60, "c31-B3 set-up: more notes than Documents shows", at .. " rows in sight of " .. #N.list()) then
            w.focusId = "row:" .. (at - 1)
        end
    end)
    for _ = 1, 5 do step(4, function() ms():onJoypadDirDown(nil) end) end
    step(6, function()
        -- before: the hand went on to rows out of sight and the list stayed at its top
        local f, l = specOf(w, w.focusId), w._list
        local inside = f and f.listId == "docs" and f.y >= l.y - 4 and f.y + f.h <= l.y + l.h + 4
        check(w.scroll > 0 and inside and true or false, "c31-B3 Documents scrolls with the controller's row",
            "focus " .. tostring(w.focusId) .. ", " .. at .. " rows in sight, scrolled " .. math.floor(w.scroll) .. " px")
    end)
    step(2, function() S.blind = false; MM.forceGamepad = false; if not S.dead then H.view("desktop") end; putBack() end, true)
end

-- 5. SANDBOX (nothing is saved) --------------------------------------------------------------------------
local function sandboxPart()
    local w, s
    step(2, function()
        w, s = MM.root.sandWin, ms().sandOptions
        if not need(w and w.find and s and s.listbox and s.presets and s.presetList, "c34-S3 set-up: the Sandbox window and the game's screen") then return end
        H.view("sandbox")
    end)
    step(60, function()
        if need(MM.view == "sandbox" and #w:pages() > 0 and w._rowsNow, "c34-S3 set-up: Sandbox shows its pages", MM.view) then w.find:setText("a") end
    end)
    step(20, function()
        if need(#w._rowsNow > 1, "c34-S3 set-up: a letter in Find finds settings", #w._rowsNow) then S.rows, S.d = w._rowsNow, draws(w) end
    end)
    step(30, function()
        -- before: every setting's words were joined, stripped and lowered on each frame, for a new list each time
        check(S.d.n > 5 and w._rowsNow == S.rows, "c34-S3 Sandbox keeps what Find found while nothing changes",
            #w._rowsNow .. " rows, " .. (w._rowsNow == S.rows and "one list" or "a new list") .. " over " .. S.d.n .. " frames")
        putBack()
        w.find:setText(" ")
    end)
    step(20, function()
        -- before: a space was looked for like a word, and every setting of every page was listed
        local own = w:rowsFor(w:pages()[w.pageIdx])
        check(w._rowsNow == own, "c34-S3 a space alone in Find keeps the page", #w._rowsNow .. " rows shown, " .. #own .. " on the page")
        w.find:setText("")
    end)
    step(10, function()
        local p = s.presets[s.presetList.selected]
        if not p or p.userDefined then note("N13 passed over: a preset of the player's own is the picked one"); return end
        local base, used, save, mine = ZeD.tr("UI_ZeD_Sandbox_NewPresetName"), {}, nil, false
        for _, it in ipairs(w:presetItems()) do
            if type(it) == "table" and it.text == ZeD.tr("UI_ZeD_Sandbox_SavePreset") then save = it.fn end
        end
        if not need(save, "N13 set-up: Save as preset in the presets' menu") then return end
        for _, o in ipairs(s.presets) do if o.userDefined then used[tostring(o.name)] = true end end
        if not used[base] then
            mine = true
            s.presets[#s.presets + 1] = { name = base, userDefined = true, options = p.options }
            used[base] = true
        end
        local okF = pcall(save)
        if mine then s.presets[#s.presets] = nil end      -- (the stand-in, gone in the same moment)
        local n = 1
        while used[base .. " " .. n] do n = n + 1 end
        -- before: the same name was offered again, and Save replaced the preset that had it
        check(okF and w.confirm == "save" and w.field:getText() == base .. " " .. n, "N13 Save as preset offers a name no preset has",
            "offered " .. tostring(w.field:getText()) .. ", " .. base .. " is taken")
    end)
    step(10, function() if w.confirm then press(w, "confirm:no") end end)
    step(5, function() if w and w.confirm then w:setConfirm(false) end end, true)
end

-- 6. OPTIONS (Apply is never pressed) --------------------------------------------------------------------
-- a page picked with Find empty and nothing scrolled; a page's row spec by what the row holds
function H.optPage(w, i)
    if tostring(w.find:getInternalText() or "") ~= "" then w.find:setText("") end
    w.pageIdx, w.scroll, w.focusId = i, 0, nil
end
function H.optRow(w, test)
    for i, p in ipairs(w:pages()) do
        for _, r in ipairs(w:rowsFor(p)) do if test(r) then return i end end
    end
    return nil
end
function H.optSpec(w, test)
    for _, b in ipairs(w._specs or {}) do if b.rowRef and test(b.rowRef) then return b end end
    return nil
end

local function optionKeyPart()
    local w, opt, el, code
    local function isRow(r) return r.kind == "key" and r.entry == el end
    step(2, function()
        w, opt = MM.root.optsWin, ZeD.Settings.nearbyLootKeyOption
        if not need(w and w.find and ms().mainOptions and MainOptions and MainOptions.keyText, "c34-B1 set-up: the Options window and the game's own") then return end
        if ZeD.Settings.lite() then
            note("c34-B1 and c33-B7 passed over: in the Lite style ZeD setup has neither row")
            S.ok = false
            return
        end
        H.view("options")
    end)
    step(60, function()
        el = opt and opt.element
        local at = (MM.view == "options" and type(el) == "table") and H.optRow(w, isRow) or nil
        if need(at, "c34-B1 set-up: the row of the Nearby loot key on ZeD setup", MM.view) then H.optPage(w, at) end
    end)
    step(20, function()
        local b, held = H.optSpec(w, isRow), {}
        for _, v in ipairs(MainOptions.keyText) do if not v.value and v.keyCode then held[v.keyCode] = true end end
        for _, k in ipairs({ Keyboard.KEY_APOSTROPHE, Keyboard.KEY_SEMICOLON, Keyboard.KEY_RBRACKET, Keyboard.KEY_LBRACKET, Keyboard.KEY_BACKSLASH,
                             Keyboard.KEY_SLASH, Keyboard.KEY_EQUALS, Keyboard.KEY_MINUS, Keyboard.KEY_PERIOD, Keyboard.KEY_COMMA }) do
            if not code and not held[k] then code = k end
        end
        if need(b and b.fn and code, "c34-B1 set-up: the row takes a press, and a key is free", tostring(code)) then
            S.elWas = { el.keyCode, el.shift, el.ctrl, el.alt }
            b.fn()
        end
    end)
    step(10, function()
        if not need(w.confirm == "key" and w.catcher, "c34-B1 set-up: the row waits for its key", w.confirm) then return end
        w.catcher:onKeyRelease(code)
        need(el.keyCode == code and not w.confirm, "c34-B1 set-up: the key is taken", tostring(el.keyCode) .. ", question " .. tostring(w.confirm))
    end)
    step(10, function()
        local o, per = ms().mainOptions, {}
        for _, pg in ipairs(w:pages()) do
            local n = 0
            for _, r in ipairs(w:rowsFor(pg)) do if r.kind == "key" and r.entry == el then n = n + 1 end end
            if n > 0 then per[#per + 1] = tostring(pg.raw) .. (pg.setup and " (setup)" or "") .. " " .. n end
        end
        note("N5 before leaving: changed mark " .. tostring(o and o.gameOptions and o.gameOptions.changed) .. ", any " .. tostring(w:anyChanged())
            .. ", counted " .. tostring(w:changedCount()) .. ", the key's rows on " .. table.concat(per, ", ") .. ", view " .. tostring(MM.view)
            .. ", window " .. tostring(MM.activeWindow() == w) .. ", key now " .. tostring(el.keyCode) .. ", question " .. tostring(w.confirm))
        MM.showView("load")                            -- (as File > Load Game does)
    end)
    step(20, function()
        -- before: the menu bar, an icon, Continue and Quit dropped what was not applied, and said nothing
        check(MM.view == "options" and w.confirm == "back", "N5 Options left by the menu bar with a change not applied asks first",
            "view " .. tostring(MM.view) .. ", question " .. tostring(w.confirm))
        if w.confirm then w:setConfirm(false) end
        if MM.view ~= "options" then H.view("options") end
    end)
    step(10, function() need(press(w, "back"), "c34-B1 set-up: Back in the band") end)
    step(10, function() if w.confirm == "back" then press(w, "confirm:yes") end end)      -- (Discard changes)
    step(30, function()
        -- before: a mod's key stayed as pressed after Discard changes, and the next Apply of anything saved it
        local want = tonumber(opt.key) or 0
        check(el.keyCode == want, "c34-B1 a mod's key thrown away in Options goes back to the saved one",
            "saved " .. want .. ", pressed " .. code .. ", now " .. tostring(el.keyCode))
        H.view("options")
    end)
    step(40, function() w.find:setText("in the world") end)
    step(20, function()
        -- before: the chords' rows were not marked as ZeD's own, and Find passed over them
        local all, n = w._findCache and w._findCache.rows or {}, 0
        for _, r in ipairs(all) do if r.kind == "chord" then n = n + 1 end end
        check(n > 0, "c33-B7 Find in Options finds the quick action chords by their help", n .. " chords among " .. #all .. " rows")
        w.find:setText("")
    end)
    step(5, function()
        if w and w.confirm then w:setConfirm(false) end
        local was = S.elWas
        S.elWas = nil
        if was and el.keyCode == code and code ~= was[1] then      -- (the old code, or a press that stopped half way)
            el.keyCode, el.shift, el.ctrl, el.alt = was[1], was[2], was[3], was[4]
        end
    end, true)
end

local function optionsPart()
    local w
    local function isPad(r) return r.kind == "special" end
    step(2, function()
        w = MM.root.optsWin
        if need(w and w.find and ms().mainOptions, "c14-S1 set-up: the Options window") then H.view("options") end
    end)
    step(40, function()
        local best, n = nil, 0
        for i, p in ipairs(w:pages()) do
            local k = #w:rowsFor(p)
            if k > n then best, n = i, k end
        end
        if need(best, "c14-S1 set-up: Options has pages") then H.optPage(w, best) end
    end)
    step(20, function()
        local sb = w._zedBars and w._zedBars["options:track"]
        if not (sb and sb._hit and sb._top and sb.arrowH and sb.arrowH > 0) then note("c14-S1 passed over: the longest page of Options has no bar with arrows"); return end
        local hit, y, mark = sb._hit, sb._top + sb.height - 2, #S.stands
        hit.drag(0, y)                                        -- (the press, on the down arrow)
        local down = sb.downPressed
        sb._heldAt = getTimestampMs() - 1000                  -- (held for a second by now)
        local c = counted(sb, "setScrollPos")
        for _ = 1, 20 do hit.drag(0, y) end
        putBack(mark)
        sb._held = false
        sb:handleMouseUp()
        -- before: a row for each frame, so a held arrow ran twice as fast at twice the frame rate (20 of 20)
        check(down and c.n <= 2, "c14-S1 a held scroll arrow goes by time, not by frames",
            down and (c.n .. " steps in 20 frames of one moment") or "the arrow took no press")
    end)
    step(5, function()
        S.padAt = H.optRow(w, isPad)
        if S.padAt then H.optPage(w, S.padAt) else note("c34-S5 passed over: the game's Options has no controller page here") end
    end)
    step(20, function()
        if not S.padAt then return end
        local b = H.optSpec(w, isPad)
        if need(b and b.fn, "c34-S5 set-up: the row of the button map") then b.fn() end
    end)
    step(40, function()
        if not S.padAt then return end
        if need(w.sub == "pad", "c34-S5 set-up: the button map opens", w.sub) then S.c, S.d = counted(MM, "padElements"), draws(w) end
    end)
    step(60, function()
        if not S.padAt then return end
        -- before: the game's list of the controller's parts was made again on every frame
        check(S.d.n > 10 and S.c.n * 4 < S.d.n, "c34-S5 the button map does not read the controller's parts on every frame",
            S.c.n .. " reads in " .. S.d.n .. " frames")
        putBack()
        press(w, "back")
    end)
    step(10, function() if w and w.sub then w:closeSub() end end, true)
end


-- 7. THE DESKTOP WINDOW (a stand-in halves the monitor while the window measures itself, so that it scrolls) -----------
local function desktopPart()
    local w, rec
    step(2, function()
        w = MM.root.desktopPickWin
        if need(w and w.drawSwatch and MM.openDesktopPick and ZeD.Atoms and ZeD.Atoms.frame, "c31-B4 set-up: the Desktop window") then MM.openDesktopPick() end
    end)
    step(40, function()
        if not need(MM.view == "desktopPick" and #w._specs > 10, "c31-B4 set-up: the Desktop window shows its swatches", MM.view) then return end
        rec = { n = 0, frames = 0, bad = 0, dims = 0, dimBad = 0 }
        local draw, lay, set, clear, rect, sw, frame = w.prerender, MM.layout, w.setStencilRect, w.clearStencilRect, w.drawRect, w.drawSwatch, ZeD.Atoms.frame
        stand(MM, "layout", function()
            local L = lay()
            if not rec.on then return L end
            local o = {}
            for k, v in pairs(L) do o[k] = v end
            o.th = math.floor(L.th * 0.5)
            return o
        end)
        stand(w, "prerender", function(self) rec.on, rec.last = true, nil; draw(self); rec.on = false; rec.n = rec.n + 1 end)
        stand(w, "setStencilRect", function(self, x, y, ww, hh)
            local b = self._body
            rec.last = (b and x == 0 and y == b.y and ww == b.w and hh == b.h) and "body" or "set"
            return set(self, x, y, ww, hh)
        end)
        stand(w, "clearStencilRect", function(self) rec.last = "clear"; return clear(self) end)
        stand(w, "drawSwatch", function(self, id, x, y, ww, hh, ...) rec.x, rec.y, rec.w, rec.h = x, y, ww, hh; return sw(self, id, x, y, ww, hh, ...) end)
        stand(ZeD.Atoms, "frame", function(p, x, y, ww, hh, ...)
            if p == w and rec.on and x == rec.x and y == rec.y and ww == rec.w and hh == rec.h then
                rec.frames = rec.frames + 1
                if rec.last ~= "body" then rec.bad = rec.bad + 1 end
            end
            return frame(p, x, y, ww, hh, ...)
        end)
        stand(w, "drawRect", function(self, x, y, ww, hh, a, r, g, b)
            if rec.on and a and a > 0 and a < 1 and r == 0 and g == 0 and b == 0 and x == rec.x and y == rec.y and ww == rec.w and hh == rec.h then
                rec.dims = rec.dims + 1
                if rec.last == "clear" then rec.dimBad = rec.dimBad + 1 end
            end
            return rect(self, x, y, ww, hh, a, r, g, b)
        end)
    end)
    step(20, function()
        if not need(w._body and rec.n > 5, "c31-B4 set-up: the Desktop window scrolls", rec.n .. " frames, " .. (w._body and "scrolls" or "does not scroll")) then return end
        -- before: a pattern's own clip left the list without one, and the frame drawn next was cut away
        check(rec.frames > 0 and rec.bad == 0, "c31-B4 the swatches keep their frames while the Desktop window scrolls", rec.bad .. " of " .. rec.frames .. " frames drawn outside the list's clip")
        -- open: the dim over the game's two pictures is drawn after their own clip is gone, and cut away
        check(rec.dims > 0 and rec.dimBad == 0, "menu2-6 the game's pictures keep their dim while the Desktop window scrolls", rec.dimBad .. " of " .. rec.dims .. " dims drawn outside any clip")
        getCore():TakeFullScreenshot("zqa_fm_menu_1_desktop_window.png")
    end)
    step(30, function() putBack(); if not press(w, "done") then H.view("main") end end)
end

-- 8. THE KEYBOARD MAP (one action that has no key gets one, and the game's own key file is read) --------------------------
function H.keyLines()
    local out, L = {}, GameFile.KEYS_B42:lines()
    for i = 0, L:size() - 1 do out[#out + 1] = tostring(L:get(i)) end
    return out
end
-- the key taken away again and the file as it was, line for line (the closing steps ask too; true when it is)
function H.keysBack()
    local k = S.keys
    if not k then return true end
    S.keys = nil
    ZeD.KeyboardMap.close(0)
    ZeD.KeyboardMap.setKey(k.name, 0)
    local function same()
        local now = H.keyLines()
        if #now ~= #k.lines then return false end
        for i, l in ipairs(k.lines) do if now[i] ~= l then return false end end
        return true
    end
    if same() then return true end
    local wr = GameFile.KEYS_B42:writer()
    if not wr then return false end
    for _, l in ipairs(k.lines) do wr:write(l .. "\r\n") end
    wr:close()
    return same()
end

local function keyboardPart()
    local KM, win, name, code
    local function box()
        for _, h in ipairs(win._hits) do if h.id == "bind" and h.name == name then return h end end
        return nil
    end
    step(2, function()
        KM = ZeD.KeyboardMap
        if not need(KM and KM.open and KM.read and KM.setKey and GameFile and GameFile.KEYS_B42 and GameFile.KEYS_B42:exists(),
            "c29-B1 set-up: the keyboard map and the game's key file") then return end
        local lines, now, there = H.keyLines(), KM.read(), {}
        for _, l in ipairs(lines) do there[l] = true end
        for _, g in ipairs(now.groups) do
            for _, r in ipairs(g.rows) do
                if r.code == 0 and there[r.name .. "=key:0"] and (not name or r.name == "Toggle Music") then name = r.name end
            end
        end
        for _, k in ipairs({ Keyboard.KEY_APOSTROPHE, Keyboard.KEY_SEMICOLON, Keyboard.KEY_RBRACKET, Keyboard.KEY_LBRACKET, Keyboard.KEY_BACKSLASH,
                             Keyboard.KEY_SLASH, Keyboard.KEY_EQUALS, Keyboard.KEY_MINUS, Keyboard.KEY_PERIOD, Keyboard.KEY_COMMA }) do
            if not code and not now.used[k] then code = k end
        end
        if need(name and code, "c29-B1 set-up: an action without a key, and a free key", tostring(name) .. ", " .. tostring(code)) then
            S.keys = { name = name, lines = lines }
            win = KM.open(0)
        end
    end)
    step(30, function()
        local h = box()
        if need(h and win._bodyH, "c29-B1 set-up: the action's row on the map") then
            win:scrollBy(math.floor(h.y + h.h / 2 - win:titleBarHeight() - win._bodyH / 2))
        end
    end)
    step(10, function()
        local h = box()
        if not need(h, "c29-B1 set-up: the action's row in sight") then return end
        local x, y = math.floor(h.x + h.w / 2), math.floor(h.y + h.h / 2)
        win:onMouseDown(x, y)
        win:onMouseUp(x, y)
        need(win.listening == name, "c29-B1 set-up: a press on the row waits for a key", tostring(win.listening))
    end)
    step(5, function() win:onKeyPress(code) end)
    step(10, function()
        local want, found = name .. "=key:" .. tostring(code), "no line"
        for _, l in ipairs(H.keyLines()) do if string.sub(l, 1, #name + 1) == name .. "=" then found = l end end
        -- before: the key went to ZeD's own copy of the file, which the game never reads, and was gone after a restart
        check(found == want, "c29-B1 p5-B1 a key set on the keyboard map is in the game's own key file", "the file has " .. found)
    end)
    step(5, function()
        if S.keys and not H.keysBack() then check(false, "c29-B1 put-back: the game's key file is not as it was") end
    end, true)
end

-- 9. THE DESCRIPTION EDITOR (opened with words of its own, as the Workshop's Edit button opens it) ----------------------
local function editorPart()
    local w
    local page = "[h1]QAfm page[/h1]\n\n[quote=Author]words one[/quote]\n\n[TABLE][TR][TD]a[/TD][TD]b[/TD][/TR][/TABLE]\n\n" ..
        "[table]stray[tr][td]c[/td][/tr]tail[/table]\n\n[url=https://x.y]line one\nline two[/url]\n\nlast line"
    local function open(text)
        S.got = nil
        MM.wsEditor = { text = text, title = "QAfm", limit = 7940, done = function(t) S.got = t end }
        H.view("wsdesc")
    end
    local function up() return MM.view == "wsdesc" and specOf(w, "use") ~= nil end
    step(2, function()
        w = MM.root.wsdescWin
        if need(w and ZeD.BB and ZeD.BB.write and ZeD.BB.parse, "c42-B2 set-up: the description editor") then open(page) end
    end)
    waitFor(20, 600, up, function(ok)
        if need(ok, "c42-B2 set-up: the description editor shows", MM.view) then S.c, S.d = counted(ZeD.BB, "write"), draws(w) end
    end)
    step(40, function()
        -- before: the whole description was put together again on every frame, only to count it
        check(S.d.n > 5 and S.c.n * 4 < S.d.n, "c30-S4 c42-S3 the description is not written out again on every frame", S.c.n .. " times in " .. S.d.n .. " frames")
        putBack()
        press(w, "use")
    end)
    step(20, function()
        local lost = {}
        for _, s in ipairs({ "[quote=Author]", "[TD]b[/TD]", "stray", "tail", "line two" }) do
            if not (S.got and string.find(S.got, s, 1, true)) then lost[#lost + 1] = s end
        end
        -- before: a quote's author, a table in capitals, the words beside a table's cells and a link's second line were lost
        check(S.got == page, "c42-B2 a Workshop page comes back from the editor as it went in",
            (not S.got and "nothing came back") or (#lost > 0 and ("lost: " .. table.concat(lost, ", "))) or (S.got == page and "as it was" or "changed"))
        local word, t = string.rep(string.char(233), 4), {}
        for i = 1, 1000 do t[i] = word end
        open("[h1]QAfm[/h1]\n\n" .. table.concat(t, " "))
    end)
    waitFor(20, 600, up, function(ok)
        if not need(ok, "c42-B4 set-up: the editor with a long text", MM.view) then return end
        local b, ask = specOf(w, "use"), tostring(w._bandAsk or "")
        -- before: it counted letters where Steam counts bytes, so 5,014 accented ones read as fitting
        check(b.disabled and true or false, "c42-B4 a page too long in bytes cannot be used", ask)
        -- open: the number is in bytes now, and the words beside it still say characters
        check(ask ~= "" and not string.find(string.lower(ask), "character", 1, true), "menu2-5 the count does not call bytes characters", ask)
        press(w, "cancel")
    end)
    step(10, function()
        MM.wsEditor = nil
        if not S.dead then H.view("desktop") end
        putBack()
    end, true)
end

-- 10. THE LUA CONSOLE (its files kept in memory; the game's own console is not at the menu, and is kept out of it) --------
-- the window taken down, then every stand-in (the closing steps ask too)
function H.consoleAway()
    local DC = ZeD.DebugConsole
    if not (S.con and DC) then return end
    S.con = nil
    if DC.win then DC.win:close(true) end
    putBack()
    ZeD.ConsoleLog.reset()
    ZeD.ConsoleScratch.rev = ZeD.ConsoleScratch.rev + 1
end

local function consolePart()
    local DC, CS, L, CC, win
    -- a press on the key cap, band button or page of this id
    local function tap(list, id)
        for _, r in ipairs(list or {}) do
            if r.id == id or r.page == id then
                local x, y = math.floor(r.x + r.w / 2), math.floor(r.y + r.h / 2)
                win:onMouseDown(x, y)
                win:onMouseUp(x, y)
                return true
            end
        end
        return false
    end
    -- the box's words changed in one go, as a paste over what it held, the cursor after them
    local function put(text)
        win.pad:setText(text)
        if DC.cursorOf(win.pad, text) ~= #text then
            local j, _, n = win.pad.javaObject, string.gsub(text, "\n", "")
            j:setMultipleLine(false)
            j:setCursorPos(#text)
            j:setMultipleLine(true)
            j:setCursorLine(n)
        end
    end
    -- a press on the first snippet ("snip") or the newest kept run ("hist") beside the box
    local function side(kind)
        local items = win:_sideItems()
        for _, h in ipairs(win._sHits or {}) do
            local it = items[h.i]
            if it and it.t == kind then
                win:onMouseDown(win._sideRect.x + 20, math.floor(h.y + h.h / 2))
                win.pad:unfocus()
                return true
            end
        end
        return false
    end
    local function lists(snips, hist)
        CS.snippets, CS.history = snips, hist
        CS.rev = CS.rev + 1
    end
    local function has(code)
        for _, s in ipairs(CS.snippets) do if s.code == code then return true end end
        return false
    end
    local function names()
        local t = {}
        for i, s in ipairs(CS.snippets) do t[i] = "'" .. tostring(s.name) .. "'" end
        return #t .. " snippets: " .. table.concat(t, ", ")
    end
    -- the box saved under the name the band offers (over: put over what the box holds, which is not emptied first)
    local function save(text, over)
        if not over then step(6, function() put("") end) end
        step(6, function() put(text) end)
        step(8, function() need(tap(win._keyHits, "save") and win.naming, "N6 set-up: Save snippet asks for a name") end)
        step(8, function() need(tap(win._bandRects, "nsave") and not win.naming, "N6 set-up: Save in the band") end)
    end

    step(2, function()
        DC, CS, L, CC = ZeD.DebugConsole, ZeD.ConsoleScratch, ZeD.ConsoleLog, ZeD.ConsoleCommands
        if not need(DC and DC.open and DC.P and DC.cursorOf and CS and L and L.reset and CC and CC.list and CS.canRun(),
            "N6 set-up: the Lua console and its scratchpad") then return end
        S.con = true
        stand(DC, "win", nil)
        stand(DC, "place", nil)
        stand(DC, "lastSent", nil)
        stand(DC, "exists", function() return true end)
        stand(DC, "game", function() return nil end)
        stand(DC, "feed", function() end)
        stand(DC.P, "jc", nil)
        stand(DC.P, "ok", false)
        stand(L, "fileReader", function() return nil end)
        stand(L, "fileWriter", function() return { write = function() end, close = function() end } end)
        stand(CS, "_loaded", true)
        stand(CS, "snippets", {})
        stand(CS, "history", {})
        CS.rev = CS.rev + 1
        win = DC.open()
        need(win, "N6 set-up: the console's window")
    end)
    step(30, function() need(tap(win._keyHits, "topad"), "N6 set-up: the Scratchpad key cap") end)
    step(10, function() need(win.mode == "pad" and win._sideRect, "N6 set-up: the scratchpad's box and its lists", win.mode) end)

    -- two scripts that start with the same line
    local one, two = "local qa = 1\nlocal one = qa + 1", "local qa = 1\nlocal two = qa + 2"
    save(one)
    save(two, true)
    step(4, function()
        -- open: the box was never empty, so it still counts as the first script, and Save puts the second in its place
        check(has(one) and has(two), "menu2-9 a script pasted over a saved one does not replace it", names())
        lists({ { name = "local qa = 1", code = one } }, {})
    end)
    save(two)
    step(4, function()
        -- before: the same name was offered again, and Save put the second script in place of the first without a word
        check(has(one) and has(two), "N6 a second script with the same first line does not replace the first", names())
        local long = "local list = getPlayer():getInventory() -- all of it"      -- (its 40th character is a space)
        S.long = long
        lists({ { name = string.sub(long, 1, 39), code = long .. "\nlocal a = 1" } }, {})
    end)
    save("local list = getPlayer():getInventory() -- all of it\nlocal b = 2")
    step(4, function()
        -- open: the name is cut at the space, looked for with it and saved without it, so the first script is replaced
        check(has(S.long .. "\nlocal a = 1") and has(S.long .. "\nlocal b = 2"), "menu2-1 the same with a first line cut at a space", names())
        lists({ { name = "QAfm one", code = "local one = 1" } }, { "local two = 2" })
        put("")
    end)

    -- a script being typed when a snippet is pressed
    step(8, function() put("local mine = 3") end)
    step(8, function() need(side("snip") and win:padText() == "local one = 1", "N12 set-up: a pressed snippet fills the box", win:padText()) end)
    step(4, function() win.pad.onPressDown() end)
    step(4, function()
        -- before: what was being typed was gone, and Down did nothing
        check(win:padText() == "local mine = 3", "N12 a script being typed comes back with Down after a snippet was pressed", "the box has '" .. win:padText() .. "'")
        put("")
    end)
    step(8, function() put("local other = 4") end)
    step(8, function() need(side("snip") and win:padText() == "local one = 1", "menu2-2 set-up: a pressed snippet fills the box", win:padText()) end)
    step(8, function() need(side("hist") and win:padText() == "local two = 2", "menu2-2 set-up: a pressed run fills the box", win:padText()) end)
    step(4, function() win.pad.onPressDown() end)
    step(4, function()
        -- open: the run takes the snippet for what was being typed, and that comes back
        check(win:padText() == "local other = 4", "menu2-2 it comes back after a snippet and then a kept run were pressed", "the box has '" .. win:padText() .. "'")
        put("")
    end)

    -- a run that does not compile (told so by a stand-in, so that no error of the game's own is made)
    step(8, function() put("local bad = 5") end)
    step(8, function()
        local mark, r = #S.stands, nil
        stand(_G, "loadstring", function() return nil, "attempted index: x of non-table: null" end)
        local ran = tap(win._bandRects, "run")
        putBack(mark)
        for i = L.last, L.first, -1 do if not r and L.rows[i] and L.rows[i].kind == "error" then r = L.rows[i] end end
        if not need(ran and r, "c26-B3 set-up: a failed run leaves an error in the log") then return end
        -- before: the row said it was the game's and named no file
        check(r.file == "console" and L.modName(r.mod) == ZeD.tr("UI_ZeD_Console_ModConsole"), "c26-B3 a failed run is the console's own error in the log",
            "from " .. tostring(L.modName(r.mod)) .. ", file '" .. tostring(r.file) .. "'")
    end)

    -- the Commands page, with a server that only writes down what it was sent
    step(8, function()
        local caps = {}
        for _, c in ipairs(CC.list) do for _, cap in ipairs(c.caps) do caps[cap] = true end end
        S.sent = {}
        stand(CC, "qaServer", true)
        stand(CC, "qaCaps", caps)
        stand(CC, "qaRole", "Admin")
        stand(CC, "qaRoles", {})
        stand(CC, "qaSend", function(t) S.sent[#S.sent + 1] = tostring(t); return "sent" end)
        tap(win._stripHits, "cmds")
    end)
    step(10, function() if need(win.page == "cmds" and win.chat, "c25-B7 set-up: the Commands page", win.page) then win.chat:setText("players") end end)
    step(8, function() need(tap(win._bandRects, "csend"), "c25-B7 set-up: Send in the band") end)
    step(8, function() win.chat:setText("hello there") end)
    step(8, function() tap(win._bandRects, "csend") end)
    step(4, function()
        -- before: both went out as typed and the page said Sent; the server drops the first letter and knew neither
        check(#S.sent == 1 and S.sent[1] == "/players", "c25-B7 a command typed without its slash gets one, and plain words are not sent",
            #S.sent .. " sent: " .. table.concat(S.sent, " | "))
    end)
    step(5, function() H.consoleAway() end, true)
end

-- 11. THE GAME'S FILE LIST; BACK IN TRAITS AND SPAWN ---------------------------------------------------------------------
local function smallPart()
    step(2, function()
        local F, V = ZeD.ModFiles, ZeD.VanillaLua
        if not need(F and F.isGameFile and F.sameBuild and V, "c41-B2 set-up: the list of the game's files") then return end
        local own, not_ = F.isGameFile("media/lua/client/ISUI/ISInventoryPane.lua"), F.isGameFile("media/lua/client/ISUI/zz_not_a_game_file.lua")
        -- before: the list was the last build's, so any file a mod put into one of the game's folders counted as the game's
        check(F.sameBuild() and own and not not_, "c41-B2 the list of the game's own files is this build's",
            "list " .. tostring(V.build) .. ", game " .. tostring(getCore():getVersion()) .. ", a file that is not the game's counts as " .. (not_ and "the game's" or "a mod's"))
    end)
    step(5, function()
        local p, v, tw, sw = ms().charCreationProfession, MapSpawnSelect and MapSpawnSelect.instance, MM.root.traitsWin, MM.root.spawnWin
        if not need(p and v and tw and sw and ms().bottomPanel, "c35-B1 set-up: the traits and spawn windows and the game's own") then return end
        local got = {}
        local te, se = v.textEntry, v.seedTextBox
        local name, seed = te and te:getText(), se and se:getText()
        stand(_G, "isClient", function() return true end)
        stand(MM, "showView", function(x) got[#got + 1] = "view " .. tostring(x) end)
        stand(p, "previousScreen", nil)
        stand(p, "onOptionMouseDown", function(_, b) got[#got + 1] = "traits " .. tostring(b and b.internal) end)
        stand(v, "previousScreen", nil)
        stand(MapSpawnSelect, "clickBack", function() got[#got + 1] = "spawn BACK" end)
        local ok1 = pcall(tw.back, tw)
        local ok2 = pcall(sw.back, sw)
        putBack()
        if te then te:setText(name or "") end
        if se then se:setText(seed or "") end
        if not ms().bottomPanel:isVisible() then ms().bottomPanel:setVisible(true) end
        -- before: New Game came up over a server that was still connected; the game's own Back leaves it
        check(ok1 and ok2 and table.concat(got, ", ") == "traits BACK, spawn BACK", "c35-B1 Back in traits and in spawn leaves the server that was being joined",
            table.concat(got, ", "))
    end)
end

-- 12. SERVER SETTINGS (a server of the script's own, QAfmserver; its files are taken away again) ---------------------------
-- the files of the script's own server, gone again (the closing steps ask too): how many are still there
function H.serverAway()
    local list = getServerSettingsManager():getSuffixes()
    local function there()
        local n = 0
        for i = 0, list:size() - 1 do if serverFileExists("QAfmserver" .. tostring(list:get(i))) then n = n + 1 end end
        return n
    end
    if there() > 0 then ServerSettings.new("QAfmserver"):deleteFiles() end
    return there()
end

local function serverPart()
    local w, srv, at
    local file = "QAfmserver_spawnpoints.lua"
    step(2, function()
        w, srv = MM.root.srvWin, ServerSettingsScreen and ServerSettingsScreen.instance
        if not need(w and w.find and srv and srv.pageStart and srv.pageEdit and srv.pageSpawnPoints and MM.root.hostWin and ServerSettings and ActiveMods,
            "c35-S3 set-up: the server settings window and the game's screen") then return end
        S.reset = ActiveMods.requiresResetLua
        stand(ActiveMods, "requiresResetLua", function() return false end)      -- (the game never loads its Lua again in this part)
        H.serverAway()
        MM.act.host()
    end)
    waitFor(60, 900, function() return MM.view == "host" end, function(ok)
        if not need(ok, "c35-S3 set-up: Host shows", MM.view) then return end
        -- the mods that are loaded now, so that Next has nothing to load
        local ids, l = {}, getActivatedMods()
        for i = 0, l:size() - 1 do ids[#ids + 1] = tostring(l:get(i)) end
        local ss = ServerSettings.new("QAfmserver")
        ss:resetToDefault()
        ss:clearSpawnRegions()
        ss:addSpawnRegion("QAfm region", file)
        ss:getServerOptions():getOptionByName("Mods"):setValue(table.concat(ids, ";"))
        local saved = ss:saveFiles()
        local points = ss:saveSpawnPointsFile(file, { unemployed = { { posX = 10700, posY = 9500, posZ = 0 } },
            chef = { { posX = 10710, posY = 9500, posZ = 0 }, { posX = 10720, posY = 9500, posZ = 0 } } })
        if not need(saved and points, "c35-S3 set-up: settings files of the script's own") then return end
        if not press(MM.root.hostWin, "edit") then MM.root.hostWin:editSettings() end
    end)
    waitFor(60, 900, function() return MM.view == "srvset" end, function(ok) need(ok, "c35-S3 set-up: the server settings show", MM.view) end)
    step(20, function()
        local i = nil
        for k, it in ipairs(srv.pageStart.listbox.items) do if tostring(it.text) == "QAfmserver" then i = k end end
        need(i and w:mode() == "list" and press(w, "l:files:" .. i), "c35-S3 set-up: QAfmserver in the list", w:mode() .. ", row " .. tostring(i))
    end)
    step(30, function() S.c, S.d = counted(_G, "serverFileExists"), draws(w) end)
    step(60, function()
        -- before: the disk was asked about each of the server's files on every frame, five a frame
        check(S.d.n > 10 and S.c.n * 2 < S.d.n, "c35-S3 the list of server settings does not ask the disk on every frame", S.c.n .. " looks in " .. S.d.n .. " frames")
        putBack(1)      -- (the first stand-in stays for the whole part)
        need(press(w, "edit"), "c35-S4 set-up: Edit in the band")
    end)
    waitFor(40, 900, function() return w:mode() == "mods" and w._mode == "mods" end, function(ok) need(ok, "c35-S4 set-up: the server's mods come first", w:mode()) end)
    step(10, function() need(press(w, "next"), "c35-S4 set-up: Next in the band") end)
    waitFor(40, 1200, function() return w:mode() == "edit" and w._mode == "edit" end, function(ok) need(ok, "c35-S4 set-up: the server's settings open", w:mode()) end)
    step(20, function() w.find:setText("a") end)
    step(20, function()
        if need(#w._rowsNow > 1, "c35-S4 set-up: a letter in Find finds settings", #w._rowsNow) then S.rows, S.d = w._rowsNow, draws(w) end
    end)
    step(30, function()
        -- before: every setting's words were put together again on each frame, for a new list each time
        check(S.d.n > 5 and w._rowsNow == S.rows, "c35-S4 the server settings keep what Find found while nothing changes",
            #w._rowsNow .. " rows, " .. (w._rowsNow == S.rows and "one list" or "a new list") .. " over " .. S.d.n .. " frames")
        putBack(1)
        w.find:setText(" ")
    end)
    step(20, function()
        -- open: a space is looked for like a word, and every setting of every page is listed
        local own = w:rowsFor(w:pages()[w.pageIdx])
        check(w._rowsNow == own, "menu1-3 a space alone in Find keeps the page in the server settings", #w._rowsNow .. " rows shown, " .. #own .. " on the page")
        w.find:setText("")
        for i, p in ipairs(w:pages()) do if not p.head and p.panel and p.panel.Type == "SpawnRegionsPanel" then at = i end end
        need(at, "c35-B2 set-up: the Spawn regions page")
    end)
    step(10, function()
        local h = hitOf(w, "srvset:page:" .. at)
        if h then h.fn() else w:selectPage(at) end
    end)
    step(20, function() need(press(w, "l:regions:1"), "c35-B2 set-up: the region in its list") end)
    step(10, function() need(press(w, "regEdit"), "c35-B2 set-up: Edit spawn points") end)
    step(40, function()
        local n, t = {}, {}
        for _, it in ipairs(srv.pageSpawnPoints.profListBox.items) do
            local id = tostring(it.item.professionType)
            n[id] = #(it.item.points or {})
            t[#t + 1] = id .. " " .. n[id]
        end
        -- before: the file was taken for one the game would not let a mod read, and the page opened empty
        check(w:mode() == "points" and n.unemployed == 1 and n.chef == 2, "c35-B2 a region that has spawn points opens with its points listed",
            "page " .. w:mode() .. ", " .. #t .. " occupations: " .. table.concat(t, ", "))
        if w:mode() == "points" then press(w, "back") end
    end)
    step(20, function()
        if w.confirm then press(w, "confirm:yes") end
        for i, p in ipairs(w:pages()) do
            if not p.head and not S.tickAt then
                for _, r in ipairs(w:rowsFor(p)) do if r.kind == "tick" and not S.tickAt then S.tickAt = i end end
            end
        end
        if need(w:mode() == "edit" and S.tickAt, "N3 set-up: a page of the settings with a box to tick", w:mode()) then w:selectPage(S.tickAt) end
    end)
    step(20, function()
        local b = H.optSpec(w, function(r) return r.kind == "tick" end)
        if need(b and b.fn, "N3 set-up: the box in its row") then b.fn() end
    end)
    step(20, function() S.changed = w:anyChanged(); MM.showView("load") end)      -- (as File > Load Game does)
    step(20, function()
        -- before: every setting changed was thrown away and nothing asked
        check(S.changed and MM.view == "srvset" and w.confirm == "discard", "N3 server settings left by the menu bar with a change asks first",
            "changed " .. tostring(S.changed) .. ", view " .. tostring(MM.view) .. ", question " .. tostring(w.confirm))
        if w.confirm then w:setConfirm(false) end
    end)
    step(10, function()
        check(MM.view == "srvset" and w:mode() == "edit" and w:anyChanged(), "N3 Cancel there stays, and the change is still in its box",
            "view " .. tostring(MM.view) .. ", page " .. w:mode() .. ", changed " .. tostring(w:anyChanged()))
        MM.showView("load")
    end)
    step(20, function() if w.confirm then press(w, "confirm:yes") end end)
    waitFor(20, 300, function() return MM.view == "load" end, function(ok)
        check(ok, "N3 Discard changes there goes on to Load Game", "view " .. tostring(MM.view))
        if not ok and w.confirm then w:setConfirm(false) end
    end)
    -- the way out: the points, the settings, the list, Host
    step(20, function() if w.confirm then press(w, "confirm:yes") end end)
    step(20, function() if w:mode() == "edit" then press(w, "back") end end)
    step(20, function() if w.confirm then press(w, "confirm:yes") end end)
    step(20, function()
        local n = H.serverAway()      -- (before Host is shown again, or it would pick this server)
        if n > 0 then check(false, "c35-S3 put-back: files of QAfmserver are left", n) end
        if w:mode() == "list" then press(w, "back") end
    end)
    waitFor(60, 600, function() return MM.view == "host" end, function() H.view("main") end)
    step(10, function()
        if w and w.confirm then w:setConfirm(false) end
        H.serverAway()
        putBack()
    end, true)
end

-- THE ORDER -------------------------------------------------------------------------------------------------------------
waitFor(60, 1500, function()
    return MM.root ~= nil and ms() ~= nil and MM.isUp(ms()) and not MM.waking and not MM.poweringOn() and not MM.powerOff
        and not (ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on())
end, function(ok)
    S.errs0, S.padWas = errs(), MM.forceGamepad
    if not ok then check(false, "set-up: ZeD's main menu is up and at rest"); S.ok, S.dead = false, true end
end, true)
part("Load game", loadPart)
part("Join", joinPart)
part("In Memoriam", memoriamPart)
part("desk notes and Documents", docsPart)
part("Sandbox", sandboxPart)
part("Options, a mod's key", optionKeyPart)
part("Options", optionsPart)
part("Desktop window", desktopPart)
part("keyboard map", keyboardPart)
part("description editor", editorPart)
part("Lua console", consolePart)
part("game files, Back", smallPart)
part("server settings", serverPart)

-- CLOSING (also when a part stopped, and when the time is up)
S.closeAt = #S.steps + 1
step(5, function()
    S.closing, S.part = true, "closing"
    H.consoleAway()
    putBack()
    MM.forceGamepad, MM.wsEditor = S.padWas, nil
    if S.reset and ActiveMods.requiresResetLua ~= S.reset then ActiveMods.requiresResetLua = S.reset end
    if not S.pendingDel then H.deleteBack() end
    if not H.keysBack() then check(false, "closing: the game's key file is not as it was") end
end, true)
step(5, function()
    H.dropServers()
    local n = H.serverAway()
    if n > 0 then check(false, "closing: files of QAfmserver are left", n) end
    if MM.root and ms() then
        if not ms().bottomPanel:isVisible() then ms().bottomPanel:setVisible(true) end
        H.view("main")
    end
end, true)
step(30, function()
    note("Lua errors while it ran: " .. (errs() - (S.errs0 or 0)))
    say("VERDICT " .. (S.fails > 0 and ("FAIL " .. S.fails) or ("PASS " .. S.passes)))
end, true)

S.on = function()
    local t = getTimestampMs()
    if not S.t0 then S.t0, S.t = t, t end
    S.n = S.n + 1
    if not S.closing and t - S.t0 > 240000 then
        check(false, "time: over four minutes, in the part " .. S.part)
        putBack()
        S.ok, S.dead, S.closing = false, true, true
        S.at, S.n, S.t = S.closeAt, 0, t
    end
    local s = S.steps[S.at]
    if not s then
        Events.OnFETick.Remove(S.on)
        say("DONE")
        return
    end
    if not S.ok and not s.always then S.at, S.n, S.t = S.at + 1, 0, t; return end
    local dt = t - S.t
    if S.n < s.ticks or dt < s.ticks * 16 then return end
    local res = true
    if s.cond then
        local okC, r = pcall(s.cond)
        res = (okC and r) and true or false
        if not res and dt < s.limit * 16 then return end
    end
    S.at, S.n, S.t = S.at + 1, 0, t
    local okF, err = pcall(s.fn, res)
    if not okF then
        S.fails = S.fails + 1
        say("ERR step " .. (S.at - 1) .. " (" .. S.part .. "): " .. tostring(err))
        putBack()
        S.ok = false
    end
end
if not MM or getPlayer() ~= nil then
    say("VERDICT FAIL 1: it runs at the main menu, with ZeD on")
    say("DONE")
else
    Events.OnFETick.Add(S.on)
end
