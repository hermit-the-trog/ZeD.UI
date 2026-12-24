-- ZeDUI/tools/qa/faults_guide_sim.lua  (Dec 22 2026): the faults QA's hunt found in the guide, the studio, mail, tickets, the
-- staff cards and the server's side, with no game running. Each part runs the real files twice, the untouched copy (the
-- folder in ZEDQA_BASE, or ../base) and this one: the fault shows on the old and is gone on the new, and the ordinary case
-- beside it still works on both. A key or a click is pressed on one frame and let go on a later one. Without an old copy only
-- the new files are looked at.
-- The stand-ins are the other sims' own, read from those files up to a line each part names, so they never drift.
--   BOX      one sender can't push the others' letters out of a full mailbox (c51-B1)
--   RING     a busy account's newest log line is not the next one overwritten (c51-B2); a tow of car 0 is logged (c51-B4)
--   KEYS     a speed key stops at the studio and at the open book, and a controller's Start shuts the book (c39-B2)
--   ZONES    a safe zone's size as the game's own window has it (c22-B3)
--   PLANT    the farming cheat's own lines are not a mod's (c23-B3)
--   JOIN     a join screen that can't draw or can't be built leaves the plain question (c25-B3); the appeal is one line (c25-B6)
--   HAIR     "Done" only after a change, Stop while the hat comes off (c28-B3)
--   MAIL     an Outbox letter's header, Back's row and the row after a letter that went, Report once (c30-B1, c30-B3, c30-B4)
--   STORE    a lost list of mailboxes writes over no letters (c30-S7)
--   FIND     Find looks at the words that are read (c40-B2)
--   TICKETS  a game call that throws lets the next one go (c41-B4); a player called ALL or MORE (c41-B5)
--   OPTIONS  whose options, with the game in a folder called mods (c52-B2); no PZAPI on a server (c52-B3)
-- Run from the repo root:  lua51 ZeDUI/tools/qa/faults_guide_sim.lua   (a word after it runs only the parts it names)
-- It prints FAIL lines and a last line "faults_guide_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]faults_guide_sim%.lua$", "")
local ONLY = arg and arg[1] and string.upper(arg[1]) or nil
local CLIENT, SHARED = "42/media/lua/client/ZeD/", "42/media/lua/shared/ZeD/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function noop() end
local function readFile(path)
    local f = io.open(path, "rb"); if not f then return nil end
    local s = f:read("*a"); f:close(); return (s:gsub("\r\n", "\n"))
end
local BASE = os.getenv("ZEDQA_BASE") or (ROOT .. "../base")
if not readFile(BASE .. "/" .. CLIENT .. "ZeD_Studio.lua") then BASE = nil end
print(BASE and "(the old files at " .. BASE .. ")" or "(no old copy beside this one: the new files alone)")
local TREES = { { "new", ROOT } }
if BASE then table.insert(TREES, 1, { "old", BASE .. "/" }) end

-- a part: fn(root) gives a table of answers for each tree; then judge(new, old)
local function part(name, fn, judge)
    if ONLY and not name:find(ONLY, 1, true) then return end
    print("-- " .. name)
    local got = {}
    for _, t in ipairs(TREES) do
        local ok, r = xpcall(function() return fn(t[2]) end, debug.traceback)
        check(name .. " runs to its end on the " .. t[1] .. " files", ok, r)
        got[t[1]] = ok and r or {}
    end
    judge(got.new, got.old)
end
--- the fault: bad on the old files, good on the new
local function fault(name, new, old, key, bad, good)
    if old then check(name .. ": it shows on the old files", old[key] == bad, old[key]) end
    check(name .. ": gone", new[key] == good, new[key])
end
--- the ordinary case: the same on both
local function same(name, new, old, key, want)
    check(name, new[key] == want, new[key])
    if old then check(name .. " (as on the old files)", old[key] == want, old[key]) end
end

-- a set of globals of its own for one run: what the stand-ins and the files set stays in it
local function world()
    local env = setmetatable({}, { __index = _G })
    env._G = env
    env.loadfile = function(p) local f, e = loadfile(p); if f then setfenv(f, env) end return f, e end
    env.loadstring = function(s, n) local f, e = loadstring(s, n); if f then setfenv(f, env) end return f, e end
    env.dofile = function(p) return assert(env.loadfile(p))() end
    env.print = function(s) if tostring(s):sub(1, 5) == "FAIL " then check("the stand-ins' own: " .. tostring(s), false) end end
    env.OUT = {}
    return env
end
-- another sim's file up to a line, its folder set to root, then src: run on its own globals. What it answers is OUT
local function borrow(root, sim, upTo, src)
    local s = assert(readFile(ROOT .. "ZeDUI/tools/qa/" .. sim), "no " .. sim)
    local cut = assert(s:find(upTo, 1, true), sim .. " has no '" .. upTo .. "'")
    local n
    s, n = s:sub(1, cut - 1):gsub("\nlocal ROOT = [^\n]*", function() return "\nlocal ROOT = SIM_ROOT" end, 1)
    assert(n == 1, sim .. " has no ROOT line")
    local env = world()
    env.SIM_ROOT, env.arg = root, {}
    assert(env.loadstring(s .. "\n" .. src, "@" .. sim))()
    return env.OUT
end
-- a piece of a text: from one line up to another
local function between(s, from, to, after)
    local a = assert(s:find(from, after and assert(s:find(after, 1, true), "no '" .. after .. "'") or 1, true), "no '" .. from .. "'")
    local b = assert(s:find(to, a, true), "no '" .. to .. "'")
    return s:sub(a, b - 1)
end
local SPEED = "speed_guide_sim.lua"
local SPEED_HEAD = '\n-- ===========================================================================\nsection("OWNER"'
local function speedPiece(from, to, after) return between(assert(readFile(ROOT .. "ZeDUI/tools/qa/" .. SPEED)), from, to, after) end
local function guide(root, how)
    return borrow(root, SPEED, SPEED_HEAD, speedPiece("\n-- The guide's own stand-ins", '\nsection("BOOK"') .. '\nOUT.G = guideWorld("new", ' .. how .. ")").G
end

-- ===========================================================================
part("BOX", function(root)
    return borrow(root, "mail_sim.lua", 'section("joining: the hello', [==[
do
    world(); serverStart()
    local n = 0
    local function send(who, text)
        W.clock = W.clock + 61000        -- (inside the 60 an hour)
        n = n + 1
        raw(who, "p_send", { to = "Bob", text = text, cid = "c" .. n, rid = n })
        local a = lastAck(who)
        return a and a.ok == true
    end
    local function count(who) local b, k = md().boxes.bob, 0; for i = 1, b and b.n or 0 do if b[i].from == who then k = k + 1 end end; return k end
    local cb = clientJoin(player("Bob")); leave(cb)
    local mal, sent = player("Mallory"), 0
    online(mal)
    for _, f in ipairs({ "Ann", "Cid", "Dee" }) do local p = player(f); online(p); if send(p, "a letter from " .. f) then sent = sent + 1 end end
    OUT.sent = sent
    for i = 1, 60 do send(mal, "spam " .. i) end
    OUT.friends = count("Ann") + count("Cid") + count("Dee")
    OUT.n = md().boxes.bob.n
    OUT.last = md().boxes.bob[50].text
    local chars = 0
    for _, b in pairs(md().boxes) do for i = 1, b.n do chars = chars + #b[i].text + #b[i].subj end end
    OUT.chars = chars == md().chars
    -- the ordinary case: a friend's thirty letters into an empty box
    world(); serverStart()
    cb = clientJoin(player("Bob")); leave(cb)
    local ann = player("Ann"); online(ann)
    for i = 1, 30 do send(ann, "letter " .. i) end
    OUT.thirty = count("Ann")
    -- and a box full of letters from everyone: the oldest goes, as it did
    for i = 1, 20 do local p = player("P" .. i); online(p); send(p, "hello " .. i) end
    for i = 1, 5 do send(ann, "more " .. i) end
    OUT.oldest = md().boxes.bob[1].text
end]==])
end, function(new, old)
    same("three friends' letters go in", new, old, "sent", 3)
    fault("sixty letters from one player, the three friends' letters", new, old, "friends", 0, 3)
    same("the box holds its fifty", new, old, "n", 50)
    same("the newest is in it", new, old, "last", "spam 60")
    same("the count of characters is right", new, old, "chars", true)
    same("one friend's thirty letters are all kept", new, old, "thirty", 30)
    same("past fifty the busiest sender's oldest goes", new, old, "oldest", "letter 6")
end)

