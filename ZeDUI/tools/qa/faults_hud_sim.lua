-- ZeDUI/tools/qa/faults_hud_sim.lua  (Dec 22 2026, QA's hunt for faults, the HUD's files)
-- Each fault that was mended, shown on the code from before and gone in the new code, with the ordinary case beside it.
-- The REAL files are loaded on speed_hud_sim.lua's stand-ins for the game (its world() is read out of that file); a
-- click is a press on one frame and a release on a later one.
-- The old code is at ZED_OLD (its repo root) or ../base; with neither, the old half is left out and the sim says so.
-- What it can't show: the picture on the screen, a real server's answer, a real controller.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/faults_hud_sim.lua
-- It prints FAIL lines and a last line "faults_hud_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]faults_hud_sim%.lua$", "")
local C = "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function noop() end
local function read(path)
    local h = io.open(path, "rb"); if not h then return nil end
    local s = h:read("*a"):gsub("\r", ""); h:close(); return s
end
local OLD = os.getenv("ZED_OLD") or (ROOT .. "../base")
if not OLD:find("[/\\]$") then OLD = OLD .. "/" end
local om = read(OLD .. C .. "ZeD_Messages.lua")
if not om or om:find("local function errItem(", 1, true) then
    OLD = nil
    print("-- no copy from before: the faults are not shown on it")
end

-- the stand-ins: speed_hud_sim.lua from its top to the end of world()
local world, J, JL
do
    local src = assert(read(ROOT .. "ZeDUI/tools/qa/speed_hud_sim.lua"), "speed_hud_sim.lua")
    local stop = assert(src:find("\nlocal function same(a, b)", 1, true), "world() not found")
    local fn = assert(loadstring(src:sub(1, stop) .. "\nreturn world, J, JL", "=stand-ins"))
    setfenv(fn, setmetatable({ arg = { [0] = ROOT .. "ZeDUI/tools/qa/speed_hud_sim.lua" } }, { __index = _G }))
    world, J, JL = fn()
end
-- one function at the left edge, from its first line to its "end" there; "" when a file has none of that name
local function cut(root, f, head)
    local src = "\n" .. assert(read(root .. C .. f), f)
    local a = src:find("\n" .. head, 1, true)
    if not a then return "" end
    return src:sub(a + 1, (select(2, src:find("\nend\n", a, true))))
end
local function run(env, ...)
    local fn = assert(loadstring(table.concat({ ... }, "\n"), "=cut"))
    setfenv(fn, setmetatable(env, { __index = _G }))
    return fn()
end
-- both(name, f): f(root) is true when the code at root does it right. The new code must; the old code must not.
local function both(name, f)
    local ok, d = f(ROOT)
    check(name, ok == true, d)
    if OLD then check(name .. ": was wrong before", (f(OLD)) == false) end
end
-- the ordinary case: right in both
local function same(name, f)
    local ok, d = f(ROOT)
    check(name, ok == true, d)
    if OLD then local o, e = f(OLD); check(name .. ": as before", o == true, e) end
end
local function has(s, what) return s:find(what, 1, true) ~= nil end

