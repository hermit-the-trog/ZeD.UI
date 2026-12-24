-- ZeDUI/tools/qa/small_faults_sim.lua  (Dec 22 2026, Build): the small faults of QA's read (read_of_fixes.md, section 3)
-- that no other check covers, run on the real files' own lines.
--   lua ZeDUI/tools/qa/small_faults_sim.lua     (from the repo's root)
local ROOT = (arg[0]:gsub("\\", "/"):match("^(.*)/ZeDUI/tools/qa/") or ".") .. "/42/media/lua/client/ZeD/"
local n, bad = 0, 0
local function check(what, ok, got) n = n + 1; if not ok then bad = bad + 1; print("FAIL " .. what .. (got ~= nil and ("  got: " .. tostring(got)) or "")) end end
local function src(f) local h = assert(io.open(ROOT .. f, "rb")); local s = h:read("*a"):gsub("\r\n", "\n"); h:close(); return s end
local function fn(s, head, tail) local i = assert(s:find(head, 1, true), head); local _, j = s:find(tail or "\nend\n", i, true); return s:sub(i, j) end
local function run(code, env) local f = assert(loadstring(code)); setfenv(f, setmetatable(env, { __index = _G })); return f() end

do  -- animals1-2: the laundry's way back to its button goes along with the arrows
    local OC = { REFRESH = 1 }
    run(fn(src("ObjectCards.lua"), "function OC.browse(e, dir)"), { OC = OC })
    local a, b = { key = 1, back = { id = "gears" } }, { key = 2 }
    local e = { t = a, idx = 1, list = { a, b } }
    OC.browse(e, 1); check("BROWSE to the dryer: the way back is on it", e.t == b and b.back and b.back.id == "gears" and a.back == nil)
    OC.browse(e, -1); check("BROWSE and back", e.t == a and a.back and a.back.id == "gears")
    check("HUTCH its table is kept over the arrows", src("ObjectCardHutch.lua"):find("\ndef.keepShown = true", 1, true) ~= nil)
end

do  -- cards-2: a bag on the ground is where the bag is
    local PB = {}
    run(fn(src("ZeD_PutBack.lua"), "PB.REACH, PB.REACH_CAR = 4, 7"), { PB = PB })
    local function sq(x) return { getX = function() return x end, getY = function() return 0 end, getZ = function() return 0 end } end
    local floor = { getType = function() return "floor" end, getSquare = function() end, getWorldItem = function() end, getContainingItem = function() end, getVehiclePart = function() end }
    local chr = { getX = function() return 0.5 end, getY = function() return 0.5 end, getZ = function() return 0 end }
    local function bag(x, over, inner)
        local c = { getType = function() return "Bag" end, isInCharacterInventory = function() return false end, getSquare = function() end, getOutermostContainer = function() return floor end }
        c.getWorldItem = function() return x and { getSquare = function() return sq(x) end } or nil end
        c.getContainingItem = function() return { getContainer = function() return over or floor end } end
        return c
    end
    check("PUTBACK a bag on the ground two tiles off", PB.inReach(chr, bag(2)) == true)
    check("PUTBACK the same bag 15 tiles off", PB.inReach(chr, bag(15)) == false)
    check("PUTBACK a bag inside that bag", PB.inReach(chr, bag(nil, bag(15))) == false)
    check("PUTBACK a place that can't be told is the game's", PB.inReach(chr, bag(nil)) == true)
end

do  -- hud1-2: the wheel's Alarm slice says the minutes, and nothing for a watch nobody set
    local s = src("ZeD_DpadWheels.lua")
    local code = "return function(item) " .. fn(s, "    local alarm = safe(function()", "\n    end)\n") .. " return alarm end"
    local f = run(code, { safe = function(g) return g() end, getText = function(k) return k == "UI_On" and "On" or "Off" end })
    local function w(h, m, on) return { getHour = function() return h end, getMinute = function() return m end, isAlarmSet = function() return on end } end
    check("ALARM 6:30", f(w(6, 30, true)) == "6:30 | On", f(w(6, 30, true)))
    check("ALARM 14:00, off", f(w(14, 0, false)) == "14:00 | Off")
    check("ALARM never set", f(w(-1, -1, false)) == "Off", f(w(-1, -1, false)))
end

do  -- animals2-2: every class named there is a class of ZeD's
    local s = src("AnimalsTab.lua")
    local list = s:match("local DRAGGED = (%b{})")
    for name in list:gmatch("(ZeD_%w+) = true") do
        local found
        for _, f in ipairs({ "TwoWayFull.lua", "WindowCurtain.lua", "ZeD_Belt.lua", "ZeD_SeatPopout.lua", "ZeD_Watch.lua" }) do
            local h = io.open(ROOT .. f, "rb")
            if h then local t = h:read("*a"); h:close(); if t:find(':derive("' .. name .. '")', 1, true) then found = f end end
        end
        check("DRAGGED " .. name .. " is a class with that Type", found, "not found")
    end
end

do  -- menu2-1: a name cut at a space is the one it is saved by
    local S = { NAME_MAX = 40, lines = function(c) return { c } end }
    run("local function trim(s) return (s:gsub('^%s+', ''):gsub('%s+$', '')) end\n" .. fn(src("ZeD_ConsoleScratch.lua"), "function S.nameFrom(code)"), { S = S })
    local name = S.nameFrom("local list = getPlayer():getInventory() -- all of it")
    check("NAME no space at its end", not name:find("%s$") and #name == 39, "[" .. name .. "]")
end

do  -- words-12: the rows' help fills its places in every language
    local T = ROOT:gsub("client/ZeD/$", "shared/Translate/")
    for _, l in ipairs({ "AR", "CA", "CH", "CN", "CS", "DA", "DE", "EN", "ES", "ES_CL", "ES_MX", "FI", "FR", "HU", "ID", "IT", "JP", "KO", "NL", "NO", "PL", "PT", "PTBR", "RO", "RU", "TH", "TR", "UA" }) do
        local h = assert(io.open(T .. l .. "/UI.json", "rb")); local t = h:read("*a"); h:close()
        local a, b = t:match('"UI_ZeD_Cl_HelpRow"%s*:%s*"(.-)",?[\r\n]'), t:match('"UI_ZeD_Sfm_HelpRow"%s*:%s*"(.-)",?[\r\n]')
        check("WORDS " .. l, a and a:find("%1", 1, true) and a:find("%2", 1, true) and (not b or b:find("%1", 1, true) and b:find("%2", 1, true) and b:find("%3", 1, true))      -- (the second is on 1.2 alone)
            , tostring(a) .. " / " .. tostring(b))
    end
end
do  -- map-1 (punch 341): with the mouse alone the map's own cross is not live, though the unfolded map's focus stands on it
    local s = src("MapsTab.lua")
    local cues, win = false, { name = "w" }
    local cross = { id = "map:canvas", isCanvasCursor = true }
    local Fo = { getFocusedWindow = function() return win end, isFocused = function(w) return w == win end, getFocusedElement = function() return cross end,
        liveElement = function() return cues and cross or nil end }
    local el, id = run("local _focusOwner = function(w) return w end\n" .. fn(s, "local function _focusedEl(win)") .. fn(s, "local function _liveFocusId(win)")
        .. "return _focusedEl, _liveFocusId", { ZeD = { Input = { Focus = Fo } } })
    check("MAP the mouse alone: no cross", el(win) == nil and id(win) == nil)
    cues = true
    check("MAP the controller in use: the cross", el(win) == cross and id(win) == "map:canvas")
end

do  -- role-1 (punch 341): a role's name reads on a light window and on a dark one
    local t = io.open((ROOT:gsub("client/ZeD/$", "shared/ZeD/")) .. "Tokens.lua", "rb"); local tk = t:read("*a"):gsub("\r\n", "\n"); t:close()
    local Z = { T = {} }
    local i = tk:find("local function lin(c)", 1, true); local k = tk:find("function ZeD.legible(", i, true)
    local _, j = tk:find("\nend\n", k, true)
    run(tk:sub(i, j), { ZeD = Z })
    local F, roles = {}, { user = { r = 1, g = 1, b = 1 }, moderator = { r = 1, g = 0.65, b = 0 }, admin = { r = 1, g = 0, b = 0 } }
    run("local _ink = {}\n" .. fn(src("ZeD_AdminCards.lua"), "function F.roleColor(name)"), { F = F, ZeD = Z, M = { role = function(k) return roles[k] and { color = roles[k] } end } })
    for _, g in ipairs({ { r = 0.93, g = 0.93, b = 0.93 }, { r = 0.13, g = 0.13, b = 0.15 } }) do
        Z.T.surf1 = g
        for k in pairs(roles) do local c = F.roleColor(k); check("ROLE " .. k .. " reads", Z.contrast(c, g) >= 4.45, Z.contrast(c, g)) end
    end
    check("ROLE no such role", F.roleColor("none") == nil)
end

do  -- punch 342: Escape in a running game with changes in Sandbox options asks first
    local s, m = src("ZeD_SandboxInGame.lua"), src("ZeD_MainMenu.lua")
    local W, MM = {}, { ctx = {}, pauseView = "sandbox" }
    local back, server, quiet = 0, 0, function() end
    run(fn(s, "function ZeD_MMSandboxIG:finish()") .. fn(s, "function ZeD_MMSandboxIG:askLeave(go)") .. fn(s, "function ZeD_MMSandboxIG:setConfirm(mode)"),
        { ZeD_MMSandboxIG = W, MM = MM })
    run(fn(m, "function MM.pauseHolds(go, pad)"), { MM = MM, ms = function() return { inGame = true, isVisible = function() return true end } end })
    MM.act = { resume = function() server = server + 1 end }
    W.find, W.endCell, W.commitCell = { isFocused = function() return false end }, quiet, quiet
    W.anyChanged = function(w) return w.dirty end
    W.keyEscape = function(w) w:setConfirm(false); return true end
    MM.pauseSandbox = W
    local function go() back = back + 1 end
    W.confirm = false
    check("SANDBOX nothing changed: Escape goes back at once", MM.pauseHolds(go) == false and W.confirm == false)
    W.dirty = true
    check("SANDBOX a change: asked first", MM.pauseHolds(go) == true and W.confirm == "close" and back == 0)
    check("SANDBOX Escape again keeps editing", MM.pauseHolds(go) == true and W.confirm == false and W._leaveGo == nil and back == 0)
    MM.pauseHolds(go); W:finish()
    check("SANDBOX Discard changes goes on to the game", back == 1 and W.confirm == false and MM.pauseView == "pause")
    MM.pauseView = "sandbox"; W:setConfirm("close"); W:finish()
    check("SANDBOX Close and Discard stays on the pause screen", back == 1 and MM.pauseView == "pause")
    MM.pauseView, W.server = "sandbox", true; MM.pauseHolds(go); W:finish()
    check("SANDBOX a server's goes back once", back == 1 and server == 1 and W.server == false)
    -- (Dec 23 2026: shut some other way under the question, the window opens fresh with nothing held)
    W.load, W.refreshDiff, W.field, W.find.setText = quiet, quiet, { setVisible = quiet }, quiet
    run(fn(s, "function ZeD_MMSandboxIG:onShow()"), { ZeD_MMSandboxIG = W, MM = MM })
    MM.pauseView = "sandbox"; MM.pauseHolds(go, true); W:onShow(); W:finish()
    check("SANDBOX opened again: Close stays on the pause screen", back == 1 and MM.pauseView == "pause")
end

do  -- punch 348: Sandbox options on a controller: the question has its mark, and an answer leaves one
    local s = src("ZeD_SandboxInGame.lua")
    local W, quiet, page = { confirm = false, pageIdx = 1 }, function() end, nil
    run(fn(s, "function ZeD_MMSandboxIG:askApply()") .. fn(s, "function ZeD_MMSandboxIG:setConfirm(mode)") .. fn(s, "function ZeD_MMSandboxIG:showPage(raw)") .. fn(s, "function ZeD_MMSandboxIG:undoAll()"),
        { ZeD_MMSandboxIG = W, MM = { ctx = {}, clickSound = quiet } })
    local dirty = true
    W.pages = function() return { { raw = "Zombies" }, { raw = "~changed" } } end
    W.find = { getInternalText = function() return "" end }
    W.anyChanged = function() return dirty end
    W.refreshDiff, W.endCell, W.commitCell, W.diff, W.allRows = quiet, quiet, function(w) if w.typed then dirty, w.typed = w.typed == "new", nil end end, {}, function() return {} end
    W.focusId = "row:3"; W:askApply()
    check("SANDBOX PAD Apply's question: its mark is on Apply", W.confirm == "apply" and W.pageIdx == 2 and W.focusId == "confirm:yes", W.focusId)
    W:setConfirm(false)
    check("SANDBOX PAD Cancel: on the button that asks again", W.confirm == false and W.focusId == "apply", W.focusId)
    W.focusId = "row:3"; W:setConfirm("close"); W:askApply()
    check("SANDBOX PAD Apply at Close's question: its own has the mark", W.confirm == "apply" and W.focusId == "confirm:yes", W.focusId)
    W:setConfirm(false); W.focusId = "row:3"; W:setConfirm("undo"); W:setConfirm(false)
    check("SANDBOX PAD Cancel at Undo changes: back on the row", W.focusId == "row:3", W.focusId)
    W:setConfirm("undo"); W:undoAll()
    check("SANDBOX PAD undone: the mark waits on Close", W.confirm == false and W.focusId == "back", W.focusId)
    dirty = false; W.typed = "new"; W:askApply(); check("SANDBOX a number still being typed is asked about", W.confirm == "apply")
    W.confirm = false; W.typed = "old"; W:askApply(); check("SANDBOX typed back to what it was: nothing to ask", W.confirm == false)
    dirty = true; W.focusId = "apply"; W:setConfirm("apply"); dirty = false; W:setConfirm(false)
    check("SANDBOX PAD nothing left to apply: the mark is on Close", W.focusId == "back", W.focusId)
    run(fn(s, "function ZeD_MMSandboxIG:putBack(name, value)"), { ZeD_MMSandboxIG = W, MM = { clickSound = quiet } })
    W.ctls, W.setRowValue = { Zombies = {} }, function(_, _, v) dirty = v == "2" end
    W.focusId = "row:1"; W:putBack("Zombies", "2"); check("SANDBOX PAD put back from History: the mark waits on Apply", W.pageIdx == 2 and W.focusId == "apply", W.focusId)
    W.focusId = "row:1"; W:putBack("Zombies", "3"); check("SANDBOX PAD put back to what it is now: on Close", W.focusId == "back", W.focusId)
    -- under a question the D-pad and A stay on its answers, as in Options
    local o, base, pressed = src("ZeD_MainMenuOptions.lua"), {}, 0
    local P = { kind = "sandbox_ig", confirm = "close", focusId = "confirm:yes", focusedRow = quiet }
    base.joyDir = function(w, dir) w.focusId = (dir == "left") and "confirm:discard" or "row:5" end
    base.joyA = function() pressed = pressed + 1 end
    run("local SAFE_ANSWER = {}\n" .. fn(o, "function ZeD_MMOptions:joyDir(dir)") .. fn(o, "function ZeD_MMOptions:joyA()"), { ZeD_MMOptions = P, ZeD_MMWindow = base })
    P:joyDir("up"); check("SANDBOX PAD Up under a question stays on its answer", P.focusId == "confirm:yes", P.focusId)
    P:joyDir("right"); check("SANDBOX PAD Right past the last answer: still on it", P.focusId == "confirm:yes", P.focusId)
    P:joyDir("left"); check("SANDBOX PAD Left: the next answer", P.focusId == "confirm:discard", P.focusId)
    P.focusId = "row:5"; P:joyA(); check("SANDBOX PAD A off the answers presses nothing", pressed == 0 and P.focusId == "confirm:yes", P.focusId)
    P:joyA(); check("SANDBOX PAD A on an answer presses it", pressed == 1, pressed)
    -- typed on ZeD's keyboard: the mark is still on the field when the controller comes back (the game names what held it)
    local mm, ov, kb, M = src("ZeD_MainMenu.lua"), src("Overrides/MainMenu.lua"), {}, { deskAt = 1 }
    local MS, got = {}, 0
    M.window, M.isUp = function() return P end, function() return true end
    run(fn(mm, "function MM.joyFocus(m)"), { MM = M })
    run(fn(ov, "function MainScreen:onGainJoypadFocus(joypadData)"), { MainScreen = MS, MM = M, Safe = { on = function() return false end },
        O = { onGainJoypadFocus = function() got = got + 1 end }, ZeD = { Keyboard = { instance = kb } } })
    P.focusId = "row:7"; MS:onGainJoypadFocus({ switchingFocusFrom = kb }); check("PAD back from the keyboard: the field keeps its mark", P.focusId == "row:7" and got == 1, P.focusId)
    MS:onGainJoypadFocus({ switchingFocusFrom = {} }); check("PAD back from anything else: the mark starts over", P.focusId == nil and M.deskAt == nil, P.focusId)
end

do  -- punch 348: on the Changed page a setting back at the save's value keeps its row until the page is turned
    local s, quiet = src("ZeD_SandboxInGame.lua"), function() end
    local W = { confirm = false, pageIdx = 2, scroll = 0, base = { a = "3", b = "1", c = "x" }, find = { getInternalText = function() return "" end } }
    local at, rows = 0, { { name = "a", v = "4" }, { name = "b", v = "4" }, { name = "c", v = "x" } }
    local parts = {}
    for i, head in ipairs({ "allRows()", "changedRows()", "refreshDiff(force)", "undoAll()", "showPage(raw)" }) do parts[i] = fn(s, "function ZeD_MMSandboxIG:" .. head) end
    run(table.concat(parts), { ZeD_MMSandboxIG = W, MM = { now = function() at = at + 1000; return at end, clickSound = quiet }, ZeD = { tr = function(k) return k end } })
    local pages = { { raw = "Zombie", title = "Zombie" }, { raw = "~changed", virtual = "changed" } }
    W.pages, W.rowsFor, W.endCell = function() return pages end, function() return rows end, quiet
    W.rowValue, W.setRowValue, W.valueText = function(_, r) return r.v end, function(_, r, v) r.v = v end, function(_, _, v) return v end
    local function names() local t = {}; for _, r in ipairs(W:changedRows()) do t[#t + 1] = r.name or r.kind end; return table.concat(t, " ") end
    W:refreshDiff(true); check("CHANGED the two that differ", names() == "header a b", names())
    rows[1].v = "3"; W:refreshDiff(true)
    check("CHANGED one put back by hand keeps its place", names() == "header a b" and W.nDiff == 1 and rows[1].under == nil, names())
    W:refreshDiff(true); check("CHANGED ... the next look too", names() == "header a b", names())
    rows[1].v = "2"; W:refreshDiff(true); check("CHANGED gone past the save's value: a change again", W.nDiff == 2 and rows[1].under ~= nil, W.nDiff)
    rows[1].v = "3"; W:refreshDiff(true); W.pageIdx = 1; W:refreshDiff(); W.pageIdx = 2; W:refreshDiff()
    check("CHANGED turned away and back: only what differs", names() == "header b", names())
    rows[2].v = "1"; W:refreshDiff(true); check("CHANGED the last one put back stays too, and nothing is changed", names() == "header b" and W.nDiff == 0, names())
    W:showPage("~changed"); check("CHANGED asked about: only what differs", names() == "note", names())
    rows[1].v, rows[2].v = "5", "5"; W:refreshDiff(true); W:undoAll(); check("CHANGED undone: the page is empty", names() == "note" and W.nDiff == 0, names())
end

do  -- punch 344: what a trigger, or A held with an extension's tool, works at shows; the stick alone did
    local m = src("MapsTab.lua")
    local used, zoomed, axis, armed, down = 0, 0, {}, false, false
    local mp = { isReallyVisible = function() return true end }
    local win = { _worldMapPanel = mp }
    local Z = { T = { px = function(v) return v end }, MapsTab = { gpZoom = function() zoomed = zoomed + 1 end, gpMoveCursor = function() end },
        Input = { Focus = { getFocusedWindow = function() return win end, getFocusedElement = function() return { isCanvasCursor = true, mapWin = win } end, padUsed = function() used = used + 1 end },
            Detector = { getMode = function() return "gamepad" end } } }
    local pad = run("local _pad = { t = 0, zoomAt = {}, rest = {} }\n" .. fn(m, "local function _triggerPull(cid, axis)") .. fn(m, "local function _mapPadPlayer(pn, now, dt)") .. "return _mapPadPlayer",
        { ZeD = Z, MAP_GP_STICK_DEAD = 0.22, MAP_GP_STICK_PX_S = 900, MAP_GP_ZOOM_EVERY_MS = 110, getJoypadData = function() return { id = 0 } end,
          getControllerAxisValue = function(_, a) return axis[a] or (a >= 4 and -1 or 0) end, JoypadButton = { A = { isDown = function() return down end } },
          Ext = { anyArmed = function() return armed and {} or nil end, padTick = function() end } })
    pad(0, 1000, 0.1); check("MAP nothing touched: the marks are left alone", used == 0 and zoomed == 0, used)
    axis[5] = 1; pad(0, 1200, 0.1); check("MAP a trigger zooms and its cross shows", used == 1 and zoomed == 1, used)
    pad(0, 1250, 0.1); check("MAP ... all the while it is held", used == 2 and zoomed == 1, used)
    axis[5] = -1; down = true; pad(0, 1400, 0.1); check("MAP A held with no such tool is nothing", used == 2, used)
    armed = true; pad(0, 1500, 0.1); check("MAP A held with the eraser keeps the cross", used == 3, used)
    -- punch 344: the oven in its own window leaves no list to scroll in the tab
    local a = src("StationAppliance.lua")
    local i = a:find("if not opts and SA.isPopped(player, st) then", 1, true)
    check("OVEN popped out: its view is dropped", i ~= nil and a:sub(i, a:find("\n        return\n", i, true)):find("win._ovenView = nil", 1, true) ~= nil)
end

print("small_faults_sim: " .. n .. " checks, " .. bad .. " failed")
os.exit(bad == 0 and 0 or 1)