-- ===========================================================================
part("RING", function(root)
    return borrow(root, "log_sim.lua", 'section("the one log")', [==[
do
    local S0, log, AL
    local function fresh() boot({ extras = true }); S0 = Srv(); log = S0.A.md.log; AL = W.server.ZeD.Adm.L end
    local function line(who, text) S0.actionStore("admin", who, "x", nil, text) end
    local function has(text) for i = 1, log.n do if log[i] and log[i].text == text then return true end end return false end
    local function of(who) local n = 0; for i = 1, log.n do if log[i] and log[i].who == who then n = n + 1 end end return n end
    -- one account at its share, the ring full, its pointer at the end
    fresh()
    for i = 1, AL.LOG_ACTOR_MAX do line("Busy", "busy " .. i) end
    for i = 1, AL.LOG_MAX - log.n do line("P" .. (i % 20), "other " .. i) end
    OUT.full = log.n == AL.LOG_MAX and of("Busy") == AL.LOG_ACTOR_MAX
    line("Busy", "the marked one")
    line("P1", "the next")
    OUT.marked, OUT.next = has("the marked one"), has("the next")
    OUT.oldGone = not has("busy 1") and not has("busy 2")
    -- a long run at about a quarter of the lines, by chance: do any of Busy's go within 200 lines of being written
    local soon, alive, seed = 0, {}, 7
    for i = 1, 16000 do
        seed = (seed * 16807) % 2147483647
        local who, text = (seed % 1000 < 250) and "Busy" or ("P" .. (i % 20)), "run " .. i
        line(who, text)
        if who == "Busy" then alive[#alive + 1] = text end
        if i % 200 == 0 then
            local held = {}
            for k = 1, log.n do if log[k] then held[log[k].text] = true end end
            for _, a in ipairs(alive) do if not held[a] then soon = soon + 1 end end
            alive = {}
        end
    end
    OUT.soon = soon > 0
    OUT.n = log.n
    -- no account at its share: the pointer goes slot by slot, as before
    fresh()
    for i = 1, AL.LOG_MAX + 5 do line("P" .. (i % 20), "l " .. i) end
    OUT.oldestOut = not has("l 1") and has("l 100")
    OUT.order = log[log.at].text == "l " .. (AL.LOG_MAX + 5)
    -- a line from before the update, with no place kept, is an old one
    fresh()
    for i = 1, AL.LOG_MAX do log[i] = { s = i, t = 1, kind = "admin", who = "P" .. (i % 20), text = "was " .. i } end
    log.n, log.at, log.s, log.w = AL.LOG_MAX, 100, AL.LOG_MAX, nil
    line("P1", "after the update")
    OUT.update = log[101].text

    -- TOWS
    local function towed(a, b)
        fresh()
        local ca, cb = car(a, 900 + a, "CarNormal"), car(b, 900 + b, "PickUpTruck")
        ca.x, ca.y, cb.x, cb.y = 6283, 5352, 6285, 5352
        local mike = player("mike_d")
        W.online[#W.online + 1] = mike
        tick()
        -- (the command on one step, the hookup and the look on later ones)
        net(function() W.server.Events.OnClientCommand.fire("vehicle", "attachTrailer", mike, { vehicleA = a, vehicleB = b }) end)
        drain()
        cb.towedBy = ca
        tick(); tick()
        local A0 = S0.A.md
        for _, r in ipairs({ A0.log, A0.world or {}, A0.tap or {} }) do
            for i = 1, r.n or 0 do if r[i] and r[i].what == "tow" then return true end end
        end
        return false
    end
    OUT.tow0, OUT.tow0b, OUT.tow5 = towed(0, 5), towed(5, 0), towed(5, 6)
    local Lo, ok = S0.L, true
    for _, bad in ipairs({ -1, 0.5, 2147483647, "5", true }) do
        local before = #Lo.tows
        ok = pcall(Lo.onCommand, "vehicle", "attachTrailer", W.players.mike_d, { vehicleA = bad, vehicleB = 5 }) and #Lo.tows == before and ok
    end
    OUT.hostile = ok
end]==])
end, function(new, old)
    same("a full ring with one account at its share", new, old, "full", true)
    fault("the busy account's newest line after one line of another's", new, old, "marked", false, true)
    same("the other's line is there", new, old, "next", true)
    check("its oldest lines are the ones that went", new.oldGone == true)
    fault("its lines lost within 200 of being written", new, old, "soon", true, false)
    same("the ring holds what it did", new, old, "n", 2000)
    same("with nobody at the share the oldest line goes", new, old, "oldestOut", true)
    same("... the newest at the pointer", new, old, "order", true)
    same("a line from before the update counts as old", new, old, "update", "after the update")
    fault("a tow by car 0", new, old, "tow0", false, true)
    fault("a tow of car 0", new, old, "tow0b", false, true)
    same("any other tow", new, old, "tow5", true)
    same("numbers no car can have are turned away", new, old, "hostile", true)
end)

-- ===========================================================================
-- the game's SpeedControlsHandler.onKeyPressed (single player, in a game), over the speed W.speed
local KEYS = { ESC = 1, PAUSE = 25, X0 = 59, X1 = 60, X2 = 61, X3 = 62, STEP = 63, INV = 15 }
local BIND = { PAUSE = KEYS.PAUSE, NORMAL_SPEED = KEYS.X0, FAST_FORWARD_X1 = KEYS.X1, FAST_FORWARD_X2 = KEYS.X2, FAST_FORWARD_X3 = KEYS.X3, ["Step Forward"] = KEYS.STEP }
local function speedHandler(W, env)
    env.KeybindId = setmetatable({}, { __index = function(_, k) return BIND[k] and { id = k } or nil end })
    local core = env.getCore()
    local wired = setmetatable({ isKey = function(_, b, key) return BIND[type(b) == "table" and b.id or b] == key end }, { __index = core })
    env.getCore = function() return wired end
    return function(key)
        if env.isClient() then return end
        local K = env.KeybindId
        if wired:isKey(K.PAUSE, key) then W.speed = (W.speed > 0) and 0 or 1
        elseif wired:isKey(K.NORMAL_SPEED, key) then W.speed = 1
        elseif wired:isKey(K.FAST_FORWARD_X1, key) then W.speed = 2
        elseif wired:isKey(K.FAST_FORWARD_X2, key) then W.speed = 3
        elseif wired:isKey(K.FAST_FORWARD_X3, key) then W.speed = 4
        elseif wired:isKey("Step Forward", key) then W.stepped = true end
    end
end
-- a key pressed on one frame and let go on the next: the element first, the game when it did not keep it (GameKeyboard.update)
local function tapKey(el, key, game, frame)
    el:onKeyPress(key)
    el:isKeyConsumed(key)
    if frame then frame() end
    if not el:isKeyConsumed(key) then game(key) end
end
local SPEEDS = { "PAUSE", "X0", "X1", "X2", "X3", "STEP" }
part("KEYS", function(root)
    local out = {}
    -- the studio
    local env = borrow(root, "studio_sim.lua", "\n-- ---------------------------------------------------------------------------\n-- OPEN", "OUT.W, OUT.CHR, OUT.ST, OUT.env = W, CHR, ST, _G")
    local W, ST = env.W, env.ST
    local game = speedHandler(W, env.env)
    W.client, W.speed = false, 1
    for _, k in ipairs(SPEEDS) do
        ST.open(env.CHR)
        W.stepped = nil
        tapKey(ST.room, KEYS[k], game, function() ST.room:prerender() end)
        out["studio" .. k] = W.speed == 0 and not W.stepped and ST.isOpen()
        ST.close()
        W.speed = 1
    end
    ST.open(env.CHR)
    tapKey(ST.room, KEYS.ESC, game)
    out.studioEsc = not ST.isOpen() and W.speed == 1
    game(KEYS.X1)
    out.after = W.speed == 2
    -- the book
    local G = guide(root, "{ layer = true }")
    local gW = { speed = 1 }
    G.env.setGameSpeed = function(v) gW.speed = v end
    G.env.isClient = function() return gW.client == true end
    G.env.UIManager = setmetatable({ isShowPausedMessage = function() return true end, setShowPausedMessage = noop }, { __index = G.env.UIManager })
    G.env.GameKeyboard = { eatKeyPress = noop }
    G.env.Keyboard = { KEY_ESCAPE = KEYS.ESC, KEY_LEFT = 203, KEY_RIGHT = 205, KEY_PRIOR = 201, KEY_NEXT = 209, KEY_HOME = 199 }
    game = speedHandler(gW, G.env)
    local B = G.Z.GuideBook
    for _, k in ipairs(SPEEDS) do
        local bk = B.open(0)
        local was = gW.speed
        gW.stepped = nil
        tapKey(bk, KEYS[k], game)
        out["book" .. k] = was == 0 and gW.speed == 0 and not gW.stepped
        B.close(0)
    end
    local bk = B.open(0)
    local heard = 0
    tapKey(bk, KEYS.INV, function() heard = heard + 1 end)
    out.bookOther = heard == 1
    out.bookEsc = bk:isKeyConsumed(KEYS.ESC) == true
    gW.client = true
    out.bookServer = bk:isKeyConsumed(KEYS.X1) == false
    gW.client = false
    tapKey(bk, KEYS.ESC, game)
    out.bookShut = not B.isOpen(0) and gW.speed == 1
    -- a controller's Start: ZeD.padStart as it is, over the game's own onPauseButtonPressed (JoyPadSetup.lua: single player with
    -- the game paused is Play; anything else opens the pause menu)
    local Joypad = { AButton = 0, BButton = 1, XButton = 2, YButton = 3, LBumper = 4, RBumper = 5, Back = 6, Start = 7 }
    G.env.Joypad = Joypad
    G.env.JoypadState = { players = {} }
    G.env.updateJoypadFocus = noop
    local menus = 0
    local controller = { onPauseButtonPressed = function() if not gW.client and gW.speed == 0 then gW.speed = 1 else menus = menus + 1 end end }
    local env2 = { ZeD = G.Z, Joypad = Joypad, JoypadState = G.env.JoypadState, type = type }
    setfenv(assert(loadstring(between(assert(readFile(root .. CLIENT .. "ZeD_Panel.lua")), "function ZeD.padStart(", "\nfunction ZeD_Panel:onJoypadDown"))), env2)()
    local was = { focus = "the window before" }
    local jd = { controller = controller, focus = was.focus }
    G.env.JoypadState.players[1] = jd
    bk = B.open(0)
    local took = jd.focus == bk and gW.speed == 0
    bk:onJoypadDown(Joypad.Start, jd)
    out.padBehind = took and gW.speed > 0 and B.isOpen(0)
    out.padStart = gW.speed == 1 and not B.isOpen(0) and jd.focus == was.focus and menus == 0
    if B.isOpen(0) then B.close(0) end
    bk = B.open(0)
    bk:onJoypadDown(Joypad.RBumper, jd)
    out.padTurn = B.isOpen(0) and gW.speed == 0
    bk:onJoypadDown(Joypad.BButton, jd)
    out.padB = not B.isOpen(0) and gW.speed == 1
    gW.client = true
    bk = B.open(0)
    bk:onJoypadDown(Joypad.Start, jd)
    out.padServer = menus == 1 and B.isOpen(0)
    B.close(0)
    gW.client = false
    return out
end, function(new, old)
    local words = { PAUSE = "the pause key", X0 = "normal speed", X1 = "fast forward", X2 = "faster", X3 = "fastest", STEP = "a step" }
    for _, k in ipairs(SPEEDS) do
        fault("the studio open, " .. words[k] .. ": the game stays paused", new, old, "studio" .. k, false, true)
        fault("the book open, " .. words[k] .. ": the game stays paused", new, old, "book" .. k, false, true)
    end
    same("Escape still leaves the studio, at the speed before", new, old, "studioEsc", true)
    same("the speed keys work once it is closed", new, old, "after", true)
    same("another key passes the open book as it did", new, old, "bookOther", true)
    same("Escape is still the book's", new, old, "bookEsc", true)
    same("... and closes it, the game running", new, old, "bookShut", true)
    same("on a server the book keeps no speed key", new, old, "bookServer", true)
    fault("Start on a controller runs the game behind the open book", new, old, "padBehind", true, false)
    check("... it shuts the book, the game running and the controller back where it was", new.padStart == true)
    same("the bumpers still turn a page", new, old, "padTurn", true)
    same("B still shuts it", new, old, "padB", true)
    same("on a server Start still opens the pause menu", new, old, "padServer", true)
end)

-- ===========================================================================
part("ZONES", function(root)
    local W = borrow(root, SPEED, SPEED_HEAD, "do\n" .. speedPiece("\n    -- a stand-in for all a file only names as it loads", "\n    local worlds = {}\n") .. "\nOUT.W = world('new')\nend").W
    local AZ = W.ZeD.AdminZones
    W.ZeD.AdminCards._F.text = function(_, id) return id == "zname" and "Quay" or "Owner1" end
    local function why(kind, x1, y1, x2, y2) return tostring(AZ._P.addWhy({}, { add = kind, area = { x1 = x1, y1 = y1, x2 = x2, y2 = y2 } })) end
    return { line = why("safe", 100, 100, 100, 103), two = why("safe", 100, 100, 101, 101), back = why("safe", 103, 100, 100, 100),
             three = why("safe", 100, 100, 101, 102), house = why("safe", 100, 100, 110, 112), pvpOne = why("nonpvp", 100, 100, 100, 100), pvpLine = why("nonpvp", 100, 100, 100, 103) }
end, function(new, old)
    local small = "UI_ZeD_Adm_ZoneTooSmall"
    fault("a safe zone one tile wide is refused, as the game's window has it", new, old, "line", "nil", small)
    fault("... two by two", new, old, "two", "nil", small)
    fault("... whichever corner came first", new, old, "back", "nil", small)
    same("a size the game takes", new, old, "three", "nil")
    same("a house", new, old, "house", "nil")
    same("a zone without fighting of one tile", new, old, "pvpOne", small)
    same("... and of a line keeps the game's own sum", new, old, "pvpLine", "nil")
end)

-- ===========================================================================
local partPlant = readFile(ROOT .. CLIENT .. "ZeD_CardWindows.lua") and part or function() end   -- (1.2's file: the stable line has none)
partPlant("PLANT", function(root)
    local s = assert(readFile(ROOT .. "ZeDUI/tools/qa/card_windows_sim.lua"))
    local head, n = s:sub(1, assert(s:find("\n-- NONE\n", 1, true))):gsub('\nlocal Z = "', function() return '\nlocal Z = SIM_ROOT .. "' end, 1)
    assert(n == 1)
    local env = world()
    env.SIM_ROOT = root
    assert(env.loadstring(head .. [==[
do
    freshGame()
    ISFarmingMenu, Perks = { cheat = true }, { Farming = 1 }
    -- the game's own render with the cheat on, in short (ISFarmingInfo.lua), then a mod's row
    function ISFarmingInfo:render()
        local y = 30
        local function row(l, v) self:drawText(l, 13, y); self:drawTextRight(v, 280, y); y = y + 20 end
        local cheat = ISFarmingMenu.cheat
        if cheat then
            row("Farming_Current_growing_phase : ", "3"); row("Farming_Next_growing_phase : ", "in 4 days"); row("hoursElapsed : ", "812")
            row("Farming_Fertilized : ", "No")
        end
        row("Compost : ", "Yes")
        if cheat then row("Farming_Health : ", "88") end
        row("Farming_Water_levels :", "Wet")
        if cheat then row("Farming_Tooltip_PestInfo: ", "Farming_AphidsBane"); self:drawTextRight("Farming_SlugsProof", 280, y); y = y + 20 end
        row("Cursed : ", "No")
    end
    mod(ISFarmingInfo.render, "Farm", "Farm mod")
    local function rows(cheat)
        ISFarmingMenu.cheat = cheat
        local card = newCard()
        CW.frame(card, FARMDEF, { obj = { typeOfSeed = "Cabbages" } }, { getPerkLevel = function() return 0 end })
        draw(card)
        CW.close(card)
        return table.concat(OUT, " / ")
    end
    local a, b = rows(true), rows(false)
    ANSWER = { cheat = a, plain = b }      -- (OUT is that sim's own)
end]==], "@card_windows_sim.lua"))()
    return env.ANSWER
end, function(new, old)
    if old then check("the cheat's lines stood under the mod's name on the old files", (old.cheat or ""):find("Farming_Health", 1, true) ~= nil and old.cheat:find("hoursElapsed", 1, true) ~= nil, old.cheat) end
    check("with the cheat on, the mod's own row alone", new.cheat == "# Farm mod / Cursed = No", new.cheat)
    same("with it off, the same", new, old, "plain", "# Farm mod / Cursed = No")
end)

-- ===========================================================================
part("JOIN", function(root)
    return borrow(root, "community_cards_sim.lua", "\n-- every state ---", [==[
do
    S.present, S.staff, S.admin = true, true, true
    local modals = {}
    ISModalDialog = { new = function(_, x, y, w, h, text, yesno, target, onclick, pn)
        local m = { text = text, yesno = yesno, onclick = onclick, w = 400, h = 300, inUI = false }
        function m.initialise() end
        function m.addToUIManager(self) self.inUI = true end
        function m.getWidth(self) return self.w end
        function m.getHeight(self) return self.h end
        function m.setX(self, v) self.x = v end
        function m.setY(self, v) self.y = v end
        modals[#modals + 1] = m
        return m
    end }
    local function joinFrame(w0)
        local p = newPanel(w0.width, w0.height)
        for _, k in ipairs({ "drawRect", "drawRectBorder", "drawText", "drawTexture", "drawTextureScaled", "drawTextureScaledAspect", "setStencilRect", "clearStencilRect", "getMouseX", "getMouseY", "getAbsoluteX", "getAbsoluteY" }) do w0[k] = p[k] end
        w0.texts, w0.ops = {}, {}
        w0.mx, w0.my = -1, -1
        w0:update()
        w0:prerender()
    end
    M.setView(Q.view({ ask = true }))
    M.joinScreen()
    local w0 = CM.joinWin
    joinFrame(w0); joinFrame(w0)
    OUT.up = CM.joinWin == w0 and #modals == 0
    w0._body = function() error("x") end
    joinFrame(w0)
    OUT.closed = CM.joinWin == nil and w0.done == true and KEYS_ON == true
    OUT.asked = #modals
    OUT.inUI = modals[1] ~= nil and modals[1].inUI and modals[1].yesno == true
    joinFrame(w0)
    OUT.once = #modals <= 1
    -- the window can't be built at all: the clock's own way in (ZeD_Community.lua)
    CM.safeAsk = nil
    while #modals > 0 do table.remove(modals) end
    local winNew = ZeD_JoinWindow.new
    ZeD_JoinWindow.new = function() error("a mod patched the window") end
    M.askAt = 1
    for _ = 1, 3 do for _, fn in ipairs(EVENTS.OnTick.list) do fn() end end
    OUT.built = CM.joinWin ~= nil
    OUT.builtAsked = #modals
    OUT.builtBox = modals[1] ~= nil and modals[1].inUI and modals[1].yesno == true
    ZeD_JoinWindow.new = winNew
    CM.safeAsk = nil
    while #modals > 0 do table.remove(modals) end
    M.askAt = 1
    for _ = 1, 3 do for _, fn in ipairs(EVENTS.OnTick.list) do fn() end end
    OUT.builtFine = CM.joinWin ~= nil and #modals == 0
    if CM.joinWin then CM.joinWin:finish() end

    -- the appeal
    M.setView(Q.view({ appeal = "Write to us\n1.2.3.4:16261|words of another's\nend" }))
    local lines = 0
    for _ in string.gmatch(FILES["ZeD_appeal.txt"] or "", "[^\n]+") do lines = lines + 1 end
    OUT.lines = lines
    OUT.other = tostring(M.kept("1.2.3.4:16261"))
    OUT.own = M.kept(M.serverKey())
    M.setView(Q.view({ appeal = "Write to appeals at the station" }))
    OUT.plain = M.kept(M.serverKey())
    M.setView(Q.view({ appeal = "" }))
    OUT.gone = tostring(M.kept(M.serverKey()))
end]==])
end, function(new, old)
    same("the join screen up and drawn", new, old, "up", true)
    same("a draw that fails closes it", new, old, "closed", true)
    fault("the question after a join screen that could not draw", new, old, "asked", 0, 1)
    check("... is the game's own yes and no box", new.inUI == true)
    check("... asked once", new.once == true)
    same("a join screen that could not be built is not up", new, old, "built", false)
    fault("... the question after it", new, old, "builtAsked", 0, 1)
    check("... is the game's own box too", new.builtBox == true)
    same("one that can be is, with no box", new, old, "builtFine", true)
    fault("an appeal with a line break in it, its lines in the file", new, old, "lines", 3, 1)
    fault("... under another server's address", new, old, "other", "words of another's", "nil")
    check("... its own words on one line", new.own == "Write to us 1.2.3.4:16261|words of another's end", new.own)
    same("an ordinary appeal is kept as it is", new, old, "plain", "Write to appeals at the station")
    same("an empty one takes the server off", new, old, "gone", "nil")
end)

-- ===========================================================================
part("HAIR", function(root)
    local make = borrow(root, SPEED, SPEED_HEAD, speedPiece("\n    local function world(ver, theirs)", "\n    -- what the section shows for an inventory", '\nsection("HAIR"') .. "\nOUT.world = world").world
    local function start(server)
        local W = make("new")
        W.inv[1] = W.item("Base.Scissors", { tag = "scissors" })
        W.inv[2] = W.item("Base.Razor", { tag = "razor" })
        W.inv[3] = W.item("Base.Lipstick", { makeup = "Lipstick" })
        W.env.isClient = function() return server == true end
        W.env.ISTimedActionQueue = { hasActionType = function(_, t) return W.running == t end, clear = function() W.running = nil end, add = noop }
        W.p.getClothingItem_Head, W.p.getPrimaryHandItem = noop, noop
        W.env.ISWorldObjectContextMenu = { equip = noop }
        W.env.ISCutHair, W.env.ISTrimBeard = { new = noop }, { new = noop }
        W.env.ISApplyMakeUp = { new = function(_, _, _, ft) return { type = ft } end }
        W.HB.layout(W.win, 400)
        local st = W.HB.state(W.win)
        function W.frame(ms) W.now = W.now + (ms or 16); W.HB.layout(W.win, 400) end
        -- the button pressed on one frame, the action in the queue on the next
        function W.go(what, action)
            W.HB.setPart(W.win, what)
            local row
            for _, r in ipairs(st.rows) do if r.ok and not r.instant then row = row or r end end
            assert(row, "no row to press in " .. what)
            assert(W.HB.run(W.win, row.key), "not run")
            W.frame()
            W.running = action
            W.frame(); W.frame()
            assert(st.busy, "not busy")
            return row
        end
        return W, st
    end
    local out = {}
    -- stopped
    local W, st = start()
    W.go("hair", "ISCutHair"); W.HB.stop(W.win); W.frame(); W.frame()
    out.hairStop = st.done ~= nil
    out.idle = st.busy == nil
    W, st = start()
    W.go("beard", "ISTrimBeard"); W.HB.stop(W.win); W.frame(); W.frame()
    out.beardStop = st.done ~= nil
    -- knocked off: the queue just empties
    W, st = start()
    W.go("hair", "ISCutHair"); W.running = nil; W.frame(); W.frame()
    out.hairHit = st.done ~= nil
    -- make-up that never went on
    W, st = start()
    W.go("makeup", nil); W.frame(500)
    out.mkNone = st.done ~= nil
    -- done
    W, st = start()
    W.go("hair", "ISCutHair"); W.hair = "Bob"; W.running = nil; W.frame()
    out.hairDone = tostring(st.done)
    W, st = start()
    W.go("beard", "ISTrimBeard"); W.beard = "Goatee"; W.running = nil; W.frame()
    out.beardDone = st.done ~= nil
    W, st = start()
    local row = W.go("makeup", "ISApplyMakeUp")
    W.worn[1] = W.item(row.style); W.running = nil; W.frame()
    out.mkDone = st.done ~= nil
    -- on a server: the new look comes after the action's end
    W, st = start(true)
    W.go("hair", "ISCutHair"); W.running = nil; W.frame(); W.frame(100); W.hair = "Bob"; W.frame()
    out.server = tostring(st.done)
    W, st = start(true)
    W.go("hair", "ISCutHair"); W.running = nil
    for _ = 1, 30 do W.frame(100) end
    out.serverHit = st.done ~= nil
    out.serverIdle = st.busy == nil
    W, st = start(true)
    W.go("hair", "ISCutHair"); W.HB.stop(W.win); W.frame()
    out.serverStop = st.busy == nil and st.done == nil
    -- stopped while the hat comes off: the cut never got to the queue
    W, st = start()
    W.go("hair", nil); W.HB.stop(W.win); W.frame(); W.frame()
    out.hatStop = st.busy ~= nil
    -- not stopped: the wait for the hat is as it was
    W, st = start()
    W.go("hair", nil); W.frame(1000)
    out.hatWait = st.busy ~= nil
    W.running = "ISCutHair"; W.frame(); W.hair = "Bob"; W.running = nil; W.frame()
    out.hatDone = tostring(st.done)
    -- an option from a hair mod that changes the look at once, with nothing in the queue
    W, st = start()
    W.HB.setPart(W.win, "hair")
    local modRow
    for _, r in ipairs(st.rows) do if r.ok and not r.instant then modRow = modRow or r end end
    modRow.run = function() W.hair = "Bob" end
    assert(W.HB.run(W.win, modRow.key), "not run")
    W.frame(); W.frame(3100)
    out.atOnce = tostring(st.done)
    return out
end, function(new, old)
    fault("a cut stopped at once says Done", new, old, "hairStop", true, false)
    fault("a beard stopped", new, old, "beardStop", true, false)
    fault("a cut knocked off by a hit", new, old, "hairHit", true, false)
    fault("make-up that never went on", new, old, "mkNone", true, false)
    same("the button is free again", new, old, "idle", true)
    local word = new.hairDone or ""
    check("a cut that was made says Done", word:find("UI_ZeD_Hair_DoneHair", 1, true) ~= nil and word:lower():find("bob", 1, true) ~= nil, word)
    if old then check("... as it did", old.hairDone == word, old.hairDone) end
    same("a beard that was trimmed", new, old, "beardDone", true)
    same("make-up that went on", new, old, "mkDone", true)
    check("on a server the line waits for the new look and names it", new.server == word, new.server)
    if old then check("... it named the old one", old.server ~= word and old.server ~= "nil", old.server) end
    fault("on a server, a cut that was knocked off", new, old, "serverHit", true, false)
    same("... and the button is free again", new, old, "serverIdle", true)
    check("on a server Stop frees it at once, with no Done", new.serverStop == true)
    fault("Stop while the hat comes off leaves the button busy", new, old, "hatStop", true, false)
    same("the cut is still waited for while the hat comes off", new, old, "hatWait", true)
    check("... and says Done after it", new.hatDone == word, new.hatDone)
    check("a mod's option that changes the look at once says Done", new.atOnce == word, new.atOnce)
    if old then check("... as it did", old.atOnce == word, old.atOnce) end
end)

-- ===========================================================================
part("MAIL", function(root)
    return borrow(root, "community_cards_sim.lua", "\n-- every state ---", [==[
do
    local MC, ML, MS = ZeD.MailCards, ZeD.Mail, ZeD.MailStore
    S.present, S.staff, S.admin, S.cm = true, false, false, true
    nowMs = 1793913240000
    ML.qaHold, ML.qaLink, ML.state = true, true, "on"
    local b = ML.box()
    for _, l in ipairs({ { 2, "Ned" }, { 5, "Rosa" }, { 7, "Ada" } }) do MS.receive(b, { id = l[1], from = l[2], to = "Aretha", subj = "from " .. l[2], text = "Words of " .. l[2], t = 1793900000 }) end
    MS.save(b)
    MS.queue(b, "Ned", "One", "First waiting."); MS.queue(b, "Rosa", "Two", "Second waiting.")
    local P1 = newPanel(480, 800)
    local win = WINS.server
    local function draw() frame("server", P1, 480, 800); frame("server", P1, 480, 800) end
    draw()
    local st = stOf("server")
    local function stop(id) for _, e in ipairs(stops("server")) do if e.id == id then return e end end return nil end
    local function press(id) draw(); local e = assert(stop(id), "no stop " .. id); e.onActivate(win); draw() end
    local function foot(id) for _, r in ipairs(TC.qaState(st).footRects or {}) do if r.b.id == id then return r.b end end return nil end
    local function live(id) return foot(id) ~= nil and not foot(id).disabled end
    -- Back from the card on screen: the stop the controller is sent to, once the list is drawn again
    local function back()
        local n = #FOCUS.soon
        TC.back(win, st)
        draw()
        local s = FOCUS.soon[#FOCUS.soon]
        if #FOCUS.soon == n or not s then return "none" end
        for _, e in ipairs(stops("server")) do if s.pred(e) then return e.id end end
        return "none"
    end
    local function drawnText(s) for _, x in ipairs(P1.texts) do if x.s == s then return true end end return false end
    MC.openInbox(win, st)
    press("tk:ml:inbox:3")
    OUT.letter = st.card.m.from
    OUT.fromHead = drawnText("Ned")
    OUT.backThree = back()
    press("tk:ml:inbox:1"); OUT.backOne = back()
    -- a letter comes while one is read
    press("tk:ml:inbox:2")
    MS.receive(b, { id = 9, from = "Kade", to = "Aretha", subj = "new", text = "x", t = 1793900001 }); MS.save(b)
    OUT.backMoved = back()
    -- the Outbox
    press("tk:ml:outbox:2")
    OUT.nilHead = drawnText("nil")
    OUT.words = drawnText("Second waiting.")
    OUT.myHead = drawnText("Aretha")
    OUT.backOut = back()
    -- deleting the one on screen
    press("tk:ml:inbox:2"); press("tk:mldel"); press("tk:mlyes")
    OUT.deleted = #MS.load(b).inbox == 3 and st.card.kind == "mlinbox"
    -- where the controller goes after a letter that is not in the list any more
    local function backAfter(id, gone)
        press(id)
        local card = st.card
        gone(card.m)
        return back()
    end
    local function drop(folder) return function(m) MS.remove(b, folder, m) end end
    local function sent(m) MS.sent(b, m.cid) end
    OUT.goneOut = backAfter("tk:ml:outbox:2", sent)          -- (it went while it was read)
    OUT.goneOutAll = backAfter("tk:ml:outbox:1", sent)
    local kept = {}
    for i, m in ipairs(MS.load(b).inbox) do kept[i] = m end
    OUT.goneMid = backAfter("tk:ml:inbox:2", drop("inbox"))
    OUT.goneLast = backAfter("tk:ml:inbox:2", drop("inbox"))
    OUT.goneAll = backAfter("tk:ml:inbox:1", drop("inbox"))
    -- the last row the card lists, pushed past it by a new letter
    for i = 1, 50 do MS.receive(b, { id = 100 + i, from = "Row " .. i, to = "Aretha", subj = "s", text = "x", t = 1793900001 }) end
    MS.save(b)
    OUT.pushed = backAfter("tk:ml:inbox:50", function() MS.receive(b, { id = 200, from = "New", to = "Aretha", subj = "s", text = "x", t = 1793900002 }); MS.save(b) end)
    local inbox = MS.load(b).inbox
    while #inbox > 0 do table.remove(inbox) end
    for i, m in ipairs(kept) do inbox[i] = m end
    MS.save(b)
    draw()

    -- Report, twice
    local function report()
        CLIENT = {}
        nowMs = nowMs + 20000
        press("tk:mlrep"); press("tk:mlryes")
        for _, c in ipairs(CLIENT) do if c.c == "t_new" then return c.a.rid end end
        return nil
    end
    press("tk:ml:inbox:1")
    OUT.reportOn = live("mlrep")
    local rid = report()
    OUT.filed = rid ~= nil
    S.routes["ZeDT"]("t_ack", { ok = true, id = 12, rid = rid })
    nowMs = nowMs + 70000
    draw()
    OUT.again = live("mlrep")
    OUT.why = foot("mlrep").why == ZeD.tr("UI_ZeD_Mail_Reported", 12)
    back()
    press("tk:ml:inbox:2")
    OUT.another = live("mlrep")
    -- a report the server would not take can be sent again
    rid = report()
    S.routes["ZeDT"]("t_ack", { ok = false, err = "wait", left = 5, rid = rid })
    draw()
    OUT.refused = live("mlrep")
end]==])
end, function(new, old)
    same("the third row opens the third letter", new, old, "letter", "Ned")
    same("a letter's own From is its header", new, old, "fromHead", true)
    if old then check("Back from the third letter went to another row on the old files", old.backThree == "tk:ml:inbox:2", old.backThree) end
    check("Back goes to the third row", new.backThree == "tk:ml:inbox:3", new.backThree)
    check("... the first", new.backOne == "tk:ml:inbox:1", new.backOne)
    check("... the letter's row after another came in above it", new.backMoved == "tk:ml:inbox:3", new.backMoved)
    fault("Back from an Outbox letter", new, old, "backOut", "none", "tk:ml:outbox:2")
    fault("an Outbox letter headed nil", new, old, "nilHead", true, false)
    check("... it has the player's own name", new.myHead == true)
    same("... and its words", new, old, "words", true)
    same("Delete still deletes the one on screen and goes back", new, old, "deleted", true)
    check("Back after a waiting letter went: the last one left", new.goneOut == "tk:ml:outbox:1", new.goneOut)
    check("... none left: Write a letter", new.goneOutAll == "tk:mlwrite", new.goneOutAll)
    check("Back after a delete: the row now in its place", new.goneMid == "tk:ml:inbox:2", new.goneMid)
    check("... the last row's: the row before it", new.goneLast == "tk:ml:inbox:1", new.goneLast)
    check("... the only one's: Write a letter", new.goneAll == "tk:mlwrite", new.goneAll)
    check("Back from the last row listed, pushed past it by a new letter: the last row", new.pushed == "tk:ml:inbox:50", new.pushed)
    same("Report is there", new, old, "reportOn", true)
    same("... and files a ticket", new, old, "filed", true)
    fault("Report still live on a letter reported before", new, old, "again", true, false)
    check("... it says which ticket", new.why == true)
    same("another letter can be reported", new, old, "another", true)
    same("a report that was turned away can go again", new, old, "refused", true)
end)

-- ===========================================================================
part("STORE", function(root)
    local out = {}
    local disk, refuse = {}, nil
    local env = world()
    env.require = noop
    env.getTimestamp = function() return 1793913240 end
    env.getTimestampMs = function() return 1793913240000 end
    env.ZeD = { logOnce = noop, Compat = {} }
    for _, f in ipairs({ SHARED .. "ZeD_TicketProto.lua", SHARED .. "ZeD_MailProto.lua", CLIENT .. "ZeD_MailStore.lua" }) do env.dofile(root .. f) end
    local MS = env.ZeD.MailStore
    MS.io = {
        reader = function(name)
            local body = disk[name]
            if not body or refuse == name then return nil end
            local at = 1
            return { readLine = function() local e = body:find("\n", at, true); if not e then return nil end local l = body:sub(at, e - 1); at = e + 1; return l end, close = noop }
        end,
        writer = function(name) local p = {}; return { write = function(_, s) p[#p + 1] = s end, close = function() disk[name] = table.concat(p) end } end,
    }
    local one, two = MS.box("10.0.0.5:1", "Ada", "Knox"), MS.box("10.0.0.6:1", "Ada", "Rosewood")
    out.numbers = one.n .. "," .. two.n
    for i = 1, 3 do MS.receive(one, { id = i, from = "Ned", to = "Ada", subj = "s", text = "letter " .. i }) end
    MS.save(one)
    local file = disk[MS.fileOf(1)]
    out.again = MS.box("10.0.0.5:1", "Ada", "Knox") == one
    -- the next start, the list gone; then another server
    disk[MS.INDEX] = nil
    MS.reset()
    local other = MS.box("10.0.0.7:1", "Ada", "Muldraugh")
    out.kept = disk[MS.fileOf(1)] == file
    out.empty = other.n == 2      -- (number 2's file holds no letter: it can be used)
    MS.receive(other, { id = 1, from = "Kade", to = "Ada", text = "hello" }); MS.save(other)
    MS.reset()
    local b = MS.box("10.0.0.7:1", "Ada", "Muldraugh")
    out.reads = #MS.load(b).inbox == 1 and MS.load(b).inbox[1].from == "Kade"
    -- the list there but not opened once
    disk = {}
    MS.reset()
    one = MS.box("10.0.0.5:1", "Ada", "Knox"); MS.receive(one, { id = 1, from = "Ned", to = "Ada", text = "x" }); MS.save(one)
    file = disk[MS.fileOf(1)]
    refuse = MS.INDEX; MS.reset()
    MS.box("10.0.0.8:1", "Ada", "Riverside"); refuse = nil
    out.refused = disk[MS.fileOf(1)] == file
    -- twenty mailboxes with letters and one more: the oldest one's number is used again
    disk = {}
    MS.reset()
    for i = 1, MS.BOXES_MAX do local x = MS.box("s" .. i, "Ada", "S" .. i); MS.receive(x, { id = 1, from = "Ned", to = "Ada", text = "x" }); MS.save(x) end
    local last = MS.boxes()[MS.BOXES_MAX].n
    out.full = MS.box("new", "Ada", "New").n == last
    out.count = #MS.boxes()
    return out
end, function(new, old)
    same("two servers, two numbers", new, old, "numbers", "1,2")
    same("the same server finds its own", new, old, "again", true)
    fault("the list of mailboxes lost: the letters in number 1 are still there", new, old, "kept", false, true)
    check("... the new one takes a number whose file is empty", new.empty == true)
    same("... and reads its own letters after a restart", new, old, "reads", true)
    fault("the list not opened once", new, old, "refused", false, true)
    same("past the twentieth the last one's number is used again", new, old, "full", true)
    same("... and there are twenty", new, old, "count", 20)
end)

-- ===========================================================================
part("FIND", function(root)
    local W = guide(root, "nil")
    W.Z.Settings = W.Z.Settings or {}
    local w = W.env.ZeD_GuideWindow:new(0)
    w:initialise()
    local M = "\1"
    local sec = { id = "s", title = "Living", titleKey = "k", topics = {} }
    w.sections, w.byId, w.flat = { sec }, {}, sec.topics
    local function topic(id, title, text) local t = { id = id, title = title, titleKey = id, text = text, section = sec }; sec.topics[#sec.topics + 1] = t; w.byId[id] = t end
    topic("a", "Moving", "Walk about. <LINE> <LINE> Press " .. M .. "key:Left Shift" .. M .. " to run.")
    topic("b", "Fishing", "A fishing line and a rod. <LINE> Bait helps.")
    topic("c", "Building", "Open the menu " .. M .. "media/ui/Build_On_48.png" .. M .. " and pick. <LINE> <IMAGECENTRE:media/ui/guide.png>")
    topic("d", "Outline", "Nothing <LINE> here " .. M .. "pad:A" .. M)
    w._joyRead = false
    w.sel = "a"
    w:setVisible(true)
    local function find(q)
        w.find = q
        W.frame(w)
        local out = {}
        for _, r in ipairs(w._g.rows) do if w.byId[r.id] then out[#out + 1] = r.id end end
        return table.concat(out)
    end
    return { line = find("line"), fishing = find("Fishing Line"), png = find("png"), media = find("media"), key = find("key:"), pad = find("pad:"), run = find("run"),
             shift = find("left shift"), all = find(""), none = find("zzz"), title = find("build") }
end, function(new, old)
    fault("Find 'line'", new, old, "line", "abcd", "bd")
    fault("Find 'png'", new, old, "png", "c", "")
    fault("Find 'media'", new, old, "media", "c", "")
    fault("Find a key's mark", new, old, "key", "a", "")
    fault("Find a pad's mark", new, old, "pad", "d", "")
    same("Find 'Fishing Line'", new, old, "fishing", "b")
    same("Find a word of the text", new, old, "run", "a")
    same("Find a key by the name on its cap", new, old, "shift", "a")
    same("Find a title", new, old, "title", "c")
    same("nothing typed: every topic", new, old, "all", "abcd")
    same("a word in none", new, old, "none", "")
end)

-- ===========================================================================
-- a rules box that is one sentence (the TV page with no show on the air): no head, no rule under one, no room for them.
-- QA's one test, Dec 24 2026
part("HEAD", function(root)
    local W = guide(root, "nil")
    W.Z.Settings = W.Z.Settings or {}
    local w = W.env.ZeD_GuideWindow:new(0)
    w:initialise()
    local sec = { id = "s", title = "Living", titleKey = "k", topics = {} }
    w.sections, w.byId, w.flat = { sec }, {}, sec.topics
    for _, id in ipairs({ "one", "table" }) do
        local t = { id = id, title = id, titleKey = id, text = "Watch it.", section = sec }
        sec.topics[#sec.topics + 1] = t; w.byId[id] = t
    end
    local R = W.Z.Guide.Rules
    R.one = function() return { { title = "On TV", cols = { "" }, rows = { { "No show." } }, notes = {} } } end
    R.table = function() return { { title = "On TV", cols = { "Day", "Channel" }, rows = { { "Today", "Four" } }, notes = {} } } end
    w._joyRead = false
    w:setVisible(true)
    local function box(id)
        w.sel = id
        W.frame(w)
        for _, it in ipairs(w._g.items) do
            if it.kind == "rules" then
                local row, heads = nil, 0
                for _, c in ipairs(it.cells) do if c.head and c.text ~= "" then heads = heads + 1 elseif not c.head and not row then row = c.y - it.y end end
                return { rule = it.ruleY ~= nil, row = row, heads = heads, h = it.h }
            end
        end
    end
    local a, b = box("one"), box("table")
    return { oneRule = a.rule, oneHeads = a.heads, higher = a.row < b.row, shorter = a.h < b.h, shorterBy = (b.h - a.h) == (b.row - a.row), tableRule = b.rule, tableHeads = b.heads }
end, function(new, old)
    fault("the rule under no head", new, old, "oneRule", true, false)
    fault("the sentence starts under an empty head", new, old, "higher", false, true)
    fault("the box keeps the head's room", new, old, "shorter", false, true)
    check("... the head's room and nothing else", new.shorterBy == true)
    same("no head's words", new, old, "oneHeads", 0)
    same("a table keeps its heads", new, old, "tableHeads", 2)
    same("... and the rule under them", new, old, "tableRule", true)
end)

-- ===========================================================================
part("TICKETS", function(root)
    local out = {}
    -- the game's calls, one at a time (that piece of the file, on its own)
    local env = world()
    env.ZeD = { logOnce = function() env.logged = (env.logged or 0) + 1 end }
    env.now = function() return 1000 end
    local gameCall, answer, waiting = assert(env.loadstring("local busy, fifo = nil, {}\n"
        .. between(readFile(root .. CLIENT .. "ZeD_Tickets.lua"), "local function pump()", "local function readList(")
        .. "\nreturn gameCall, function() busy = nil; pump() end, function() return #fifo end"))()
    local ran = {}
    local function call(s) gameCall({ run = function() if s == "b" then error("the game threw") end ran[#ran + 1] = s end }) end
    call("a"); call("b"); call("c"); call("d")
    out.first = table.concat(ran)
    answer()                     -- (a's reply, on a later frame)
    out.third = table.concat(ran)
    out.waits = waiting()
    answer()
    out.fourth = table.concat(ran)
    out.logged = env.logged
    -- the player filter's list (that piece of the file)
    env = world()
    env.D = { setQ = function(t, k, v) t.q[k] = v end, focusNext = noop, focusId = noop }
    env.tr = function(k) return k end
    env.Tk = { KINDS = { "BUG" }, NONE = "NONE" }
    env.KIND_WORD = { BUG = "bug", NONE = "none" }
    local src = readFile(root .. CLIENT .. "ZeD_TicketCards.lua")
    assert(env.loadstring(between(src, "function D.popupModes(t, key)", "\n--- A list of picks over a card") .. "\n"
        .. between(src, "function D.popupPick(st, t, id)", "\n-- the list, last in the frame")))()
    local D = env.D
    local t = { q = {}, prefix = "adm:tk:", authors = { "ALL", "Ada", "MORE", "all" } }
    -- opened on one frame, the last row of that name pressed on a later one; then the filter, and the row shown as chosen
    local function pick(key, label)
        D.openPopup({}, t, key)
        local id
        for _, m in ipairs(t.popup.modes) do if m.label == label then id = m.id end end
        D.popupPick({}, t, id)
        local active, shown = D.popupActive(t, key), "?"
        for _, m in ipairs(D.popupModes(t, key)) do if m.id == active then shown = m.label; break end end
        return tostring(t.q[key]) .. "/" .. shown
    end
    out.ALL = pick("who", "ALL"); t.q = {}
    out.MORE = pick("who", "MORE"); t.q = {}
    out.Ada = pick("who", "Ada")
    out.lower = pick("who", "all")
    out.any = pick("who", "UI_ZeD_Tk_AnyPlayer")
    out.kind = pick("kind", "bug")
    out.kindAny = pick("kind", "UI_ZeD_Tk_AnyKind")
    out.mine = pick("mine", "UI_ZeD_Tk_NotTaken")
    -- the row under a long list still picks nothing
    D.openPopup({}, t, "who"); D.popupPick({}, t, "MORE")
    out.moreRow = tostring(t.q.who)
    return out
end, function(new, old)
    same("one call at a time", new, old, "first", "a")
    fault("the call behind one that throws", new, old, "third", "a", "ac")
    check("the one after it waits its turn", new.waits == 1, new.waits)
    check("... and goes", new.fourth == "acd", new.fourth)
    same("the throw is in the log once", new, old, "logged", 1)
    fault("a player named ALL", new, old, "ALL", "nil/UI_ZeD_Tk_AnyPlayer", "ALL/ALL")
    fault("a player named MORE", new, old, "MORE", "nil/UI_ZeD_Tk_AnyPlayer", "MORE/MORE")
    same("any other player", new, old, "Ada", "Ada/Ada")
    same("a player named all", new, old, "lower", "all/all")
    same("Any player clears it", new, old, "any", "nil/UI_ZeD_Tk_AnyPlayer")
    same("the kinds as before", new, old, "kind", "BUG/bug")
    same("... any kind", new, old, "kindAny", "nil/UI_ZeD_Tk_AnyKind")
    same("... whose", new, old, "mine", "NOBODY/UI_ZeD_Tk_NotTaken")
    same("the row that says there are more picks nothing", new, old, "moreRow", "nil")
end)

-- ===========================================================================
part("OPTIONS", function(root)
    local SELF = "C:/x/42/media/lua/shared/ZeD/ModOptionsOwners.lua"
    local function run(lib, server)
        local env = world()
        env.isServer = function() return server == true end
        local ids = { "\\ModA", "ModB" }
        local dirs = { ["\\ModA"] = lib .. "steamapps\\workshop\\content\\108600\\111\\mods\\ModA", ["ModB"] = lib .. "steamapps/workshop/content/108600/222/mods/ModB" }
        env.getActivatedMods = function() return { size = function() return #ids end, get = function(_, i) return ids[i + 1] end } end
        env.getModInfoByID = function(id) local d = dirs[id]; return { getDir = function() return d end, getVersionDir = function() return d .. "/42" end, getCommonDir = function() return d .. "/common" end } end
        local stack = {}
        env.getCurrentCoroutine = function() return {} end
        env.getCallframeTop = function() return #stack end
        env.getCoroutineCallframeStack = function(_, i) return stack[i + 1] end
        env.getFilenameOfCallframe = function(cf) return cf end
        env.dofile(root .. SHARED .. "ModOptionsOwners.lua")
        if server then return env end
        local O = env.ZeD.ModOptionsOwners
        -- the game's own file sets its table, then each mod makes its options (the stack from the outermost caller in)
        env.PZAPI.ModOptions = { Data = {} }
        env.PZAPI.ModOptions.create = function(self, id) local o = { modOptionsID = id }; self.Data[#self.Data + 1] = o; return o end
        local function make(id, ...) stack = { ... }; stack[#stack + 1] = SELF; env.PZAPI.ModOptions:create(id) end
        local game = lib .. "steamapps/common/ProjectZomboid/media/lua/"
        make("optA", game .. "client/x.lua", dirs["\\ModA"] .. "/42/media/lua/client/a.lua")
        make("optB", dirs["ModB"] .. "/42/media/lua/client/b.lua")
        make("optC", dirs["ModB"] .. "/42/media/lua/client/mods/helper/c.lua")
        make("optD", dirs["ModB"] .. "/42/media/lua/client/b.lua", game .. "shared/y.lua")
        make("optE", game .. "client/z.lua")
        local said = {}
        for _, k in ipairs({ "A", "B", "C", "D", "E" }) do said[#said + 1] = tostring(O.ownerOf("opt" .. k)) end
        return table.concat(said, " "), #O.forMod("ModB") .. "," .. #O.forMod("\\ModA")
    end
    local out = {}
    out.usual, out.usualFor = run("C:\\Program Files (x86)\\Steam\\")
    out.odd, out.oddFor = run("D:\\mods\\Steam\\")
    out.server = rawget(run("/srv/", true), "PZAPI") == nil
    local e2 = world()
    e2.dofile(root .. SHARED .. "ModOptionsOwners.lua")      -- (outside the game, with no isServer at all)
    out.watch = rawget(e2, "PZAPI") ~= nil
    return out
end, function(new, old)
    same("each mod its own options, as installed usually", new, old, "usual", "\\ModA ModB ModB ModB nil")
    same("... and in the Mods screen", new, old, "usualFor", "3,1")
    fault("the game in a folder called mods, the owners", new, old, "odd", "ModB ModB ModB ModB ModB", "\\ModA ModB ModB ModB nil")
    fault("... in the Mods screen", new, old, "oddFor", "5,0", "3,1")
    fault("a server has no PZAPI, as in the plain game", new, old, "server", false, true)
    same("a client still has it watched", new, old, "watch", true)
end)

print("faults_guide_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