-- ---------------------------------------------------------------------------------------------------------------
-- MESSAGES (c36-B2, c36-B7)
-- ---------------------------------------------------------------------------------------------------------------
local function messages(root)
    local W = world(root, { C .. "ZeD_PixelParts.lua", C .. "Balloon.lua", C .. "ZeD_Panel.lua", C .. "ZeD_Bubbles.lua",
        C .. "ZeD_Messages.lua", C .. "ZeD_MessagesWindow.lua" })
    W.players[0] = J({ getPlayerNum = 0, isDead = false })
    local list, total = {}, 0
    W.base.getLuaDebuggerErrorCount = function() return total end
    W.base.getLuaDebuggerErrors = function() return JL(list) end
    local function entry(s) total = total + 1; list[#list + 1] = s; if #list > 40 then table.remove(list, 1) end end
    -- one error as the game writes it: the separator with the message, the stack, the exception
    function W.throw(mod)
        entry("-----------------------------------------\nattempted index: x of non-table: null")
        entry("dumping Lua stack trace\nLua((MOD:" .. mod .. ")).go(Thing.lua:5)")
        entry("java.lang.RuntimeException: attempted index: x of non-table: null")
    end
    -- (the game counts an error a pcall caught: what the reader itself throws is an error the more)
    W.faults = 0
    W.Z.logOnce = function(_, e)
        W.faults = W.faults + 1
        entry("-----------------------------------------\n" .. tostring(e)); entry("java.lang.RuntimeException: " .. tostring(e))
    end
    W.M = W.Z.Messages
    function W.look() W.ms = W.ms + 16; W.fire("OnRenderTick") end
    function W.answer(mod) W.M.answered({ _zedSource = mod, kind = "modal", text = "Go on?" }, { title = "Yes" }) end
    function W.err(mod)
        local out, n = nil, 0
        for _, it in ipairs(W.M.sources[mod] and W.M.sources[mod].items or {}) do if it.k == "err" then out = out or it; n = n + 1 end end
        return out, n
    end
    W.look()
    return W
end
same("MESSAGES: a mod's errors on one card", function(root)
    local W = messages(root)
    W.throw("X"); W.look(); W.throw("X"); W.look()
    local e, n = W.err("X")
    return e ~= nil and n == 1 and e.count == 2 and W.faults == 0, n
end)
both("MESSAGES: an error after an answered question is filed, and nothing throws", function(root)
    local W = messages(root)
    W.throw("X"); W.look(); W.answer("X"); W.throw("X"); W.look()
    for _ = 1, 20 do W.look() end
    local e, n = W.err("X")
    return W.faults == 0 and n == 1 and e.count == 2, W.faults .. " faults, count " .. tostring(e and e.count)
end)
both("MESSAGES: errors after a note stay on one card", function(root)
    local W = messages(root)
    W.answer("X"); for _ = 1, 4 do W.throw("X"); W.look() end
    local e, n = W.err("X")
    return n == 1 and e.count == 4, n
end)
both("MESSAGES: Copy bug report holds them", function(root)
    local W = messages(root)
    W.answer("X"); W.throw("X"); W.look(); W.answer("X")
    local text, n = W.M.reportAll()
    return n == 1 and has(text, "X: 1 errors") and has(W.M.report("X"), "Thing.lua") and W.M.reportOne("X", 1) ~= "", n
end)
-- the marker that stands in for the game's error box, and the notice: an error is counted whatever the mod's line began as
local function marked(root, note)
    local W = messages(root)
    W.load(C .. "ZeD_ErrorBox.lua")
    W.Z.Belt = { isZeDSource = function() return false end }
    local E = W.Z.ErrorBox
    if note then W.answer("X") end
    local a0 = E.arrivals()
    W.throw("X"); W.look(); W.throw("X"); W.look()
    local _, others = E.errorTotals()
    local _, red = W.M.unread()
    return others == 2 and E.errorsBySource().X == 2 and E.arrivals() == a0 + 3 and red == true, others .. " " .. tostring(red)
end
both("MESSAGES: errors after a note bring the marker up", function(root) return marked(root, true) end)
same("MESSAGES: errors with no note too", function(root) return marked(root, false) end)
both("MESSAGES: a second controller lands on its note's button", function(root)
    local W = messages(root)
    W.M.add("Controllers", "mods", { k = "pad", head = "Plugged in", text = "Play with it?", padButtons = { { label = "Join", run = noop } } })
    local win = W.Z.MessagesWindow.openGuest({ id = 1 }, "Controllers")
    return win.zone == "cards" and win.cardFocus == 1, win.zone
end)
same("MESSAGES: with no button the pad starts on the list", function(root)
    local W = messages(root)
    W.M.add("Other", "mods", { k = "ask", text = "Done.", answer = "Yes" })
    return W.Z.MessagesWindow.openGuest({ id = 1 }, "Other").zone == "list"
end)

-- ---------------------------------------------------------------------------------------------------------------
-- A RADIO'S NAME (c18-B2)
-- ---------------------------------------------------------------------------------------------------------------
local function radioName(root, name)
    return run({ getText = function(k) return k end, _safeGet = function(d, f) return d[f] end },
        cut(root, "RadioTab.lua", "local function _radioName(e)"), "return _radioName")({ deviceData = { getDeviceName = name } })
end
for _, n in ipairs({ "Premium Tech. Walkie Talkie", "US ARMY COMM. Ham Radio" }) do
    both("RADIO: " .. n .. " keeps its whole name", function(root) local r = radioName(root, n); return r == n, r end)
end
same("RADIO: a bare full type is cut", function(root) return radioName(root, "Base.RadioRed") == "RadioRed" end)
same("RADIO: a plain name stays", function(root) return radioName(root, "Toy Walkie Talkie") == "Toy Walkie Talkie" end)

-- ---------------------------------------------------------------------------------------------------------------
-- THE BELT (c22-B1, and an empty main hand)
-- ---------------------------------------------------------------------------------------------------------------
local PADS = { AButton = "A", BButton = "B", XButton = "X", YButton = "Y", LBumper = "LB", RBumper = "RB" }
local function belt(root)
    local W = world(root, { C .. "ZeD_PixelParts.lua", C .. "Balloon.lua", C .. "ZeD_Panel.lua", C .. "ZeD_Belt.lua" })
    W.base.Joypad = PADS
    W.did = {}
    local function did(s) W.did[#W.did + 1] = s end
    W.base.ISInventoryPaneContextMenu = { unequipItem = function(it) did("away " .. it.name) end, createMenu = function(_, _, l) did("menu " .. l[1].name) end }
    W.p = { getPlayerNum = function() return 0 end, isDead = function() return false end,
        getPrimaryHandItem = function() return W.pri end, getSecondaryHandItem = function() return W.sec end }
    W.players[0] = W.p
    local B = W.Z.Belt
    B.activate = function(_, i) did("slot " .. i) end
    B.slotMenu = function(_, i) did("slotmenu " .. i) end
    B.pvpWords, B.noticeOnRow, B.simple = noop, function() return W.notice == true end, function() return true end
    local h = setmetatable({ playerNum = 0, _drawn = true, _boxes = {} }, { __index = W.env.ZeD_BeltHUD })
    h._ammoState = function() return W.gun and { max = 15, chamber = true } or nil end
    h._ammoWidth = function() return 60 end
    h._leavePad = function(s) s._gp = nil end
    h.setCapture = noop
    W.h = h
    W.slots = {}
    for i = 1, 3 do W.slots[i] = { slot = { slotType = "S" .. i } } end
    function W.lay() W.frame(); return h:_layoutCached(W.slots) end
    function W.pad(i) h._gp = { idx = i, inList = false, row = 1, list = {} } end
    function W.at() local b = h:_gpBox(); return b and (b.kind .. (b.i or b.n or b.which or "")) or "none" end
    function W.press(b) W.did = {}; h:onJoypadDown(b, {}); return table.concat(W.did, ",") end
    -- a click: down on one frame, up on a later one
    function W.click(which)
        W.did = {}
        for _, b in ipairs(h._boxes) do
            if b.kind == "hand" and b.which == which then
                local x, y = b.x + 2, b.y + math.floor(b.h / 2)
                h:onMouseDown(x, y); W.frame(); W.frame(); h:onMouseUp(x, y)
                return table.concat(W.did, ",")
            end
        end
        return "no box"
    end
    W.lay()
    return W
end
both("BELT: the pad stays on its slot when the drawn gun's ammo tab comes", function(root)
    local W = belt(root)
    W.sec = { name = "flashlight" }
    W.pad(W.h:_firstSlotIdx())
    if W.press("A") ~= "slot 1" then return nil, "the first press" end
    W.gun, W.pri = true, { name = "pistol" }
    W.lay()
    local second = W.press("A")
    return W.at() == "slot1" and second == "slot 1", W.at() .. " " .. second
end)
both("BELT: X there opens the slot's menu, not the off hand's", function(root)
    local W = belt(root)
    W.sec = { name = "flashlight" }
    W.pad(W.h:_firstSlotIdx())
    W.gun = true; W.lay()
    local s = W.press("X")
    return s == "slotmenu 1", s
end)
both("BELT: and it stays there when the gun is put away", function(root)
    local W = belt(root)
    W.gun = true; W.lay()
    W.pad(W.h:_firstSlotIdx() + 1)
    W.gun = nil; W.lay()
    return W.at() == "slot2", W.at()
end)
both("BELT: a box that goes leaves the pad inside the row", function(root)
    local W = belt(root)
    W.notice = true; W.lay()
    W.pad(#W.h._boxes)
    if W.at() ~= "notice" then return nil, W.at() end
    W.notice = false; W.lay()
    return W.h:_gpBox() ~= nil and W.at() ~= "ammo", W.at()
end)
same("BELT: a layout with nothing changed leaves the pad", function(root)
    local W = belt(root)
    W.pad(W.h:_firstSlotIdx() + 1)
    W.lay(); W.ms = W.ms + 2000; W.lay()
    return W.at() == "slot2", W.at()
end)
same("BELT: A on a hand puts its item away", function(root)
    local W = belt(root)
    W.pri, W.sec = { name = "axe" }, { name = "flashlight" }
    local t = {}
    for i, b in ipairs(W.h._boxes) do if b.kind == "hand" then W.pad(i); t[#t + 1] = W.press("A") end end
    t = table.concat(t, "|")
    return t == "away flashlight|away axe", t
end)
same("BELT: a click on a hand puts its item away", function(root)
    local W = belt(root)
    W.pri, W.sec = { name = "axe" }, { name = "flashlight" }
    local a, b = W.click("p"), W.click("s")
    return a == "away axe" and b == "away flashlight", a .. " " .. b
end)
both("BELT: a click on the empty main hand leaves the off hand alone", function(root)
    local W = belt(root)
    W.sec = { name = "flashlight" }
    local a = W.click("p")
    return a == "", a
end)

-- what each hand's box draws: the real frame, its boxes' own drawing left out
local function hands(root, pri, sec)
    local W = belt(root)
    W.pri, W.sec = pri and { name = pri }, sec and { name = sec }
    if pri == sec then W.sec = W.pri end
    local h, t = W.h, {}
    local B = W.Z.Belt
    h.wanted, h.boxAt = function() return true end, noop
    B.slots = function() return W.slots end
    W.base.getPlayerContextMenu, W.Z.Focus = noop, W.Z.Focus or { drawOverlay = noop }
    h._drawStrap, h._drawBuckle, h._drawButton, h._tooltip, h._drawPadList = noop, noop, noop, noop, noop
    h._drawBox = function(_, b, o) if b.kind == "hand" then t[b.which] = o.item and o.item.name or "empty" end end
    for _, k in ipairs({ "getX", "getY", "getWidth", "getHeight", "getMouseX", "getMouseY" }) do h[k] = function() return -1 end end
    for _, k in ipairs({ "setX", "setY", "setWidth", "setHeight" }) do h[k] = noop end
    W.frame(); h:_prerender()
    return tostring(t.p) .. " " .. tostring(t.s)
end
both("BELT: an empty main hand's box is drawn empty", function(root) local s = hands(root, nil, "flashlight"); return s == "empty flashlight", s end)
same("BELT: each hand's box draws its own", function(root) local s = hands(root, "axe", "flashlight"); return s == "axe flashlight", s end)
same("BELT: an empty off hand's too", function(root) local s = hands(root, "axe", nil); return s == "axe empty", s end)
same("BELT: one thing in both hands is drawn in the main hand", function(root) local s = hands(root, "axe", "axe"); return s == "axe empty" or s == "axe nil", s end)

-- ---------------------------------------------------------------------------------------------------------------
-- THE CAR RADIO'S MARK (c23-B1), A FACE CLOSED IN A DRAG (c20-B3)
-- ---------------------------------------------------------------------------------------------------------------
both("CAR RADIO: the controller's mark is on the key", function(root)
    local at
    local key = { id = "mute", x = 338, y = 110, w = 45, h = 17 }
    local env = { ZeD_CarRadio = {}, simpleOn = function() return false end, plateFor = function() return { w = 400, h = 140 } end,
        now = function() return 0 end, plateTex = noop, PRESS_SHADE = 0.2, OWN_FOCUS = { focused = true }, faceFocus = noop,
        O = { read = function() return { kind = "premium" } end }, P = { canvas = function() return {} end, BLACK = {} },
        PL = { draw = noop, cue = noop, hoverKey = noop, grabCue = noop, markKey = function(_, c, ox, oy, s) at = oy + c.y * s end },
        ZeD = { T = { accent = {} }, Atoms = { popCloseDraw = noop }, Focus = { drawOverlay = noop } } }
    run(env, cut(root, "ZeD_CarRadio.lua", "function ZeD_CarRadio:prerender()"))
    local w = setmetatable({ joyfocus = {}, focusId = "mute", livePart = function() return {} end, layout = function(s) s._s, s._lid = 1, 16 end,
        plateState = noop, controls = function() return { key } end, hasHit = function() return true end, drawPadStrip = noop }, { __index = env.ZeD_CarRadio })
    w:prerender()
    return at == w._hits[1].y, tostring(at) .. " for " .. tostring(w._hits[1].y)
end)
both("FACE: closed in the middle of a drag it lets the mouse go", function(root)
    local env = { ZeD_TwoWayFull = {}, JoypadState = { players = {} }, ZeD = {} }
    run(env, cut(root, "TwoWayFull.lua", "function ZeD_TwoWayFull:close()"))
    local w = setmetatable({ playerNum = 0, cap = true, _drag = {}, setCapture = function(s, v) s.cap = v end, setVisible = noop, removeFromUIManager = noop }, { __index = env.ZeD_TwoWayFull })
    w:close()
    return w.cap == false and w._drag == nil
end)

-- ---------------------------------------------------------------------------------------------------------------
-- SPEECH BALLOONS (c23-B2), A HELD BALLOON (c03-B6)
-- ---------------------------------------------------------------------------------------------------------------
local function speech(root)
    local W = world(root, { C .. "ZeD_PixelParts.lua", C .. "ZeD_Bubbles.lua" })
    W.p = { isSpeaking = function() return W.speaking end, isLocalPlayer = function() return true end, isDead = function() return false end,
        isAsleep = function() return W.asleep == true end, getPlayerNum = function() return 0 end }
    W.players[0] = W.p
    W.B = W.Z.Bubbles
    W.B.poll = noop
    W.B._sp = { [0] = { ms = W.ms, text = "Testing" } }
    W.speaking = true
    -- on for `ms`, a tick and a draw every 100 ms; paused: the draw alone
    function W.go(ms, paused)
        for _ = 1, ms / 100 do W.ms = W.ms + 100; if not paused then W.fire("OnTick") end; W.up = W.B.current(0, W.p, W.ms) ~= nil end
    end
    return W
end
same("SPEECH: a two-second line is gone after four", function(root)
    local W = speech(root)
    W.go(2000); W.speaking = false; W.go(1500)
    local up = W.up
    W.go(1000)
    return up and not W.up
end)
both("SPEECH: a long pause does not double it: gone after twenty seconds", function(root)
    local W = speech(root)
    W.go(1000); W.go(24000, true)
    return not W.up
end)
both("SPEECH: a line said before a sleep does not come back on waking", function(root)
    local W = speech(root)
    W.go(300); W.asleep = true
    for _ = 1, 600 do W.ms = W.ms + 100; W.fire("OnTick") end   -- (asleep: nothing draws)
    W.asleep, W.speaking = false, false
    W.go(200)
    return not W.up
end)
local function held(root, step)
    local W = world(root, { C .. "Balloon.lua" })
    local B, p = W.Z.Balloon, W.env.ISPanel:new(0, 0, 800, 600)
    W.frame(step)
    local x, y = B.draw(p, { kind = "plain", title = "Hold" }, { x = 100, y = 200, w = 20, h = 20 }, "above", { key = "k", owner = "o" })
    W.mouse.x, W.mouse.y = x + 3, y + 3
    local drawn, twice = 0, 0
    for _ = 1, 20 do
        W.frame(step)
        B.redrawHeld("o", p)
        local n = #W.drawn
        if n > 0 then drawn = drawn + 1 end
        B.redrawHeld("o", p)
        if #W.drawn > n then twice = twice + 1 end
    end
    return drawn, twice
end
both("BALLOON: held, with frames of 3 ms it is drawn on every one", function(root) local n = held(root, 3); return n == 20, n end)
same("BALLOON: held, with frames of 8 ms too, once a frame", function(root) local n, t = held(root, 8); return n == 20 and t == 0, n .. " " .. t end)

-- ---------------------------------------------------------------------------------------------------------------
-- THE CHAT (c25-B1, c25-B2, c25-B5)
-- ---------------------------------------------------------------------------------------------------------------
local function chat(root)
    local W = world(root)
    W.client = true
    W.sent, W.keys = {}, true
    W.base.Faction, W.base.SafeHouse = { getPlayerFaction = noop }, { hasSafehouse = noop }
    W.base.Joypad = PADS
    W.base.processSayMessage = function(t) W.sent[#W.sent + 1] = t end
    W.base.processGeneralMessage = W.base.processSayMessage
    W.base.SendCommandToServer = function(t) W.sent[#W.sent + 1] = "cmd " .. t end
    W.base.doKeyPress = function(v) W.keys = v end
    W.base.getServerOptions = function() return J({ getInteger = 0 }) end
    W.base.Capability = {}
    W.base.JoypadButton = { B = { isDown = function() return W.bDown == true end } }
    W.players[0] = J({ getRole = function() return J({ hasAdminPower = false, hasCapability = false }) end, getPlayerNum = 0, getUsername = "a" })
    W.load(C .. "ZeD_Panel.lua"); W.load(C .. "ZeD_Chat.lua")
    W.C = W.Z.Chat
    W.input = { text = "", focused = false, getText = function(s) return s.text end, setText = function(s, t) s.text = t end,
        focus = function(s) s.focused = true end, unfocus = function(s) s.focused = false end }
    W.win = setmetatable({ playerNum = 0, input = W.input, zone = "input", scroll = 0 }, { __index = W.env.ZeD_ChatWindow })
    -- ZeD's keyboard: its accept puts it away (the field gets the caret back), then tells the opener
    W.base.OnScreenKeyboard = { Show = function(_, box) W.kb = setmetatable({ textEntryBox = box }, { __index = W.base.ZeD_Keyboard }); return W.kb end }
    function W.accept() W.input.focused = true; local f = W.kb.onAccept; W.kb.onAccept = nil; if f then f(W.kb) end end
    -- a key of it pressed, with A or the pointer: the keyboard's own function, read out of its file
    W.base.ZeD_Keyboard = { accept = W.accept, enter = W.accept }
    run(setmetatable({ ZeD_Keyboard = W.base.ZeD_Keyboard, sound = noop, Keyboard = {} }, { __index = _G }), cut(root, "ZeD_Keyboard.lua", "function ZeD_Keyboard:pressKey(k)"))
    function W.key(id) local f = W.kb.pressKey or W.base.ZeD_Keyboard.pressKey; f(W.kb, { id = id }) end
    return W
end
both("CHAT: a controller's typed line is sent with RT or Enter", function(root)
    local W = chat(root)
    W.win:onJoypadDown("A", { id = 0 })
    W.input.text = "hi"
    W.frame(); W.accept()
    return #W.sent == 1 and W.sent[1] == "hi" and W.input.text == "" and not W.input.focused, #W.sent
end)
same("CHAT: B keeps the words in the line and sends nothing", function(root)
    local W = chat(root)
    W.win:onJoypadDown("A", { id = 0 })
    W.input.text = "hi"
    W.bDown = true; W.accept()
    return #W.sent == 0 and W.input.text == "hi"
end)
both("CHAT: the keyboard's Enter key sends the line", function(root)
    local W = chat(root)
    W.win:onJoypadDown("A", { id = 0 })
    W.input.text = "hi"
    W.key("accept")
    return #W.sent == 1 and W.input.text == "", #W.sent
end)
same("CHAT: its Back key keeps the words and sends nothing", function(root)
    local W = chat(root)
    W.win:onJoypadDown("A", { id = 0 })
    W.input.text = "hi"
    W.key("back")
    local kept = #W.sent == 0 and W.input.text == "hi"
    -- (another field's opening after it, on the same keyboard: that field's own answer is heard)
    local heard = false
    W.kb.onAccept = function() heard = true end
    W.key("back")
    return kept and heard, #W.sent
end)
same("CHAT: an empty line sends nothing", function(root)
    local W = chat(root)
    W.win:onJoypadDown("A", { id = 0 }); W.accept()
    return #W.sent == 0
end)
both("CHAT: a slash command's Enter is kept from the game", function(root)
    local W = chat(root)
    local ok = W.C.send("/help")
    return ok == true and W.sent[1] == "cmd /help" and W.keys == false and W.C._keysBackIn == 20, W.keys
end)
same("CHAT: a plain line's Enter is too", function(root)
    local W = chat(root)
    return W.C.send("hello") == true and W.keys == false
end)
both("CHAT: the pin's own words in the help line", function(root)
    local W = chat(root)
    local w, tr = W.win, W.Z.tr
    W.env.ZeD_Window._watchBoxes = function(s) s._pinHover = true; s._updHelp = tr("UI_ZeD_Win_HelpPin") end
    w:_watchBoxes()
    local a = w._updHelp
    w.pinned = true; w:_watchBoxes()
    return a == tr("UI_ZeD_Chat_HelpPin") and w._updHelp == tr("UI_ZeD_Chat_HelpUnpin"), a
end)
same("CHAT: ghosted, no box takes the press", function(root)
    local W = chat(root)
    local n = 0
    W.env.ZeD_Window._watchBoxes = function() n = n + 1 end
    W.win._ghost = true; W.win:_watchBoxes()
    return n == 0 and W.win._closeHover == false
end)

-- ---------------------------------------------------------------------------------------------------------------
-- THE HEATER (c27-B1, c27-B3)
-- ---------------------------------------------------------------------------------------------------------------
local function dash(root)
    local W = world(root, { C .. "ZeD_PixelParts.lua", C .. "ZeD_Plate.lua", C .. "ZeD_Panel.lua" })
    W.Z.RadioOps = W.Z.RadioOps or {}
    W.load(C .. "DashPx.lua"); W.load(C .. "ZeD_RadioOps.lua"); W.load(C .. "ZeD_Dashboard.lua")
    W.md, W.keyIn, W.bad = {}, true, 0
    local heater = { getModData = function() return W.md end }
    local v = J({ getPartById = function(_, id) return id == "Heater" and heater or nil end, isEngineRunning = false,
        isKeysInIgnition = function() return W.keyIn end, isDriver = true, getCurrentSpeedKmHour = 0, getBatteryCharge = 1 })
    local p = J({ getPlayerNum = 0, getVehicle = function() return v end })
    W.players[0] = p
    W.base.sendClientCommand = function(_, _, c, a) if c == "toggleHeater" then W.md.active, W.md.temperature = a.on, a.temp end end
    W.base.HaloTextHelper = { addBadText = function() W.bad = W.bad + 1 end }
    W.base.ISVehicleACUI = { updateButtons = function(s) s.ok:setEnable(W.keyIn or W.motor == true) end }
    local D = W.Z.Dashboard
    D._instances = { [0] = setmetatable({ playerNum = 0, vehicle = v, _driver = true, isVisible = function() return true end, _claim = noop }, { __index = W.env.ZeD_Dashboard }) }
    function W.key() return D.heater(p) end
    -- the plate's own actions are a local table: the heater's part of the file, run beside it
    local src = read(root .. C .. "ZeD_Dashboard.lua")
    local function piece(a, b) local i = assert(src:find(a, 1, true), a); return src:sub(i, src:find(b, i, true) - 1) .. "\n" end
    local fn = assert(loadstring(piece("local function _safe(", "\n") .. cut(root, "ZeD_Dashboard.lua", "local function heaterAllowed(")
        .. cut(root, "ZeD_Dashboard.lua", "local function _sendHeater(") .. "local ACT = {}\n" .. piece("ACT.heat   =", "ACT.mode   =") .. "return ACT", "=acts"))
    setfenv(fn, setmetatable({ D = D }, { __index = W.env }))
    local ACT = fn()
    -- a press on the plate, with the readings the dash has at that moment
    function W.act(id)
        local st = { heaterOn = W.md.active == true, heaterTemp = W.md.temperature or 0 }
        local mag = math.abs(st.heaterTemp)
        st.fan = (not st.heaterOn) and 0 or (mag >= 21 and 3 or (mag >= 12 and 2 or 1))
        st.ac = st.heaterOn and st.heaterTemp < 0
        ACT[id](p, v, st)
    end
    return W
end
both("HEATER: the key in a car never heated gives heat", function(root)
    local W = dash(root)
    if not W.key() then return nil, "the dash did not take it" end
    return W.md.active == true and W.md.temperature > 0, W.md.temperature
end)
same("HEATER: the key keeps the temperature it had", function(root)
    local W = dash(root)
    W.md.temperature = -15; W.key()
    local on, t = W.md.active, W.md.temperature
    W.key()
    return on == true and t == -15 and W.md.active == false and W.md.temperature == -15, t
end)
same("HEATER: with no key in, the heater key says so", function(root)
    local W = dash(root)
    W.keyIn = false; W.key()
    return W.md.active ~= true and W.bad == 1, W.bad
end)
both("HEATER: a step cooler from the first heat goes to cold air, not to nothing", function(root)
    local W = dash(root)
    W.md.active, W.md.temperature = true, 8
    W.act("tempdn")
    return W.md.active == true and W.md.temperature == -8, W.md.temperature
end)
same("HEATER: the other steps are eight apart, and one that is off can stand at 0", function(root)
    local W = dash(root)
    W.md.active, W.md.temperature = true, 8
    W.act("tempup")
    local a = W.md.temperature
    W.md.active, W.md.temperature = false, 8
    W.act("tempdn")
    return a == 16 and W.md.temperature == 0 and W.md.active == false, a
end)
for _, id in ipairs({ "heat", "ac", "def", "fanup" }) do
    both("HEATER: the plate's " .. id .. " asks for the key too", function(root)
        local W = dash(root)
        W.keyIn = false; W.act(id)
        return W.md.active ~= true and W.bad == 1, W.md.active
    end)
    same("HEATER: with the key in, " .. id .. " turns it on", function(root)
        local W = dash(root)
        W.act(id)
        return W.md.active == true and W.md.temperature ~= 0 and W.bad == 0
    end)
end
same("HEATER: on already with the key out, it can be stepped and turned off", function(root)
    local W = dash(root)
    W.keyIn, W.md.active, W.md.temperature = false, true, 16
    W.act("tempup"); local t = W.md.temperature
    W.act("heat")
    return t == 24 and W.md.active == false and W.bad == 0, t
end)
same("HEATER: a mod's own rule counts (a trailer home's motor)", function(root)
    local W = dash(root)
    W.keyIn, W.motor, W.md.temperature = false, true, 8
    W.key()
    return W.md.active == true
end)

-- ---------------------------------------------------------------------------------------------------------------
-- WHAT A MOD DRAWS LATE (c28-S6)
-- ---------------------------------------------------------------------------------------------------------------
local function errorBox(root)
    local W = world(root, { C .. "ZeD_Panel.lua", C .. "ZeD_Messages.lua", C .. "ZeD_ErrorBox.lua" })
    W.players[0] = J({ getPlayerNum = 0, isDead = false })
    local E = W.Z.ErrorBox
    E.hideWanted = function() return true end
    E._clip = { javaObject = { setStencilRect = function() W.clip = true end } }
    W.fire("OnGameStart"); W.fire("OnTick")
    -- a frame's end: true when the game's own box, drawn after it, is clipped
    function W.last() W.clip = false; W.fire("OnPostUIDraw"); return W.clip end
    return W
end
both("ERROR BOX: a handler a mod adds in the middle of a game is not clipped", function(root)
    local W = errorBox(root)
    W.frame(); W.last()
    local seen
    W.env.Events.OnPostUIDraw.Add(function() seen = not W.clip end)
    for _ = 1, 20 do W.frame(16); W.last() end
    return seen == true
end)
same("ERROR BOX: the game's box is clipped all the while", function(root)
    local W = errorBox(root)
    local n, had = 0, #W.handlers.OnPostUIDraw
    for _ = 1, 40 do W.frame(16); if W.last() then n = n + 1 end end
    return n == 40 and #W.handlers.OnPostUIDraw == had, n .. " " .. #W.handlers.OnPostUIDraw   -- (moved, never added twice)
end)

-- the marker in the box's place, frame by frame (c36-B2's other half: the mod's line began as a note)
local function marker(root, kind)
    local W = errorBox(root)
    local E, it = W.Z.ErrorBox, { k = "err", count = 1, read = false }
    W.Z.Messages.sources.X = { name = "X", kind = kind, items = { { k = "ask", text = "Go on?", read = true }, it } }
    W.frame(16)
    local was = E._mk.count or 0
    it.count = 3
    W.frame(16)
    return E._mk.count - was == 2 and E._mk.phase == "up" and E._mk.src[1] == "X", E._mk.count
end
both("ERROR BOX: the marker comes up for a mod that asked something first", function(root) return marker(root, "mods") end)
same("ERROR BOX: and for one that did not", function(root) return marker(root, "err") end)
for _, k in ipairs({ "mods", "err" }) do
    (k == "mods" and both or same)("ERROR BOX: an unread error is an error's tone, " .. k, function(root)
        local W = belt(root)
        W.Z.Messages = { sources = { X = { kind = k, items = { { k = "err", count = 1 }, { k = "ask", read = true } } } } }
        local a = W.Z.Belt.lampTone()
        W.Z.Messages.sources.X.kind, W.Z.Messages.sources.X.items[2].read = "mods", false
        return a == "others" and W.Z.Belt.lampTone() == "note", a
    end)
end

-- ---------------------------------------------------------------------------------------------------------------
-- THE GAME'S CORNER PROMPTS (c29-B2), THE LOG'S LATE REFUSAL (c29-B5)
-- ---------------------------------------------------------------------------------------------------------------
local function prompts(root, focus)
    local n = 0
    local env = { H = { replacing = function() return true end }, mode = function() return "always" end, getFocusForPlayer = function() return focus end,
        ISButtonPrompt = { prerender = function() n = n + 1 end } }
    run(env, cut(root, "ZeD_HintStrip.lua", "local function hookPrompt()"), "hookPrompt()")
    env.ISButtonPrompt.prerender({ player = 0 })
    return n
end
both("PROMPTS: a window of the game's with its own keeps them", function(root) local n = prompts(root, { overrideBPrompt = true, isValidPrompt = noop }); return n == 1, n end)
same("PROMPTS: in the world the strip stands in for them", function(root) local n = prompts(root, nil); return n == 0, n end)
same("PROMPTS: a window that only sets the flag has none", function(root) local n = prompts(root, { overrideBPrompt = true }); return n == 0, n end)

local function log(root)
    local cb, told = {}, { n = 0 }
    local Lm = { qid = 0, seq = 0, findCodes = noop }
    function Lm.bump() Lm.seq = Lm.seq + 1 end
    run({ Lm = Lm, Lg = {}, C = { requestOn = function(_, _, _, f) cb[#cb + 1] = f end } }, cut(root, "ZeD_Log.lua", "function Lm.ask("))
    function Lm.read() Lm.ask({}, function() told.n = told.n + 1 end) end
    return Lm, cb, told
end
both("LOG: an older read's late refusal changes nothing", function(root)
    local Lm, cb, told = log(root)
    Lm.read(); Lm.read()
    cb[1]({ ok = false, err = "fail" })
    return Lm.waiting == true and told.n == 0 and Lm.seq == 0, told.n
end)
same("LOG: this read's own refusal is told", function(root)
    local Lm, cb, told = log(root)
    Lm.read()
    cb[1]({ ok = false })
    return Lm.waiting == nil and told.n == 1
end)

-- ---------------------------------------------------------------------------------------------------------------
-- WHILE PAUSED IN A SPLIT VIEW (c37-B5), A CHROME BADGE'S ROWS (c37-B6)
-- ---------------------------------------------------------------------------------------------------------------
local function glasses(root, split)
    local W = world(root, { C .. "ZeD_PausedLook.lua" })
    local wins = {}
    local PL = W.Z.PausedLook
    PL.frameFor, PL.padHold = function(s) wins[#wins + 1] = s.key .. "=" .. tostring(s.get()) end, noop
    W.base.ZeD_CharacterWindow = { getWindow = function(pn) return "c" .. (pn or 0) end }
    W.base.ZeD_WorldWindow = { getWindow = function(pn) return "w" .. (pn or 0) end }
    W.Z.splitWindows = split
    PL.frame()
    return table.concat(wins, " ")
end
both("PAUSED: four players' windows each get their glass", function(root)
    local s = glasses(root, true)
    return s == "_glass=c0 _wglass=w0 _glassP2=c1 _wglassP2=w1 _glassP3=c2 _wglassP3=w2 _glassP4=c3 _wglassP4=w3", s
end)
same("PAUSED: one player's two", function(root) local s = glasses(root, nil); return s == "_glass=c0 _wglass=w0", s end)

-- the tone of each of the letter's seven rows, at a scale
local function chrome(root, scale)
    local W = world(root, { C .. "PixelFonts.lua", C .. "ZeD_PixelParts.lua" })
    local rows = {}
    local el = { drawRect = function(_, _, y, _, h, _, r, g, b) for i = 0, h - 1 do rows[math.floor((y + i) / scale)] = string.format("%.2f %.2f %.2f", r, g, b) end end }
    W.Z.Px.text({ el = el, k = 1, ox = 0, oy = 0 }, "H", 0, 0, nil, "57", scale, "l", "chrome")
    local t = {}
    for i = 0, 6 do t[#t + 1] = tostring(rows[i]) end
    return table.concat(t, "|")
end
both("CHROME: twice the size, the same shading", function(root) local a, b = chrome(root, 1), chrome(root, 2); return a == b, b end)
check("CHROME: at its own size", chrome(ROOT, 1):find("nil") == nil and (not OLD or chrome(ROOT, 1) == chrome(OLD, 1)))

-- ---------------------------------------------------------------------------------------------------------------
-- MOODLES IN LUA (c37-B1)
-- ---------------------------------------------------------------------------------------------------------------
local function moodles(root, quiet)
    local W = world(root)
    W.base.rawget = function(t, k) return t[k] end   -- (the game's: it goes on to the class)
    local cls = { render = noop, getBorderTexturePath = noop, getIconTexturePath = noop, getTexture = noop, isVisible = function(s) return s.active end }
    cls.__index = cls
    local h = setmetatable({ active = true }, cls)
    if quiet then h.render = function() end end
    W.base.ISMoodlesInLua, W.base.ISMoodlesInLuaHandle = cls, h
    W.load(C .. "ZeD_MoodleFrameworks.lua")
    return W.Z.MoodleFrameworks.lookOn(0), h, W
end
if read(ROOT .. C .. "ZeD_MoodleFrameworks.lua") then   -- (1.2's file)
both("MOODLES: Moodles in Lua's look comes on", function(root) return (moodles(root)) end)
same("MOODLES: not when another mod quieted its handle", function(root) return moodles(root, true) == false end)
same("MOODLES: nor when its column is off", function(root) local _, h, W = moodles(root); h.active = false; return W.Z.MoodleFrameworks.lookOn(0) == false end)
end

-- ---------------------------------------------------------------------------------------------------------------
-- A MOD'S KEYS ON THE SEAT PICKER (c39-B1)
-- ---------------------------------------------------------------------------------------------------------------
local function seats(root)
    local W = world(root, { C .. "ZeD_Panel.lua" })
    W.base.Joypad = PADS
    W.trunk, W.wound = 0, 0
    -- the game's window: its press looks among its buttons (ISPanelJoypad's), then the mod's part
    local Seat = {}
    function Seat.onJoypadDown(s, b)
        local row = s.joypadButtonsY[s.joypadIndexY]
        local _ = row and row[s.joypadIndex]
        if W.bad then error("the mod's own") end
        if b == "Y" then W.trunk = W.trunk + 1 end
    end
    function Seat.onKeyRelease(_, k) if k == 42 then W.wound = W.wound + 1 end end
    W.base.ISVehicleSeatUI = Seat
    W.load(C .. "ZeD_SeatChooser.lua")
    W.Z.StepAside = { ownerOfFn = function() return "MoreCarFeatures" end }
    W.s = setmetatable({ vehicle = J({ getScript = J({ getPassengerCount = 2 }), getMaxPassengers = 2 }), playerNum = 0, joypadSeat = 1, close = noop }, { __index = W.env.ZeD_SeatChooser })
    return W
end
local HAS_SEATS = read(ROOT .. C .. "ZeD_SeatChooser.lua"):find("function S.modPress(", 1, true) ~= nil   -- (1.2's: the stable line's picker takes no mod's keys)
if HAS_SEATS then
both("SEATS: the mod's Y works", function(root)
    local W = seats(root)
    W.s:onJoypadDown("Y", {}); W.frame(); W.s:onJoypadDown("Y", {})
    return W.trunk == 2, W.trunk
end)
both("SEATS: a button of the mod's that fails leaves its keys", function(root)
    local W = seats(root)
    W.bad = true
    for _ = 1, 4 do W.frame(); W.s:onJoypadDown("Y", {}) end
    W.frame(); W.s:onKeyRelease(42)
    return W.wound == 1, W.wound
end)
same("SEATS: a key of the mod's works", function(root) local W = seats(root); W.s:onKeyRelease(42); return W.wound == 1 end)
end

-- ---------------------------------------------------------------------------------------------------------------
-- A MOD'S COLUMN BUTTON (c39-S2)
-- ---------------------------------------------------------------------------------------------------------------
local function icons(root, beltFirst)
    local function button(name)
        return { vis = true, name = name, getIsVisible = function(s) return s.vis end, setVisible = function(s, v) s.vis = v end }
    end
    local panel, mods = { invBtn = button("inv"), mapBtn = button("map") }, button("mods")
    -- the belt's part (state) and the column's (hideButtons, showButtons), each cut from its file
    local state = run({ SB = { on = true }, look = noop, now = { k = { e = mods, inColumn = true } }, ICON = {},
        getCore = function() return { getGameMode = function() return "Sandbox" end } end, getPlayerData = function() return { equipped = panel } end },
        cut(root, "ZeD_SideButtons.lua", "local function state(key, pn)"), "return state")
    local hide, show = run({ HIDE = { "invBtn", "mapBtn" } }, cut(root, "Overrides/ScreenIcons.lua", "local function hideButtons("),
        cut(root, "Overrides/ScreenIcons.lua", "local function showButtons("), "return hideButtons, showButtons")
    if beltFirst then state("k", 0); hide(panel) else hide(panel); state("k", 0) end
    local gone = not (panel.invBtn.vis or panel.mapBtn.vis or mods.vis)
    state("k", 0)
    show(panel)
    local n = 0
    for _, b in ipairs({ panel.invBtn, panel.mapBtn, mods }) do if b.vis then n = n + 1 end end
    return gone and n == 3, n
end
if read(ROOT .. C .. "ZeD_SideButtons.lua") then   -- (1.2's file)
both("COLUMN: a mod's button comes back too when the belt drew first", function(root) return icons(root, true) end)
same("COLUMN: and when the column drew first", function(root) return icons(root, false) end)
end

-- ---------------------------------------------------------------------------------------------------------------
-- A TRADE (c41-B1, c41-B6)
-- ---------------------------------------------------------------------------------------------------------------
local function trade(root, pn)
    pn = pn or 0
    local W = world(root)
    W.base.ISTradingUI = { windows = {} }
    W.base.TradingState = { WindowWasClosed = "closed" }
    W.told = 0
    W.base.tradingUISendUpdateState = function() W.told = W.told + 1; if W.deaf then error("no such player") end end
    W.base.getPlayerByOnlineID = function() return W.other end
    W.wins, W.cards, W.closed = {}, {}, {}
    W.base.ZeD_WorldWindow = { openObjectCard = noop, getWindow = function(n) return W.wins[n or 0] end, getObjectCard = function(n) return W.cards[n or 0] end,
        closeObjectCard = function(n) W.closed[#W.closed + 1] = n or 0; W.cards[n or 0] = nil end }
    W.load(C .. "ZeD_Trade.lua")
    W.Z.ObjectCards = { kinds = { trade = {} } }
    W.split = pn > 0
    W.Z.windowsFor = function(n) return n == nil or n == 0 or W.split end   -- (Atoms.lua's: the others' only in a split view that fits)
    W.other = J({ getX = 0, getY = 0, getOnlineID = 7 })
    W.p = J({ getIndex = pn, getPlayerNum = pn, isDead = function() return W.dead == true end, getX = 0, getY = 0 })
    local TR = W.Z.Trade
    W.el = { vis = true, setVisible = function(s, v) s.vis = v end }
    local s = setmetatable({ player = W.p, other = W.other, index = pn, your = {}, his = {}, open = true, element = W.el, regroup = noop, reshow = noop }, TR.Session)
    TR.sessions[pn + 1], W.base.ISTradingUI.windows[pn + 1], W.cards[pn], W.s = s, W.el, { entry = { t = { s = s } } }, s
    return W
end
both("TRADE: dying ends it, so the next character is free", function(root)
    local W = trade(root)
    W.s:update()
    if not W.s.open then return nil, "it ended alive" end
    W.dead = true; W.s:update()
    return W.s.open == false and W.el.vis == false and W.base.ISTradingUI.windows[1] == nil and W.told == 1, W.told
end)
both("TRADE: and when the word to the other player fails too", function(root)
    local W = trade(root)
    W.dead, W.deaf = true, true
    local ok = pcall(W.s.update, W.s)
    return ok and W.s.open == false and W.base.ISTradingUI.windows[1] == nil
end)
same("TRADE: alive it goes on", function(root) local W = trade(root); for _ = 1, 5 do W.s:update() end; return W.s.open and W.told == 0 end)
both("TRADE: in a split view the first player's window does not end the second's", function(root)
    local W = trade(root, 1)
    W.wins[0], W.wins[1] = { _playerObj = {} }, { _playerObj = W.p }
    W.s:update()
    local on = W.s.open
    W.s:cancel()
    return on and W.closed[1] == 1, tostring(on) .. " " .. tostring(W.closed[1])
end)
same("TRADE: a split player's ends once their windows are the game's", function(root)
    local W = trade(root, 1)
    W.wins[0] = { _playerObj = {} }
    W.split = false
    W.s:update()
    return W.s.open == false and W.Z.Trade.canOpen(W.p) == false
end)

-- ---------------------------------------------------------------------------------------------------------------
-- THE WATCH'S ALARM (c42-B1, c42-B3)
-- ---------------------------------------------------------------------------------------------------------------
local function watch(root)
    local W = world(root, { C .. "ZeD_PixelParts.lua", C .. "ZeD_Plate.lua", C .. "PhysPx.lua", C .. "WatchMini.lua", C .. "ZeD_Panel.lua", C .. "ZeD_Watch.lua" })
    W.base.getGameTime = function() return J({ getHour = 9, getMinutes = 5, getTimeOfDay = 9.09, getDay = 13, getMonth = 6, getYear = 1993 }) end
    W.base.getClimateManager = function() return J({ getAirTemperatureForCharacter = 21, getTemperature = 21 }) end
    W.base.UIManager.getClock = function() return J({ getX = 1700, getY = 10, getWidth = 200, getHeight = 80, isVisible = true }) end
    local it = { is = { AlarmClockClothing = true }, h = 6, m = 30, on = true, server = {}, syncs = 0 }
    function it:getFullType() return "Base.WristWatch_Left_DigitalBlack" end
    function it:isDigital() return true end
    function it:isAlarmSet() return self.on end
    function it:setAlarmSet(v) self.on = v end
    function it:getHour() return self.h end
    function it:setHour(v) self.h = v end
    function it:getMinute() return self.m end
    function it:setMinute(v) self.m = v end
    function it:syncAlarmClock() self.syncs = self.syncs + 1; self.server = { on = self.on, h = self.h, m = self.m } end
    W.it = it
    W.players[0] = J({ getWornItems = function() return JL({ J({ getItem = it, getLocation = "base:leftwrist" }) }) end, getPlayerNum = 0 })
    W.w = W.env.ZeD_Watch:new(0)
    W.w._vis, W.w._item = true, it
    function W.told() return it.server.on == it.on and it.server.h == it.h and it.server.m == it.m end
    function W.face() W.frame(); W.w:_plain(W.players[0], it, 1, it.on, it.h); return table.concat(W.drawn, "\n") end
    function W.card(id) W.Z.Watch.cardPress({ _watchCard = { _item = it, _st = { display = {} } } }, id) end
    return W
end
for _, id in ipairs({ "alarm", "alarmtoggle", "setup", "setdn" }) do
    both("WATCH: the worn watch's " .. id .. " tells the server", function(root)
        local W = watch(root)
        local on, h = W.it.on, W.it.h
        W.w:_act(id)
        return (W.it.on ~= on or W.it.h ~= h) and W.told()
    end)
end
both("WATCH: a step past midnight, off and on again, tells it each time", function(root)
    local W = watch(root)
    W.it.h = 23; W.w:_act("setup")
    local a = W.it.on == false and W.told()
    W.w:_act("setup")
    return a and W.it.on == true and W.it.h == 0 and W.told()
end)
same("WATCH: the item card's keys tell it", function(root) local W = watch(root); W.card("alarm"); return W.it.on == false and W.told() end)
both("WATCH: the Lite clock says 6:30 for half past six", function(root) local s = watch(root).face(); return has(s, "6:30") and not has(s, "6:00") end)
same("WATCH: and 6:00 for six", function(root) local W = watch(root); W.it.m = 0; return has(W.face(), "6:00") end)
do
    local W = watch(ROOT)
    W.card("setup")
    check("WATCH: the card's once a press", W.it.syncs == 1 and W.told(), W.it.syncs)
    W.it.h, W.it.m = 6, 30
    W.face(); W.it.m = 45
    check("WATCH: another minute shows at once", has(W.face(), "6:45"))
    W.w._setOpen = true
    check("WATCH: and while it is being set", has(W.face(), "6:45"))
end

-- ---------------------------------------------------------------------------------------------------------------
-- THE LEFT COLUMN PUT AWAY (c50-B2)
-- ---------------------------------------------------------------------------------------------------------------
local function column(root)
    local W = world(root, { C .. "Balloon.lua", C .. "ZeD_Panel.lua", C .. "ZeD_Belt.lua" })
    local ui = {}
    local EL = W.base.ISUIElement
    function EL:addToUIManager() self._vis = true; self.javaObject = self.javaObject or {}; ui[#ui + 1] = self end
    function EL:getRight() return self.x + self.width end
    -- the game's column: its prerender ends with the cursor's keys, its render with the figures
    local Q = EL:derive("ISEquippedItem")
    function Q:prerender() local d = W.cursor; if d and d.isPlace3DCursor then d:drawPrompt(0, self) end end
    function Q:render() end
    function Q:renderFPS() if W.base.ISFPS.start and Q.text == nil then Q.text = "FPS: 120" end end
    function Q:checkToolTip() end
    function Q:addChild(c) self.children[#self.children + 1] = c end
    W.base.ISEquippedItem, W.base.ISFPS = Q, { start = false }
    W.base.ISHotbar = { render = noop, prerender = noop, setSizeAndPosition = noop, onKeyPressed = noop, onKeyKeepPressed = noop }
    W.base.getPlayerHotbar = noop
    W.base.getCell = function() return { getDrag = function() return W.cursor end } end
    W.players[0] = J({ getPlayerNum = 0, isDead = false, getBodyDamage = J({ getHealth = 100 }) })
    W.base.getCore = function() return J({ getGameMode = "Sandbox", getDebug = false, getOptionFontSize = 2, getScreenWidth = 1920, getScreenHeight = 1080 }) end
    W.load(C .. "Overrides/Belt.lua")
    local eq = Q:new(10, 10, 48, 400)
    eq.children, eq.chr, eq._vis, eq.invBtn, eq.previousHealth, eq.healthIconOscillatorLevel = {}, W.players[0], true, false, 100, 0
    ui[#ui + 1] = eq
    W.base.getPlayerData = function() return { equipped = eq } end
    W.eq = eq
    -- a frame as the game draws it: a hidden element draws nothing
    function W.draw()
        W.frame()
        for _, e in ipairs(ui) do if e._vis then e:prerender(); e:render() end end
        return table.concat(W.drawn, "\n")
    end
    for _ = 1, 40 do W.draw() end
    W.place = { isPlace3DCursor = true, drawPrompt = function(_, _, el) el:drawText("Rotate (R)", 1700, 1000) end }
    return W
end
both("COLUMN: put away, the Place Item keys still show", function(root)
    local W = column(root)
    if W.eq._vis then return nil, "the column did not go" end
    W.cursor = W.place
    return has(W.draw(), "Rotate (R)")
end)
both("COLUMN: and the Display FPS figures, where the game puts them", function(root)
    local W = column(root)
    W.base.ISFPS.start = true
    local s = W.draw()
    return has(s, "text FPS: 120 68.000 10.000"), s
end)
same("COLUMN: neither with no cursor and no key", function(root)
    local W = column(root)
    W.cursor = { isPlace3DCursor = false }
    return W.draw() == ""
end)
do
    local W = column(ROOT)
    W.cursor = W.place
    W.eq._zedColHidden, W.eq._vis, W.eq._zedColKeep = nil, true, true
    local _, n = W.draw():gsub("Rotate", "")
    check("COLUMN: up again, the game's own draws them, once", n == 1, n)
end

print("faults_hud_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
