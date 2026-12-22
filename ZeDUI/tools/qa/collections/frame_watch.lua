-- ZeDUI/tools/qa/collections/frame_watch.lua  (Dec 22 2026, Build): the drop catcher. Hermit: "I don't want to see drops
-- like I see now, 120 -> 27-56 -> 120. Catch drops over 30 frames."
-- whole_run.py --watch puts this first in the run's list of mods (WholeQuiet, media/lua/shared), so it is loaded before the
-- game's client files, ZeD-GUI and every other mod. It works beside any script: a look, QA's release test, a whole
-- collection. It takes no pictures. It writes a line for
--   DROP  every second in which the game drew FLOOR frames or fewer (the readout's own way of counting)
--   LONG  every frame of 34 ms and over (four frames' time at 120)
-- and says what ran in it:
--   each event handler, by file and line ("OnTick ZeD_Belt:212"), every mod's and the game's own
--   each window's and panel's own update, prerender, render and mouse functions ("char/_contentPanel.prerender")
--   the frame cut at the game's events: what is left over is the game's own Java
--   squares loaded, pictures taken (a picture at 4K stops the game for about a second: not a player's drop)
--   the last thing the test script said (at "...")
-- and every ten seconds a BEAT line (frames, the slowest, the interface's redraws, memory), so quiet time is counted too.
-- FW.scene(name) (look_drops.lua calls it for each of its scenes) adds up every frame, slow or not, till the next call:
--   ACCT <scene> | frames, redraws | ms a frame by the game's own cuts, in a redraw frame and in the frames between |
--        ms a redraw or a frame of each panel and handler. The clock is in whole ms; some hundred frames even it out.
-- (whole_run.py --watch named: ZeD's functions timed as well, once the game is up. Slower, but it names what is inside.)
-- Read with drops.py <the run's folder>.
if ZEDQA_FW then return end
local FW = { floor = ZEDQA_FW_FLOOR or 90, long = 34 }
ZEDQA_FW = FW
local now, flr = getTimestampMs, math.floor
local p0 = print
local function say(s) p0("ZEDQA fw " .. s) end

-- ------------------------------------------------------------------ the last thing a script said
local at, atT = "start", now()
print = function(...)
    local s = ...
    if type(s) == "string" and s:sub(1, 6) == "ZEDQA " and s:sub(7, 9) ~= "fw " then at, atT = s, now() end
    return p0(...)
end
local function label()      -- (never the words the runner looks for)
    local s = at:sub(7, 126):gsub("DONE", "done"):gsub("FAIL", "fail"):gsub("ERR", "err"):gsub("|", "/")
    return s .. " +" .. (now() - atT)
end

-- ------------------------------------------------------------------ what ran: name -> ms, in the frame and in the second
local cur, curAny, sec = {}, false, {}
local AC = nil      -- (the scene's account, FW.scene)
local function add(k, d)
    cur[k] = (cur[k] or 0) + d
    curAny = true
    if AC then AC.of[k] = (AC.of[k] or 0) + d end
end
local function top(t, min, most)
    local l = {}
    for k, v in pairs(t) do if v >= min then l[#l + 1] = { k, v } end end
    table.sort(l, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
    local o = {}
    for i = 1, math.min(most, #l) do o[i] = l[i][1] .. " " .. l[i][2] end
    return table.concat(o, ", ")
end

-- the scene's account: what a frame is made of, slow or not
local function acctFrame(from, to, redraw, marks, mn)
    local ph, prev, pn = redraw and AC.redraw or AC.between, from, "frame"
    ph.n = ph.n + 1
    for i = 1, mn, 2 do
        local k = pn .. ">" .. marks[i]
        ph.of[k] = (ph.of[k] or 0) + marks[i + 1] - prev
        prev, pn = marks[i + 1], marks[i]
    end
    local k = pn .. ">end"
    ph.of[k] = (ph.of[k] or 0) + to - prev
    ph.sum = ph.sum + to - from
end
local function per(t, n, min, most)
    local l = {}
    for k, v in pairs(t) do if v / n >= min then l[#l + 1] = { k, v / n } end end
    table.sort(l, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
    local o = {}
    for i = 1, math.min(most, #l) do o[i] = l[i][1] .. " " .. string.format("%.2f", l[i][2]) end
    return table.concat(o, ", ")
end
function FW.scene(name)
    local a = AC
    AC = nil
    if a and a.redraw.n + a.between.n > 30 then
        local nr, nb = math.max(1, a.redraw.n), math.max(1, a.between.n)
        say("ACCT " .. a.name .. " | " .. a.redraw.n .. " redraw frames of " .. string.format("%.2f", a.redraw.sum / nr) .. " ms: " .. per(a.redraw.of, nr, 0.05, 8)
            .. " | " .. a.between.n .. " between of " .. string.format("%.2f", a.between.sum / nb) .. " ms: " .. per(a.between.of, nb, 0.05, 8))
        say("ACCT2 " .. a.name .. " | ms a redraw: " .. per(a.of, nr, 0.03, 30))
    end
    if name then AC = { name = name, of = {}, redraw = { n = 0, sum = 0, of = {} }, between = { n = 0, sum = 0, of = {} } } end
end

-- ------------------------------------------------------------------ every event handler, from here on
local function where(f)
    local ok, a, b = pcall(function() return getFilenameOfClosure(f), getFirstLineOfClosure(f) end)
    if not ok or not a then return "?" end
    a = tostring(a):gsub("\\", "/")
    return (a:match("([^/]+)%.lua$") or a:sub(-24)) .. ":" .. tostring(b and flr(b) or "?")
end
local SKIP = { LoadGridsquare = true, ReuseGridsquare = true, LoadChunk = true }      -- (thousands a frame while the map loads: counted, not timed)
local raw = {}
local function wrapEvent(n, e)
    local add1, rem1 = e.Add, e.Remove
    if not add1 or raw[n] then return end
    raw[n] = add1
    if SKIP[n] then return end
    local of = {}
    e.Add = function(f)
        if type(f) ~= "function" then return add1(f) end
        local key = n .. " " .. where(f)
        local w = function(a, b, c, d, g, h, i, j)
            local t = now()
            f(a, b, c, d, g, h, i, j)
            t = now() - t
            if t > 0 then add(key, t) end
        end
        of[f] = w
        add1(w)
    end
    e.Remove = function(f)
        local w = f ~= nil and of[f] or nil
        if w then of[f] = nil; rem1(w) else rem1(f) end
    end
end
for n, e in pairs(Events) do if type(e) == "table" then wrapEvent(n, e) end end

-- ------------------------------------------------------------------ the frame, cut at the game's events
local marks, mn = {}, 0
for _, n in ipairs({ "OnTick", "OnPlayerUpdate", "OnTickEvenPaused", "OnPostRender", "OnPreUIDraw", "OnPostUIDraw" }) do
    if raw[n] then raw[n](function() if mn < 80 then marks[mn + 1], marks[mn + 2] = n, now(); mn = mn + 2 end end) end
end
local squares, pics, uiN = 0, 0, 0
local drew = false      -- (the interface was redrawn in this frame)
if raw.LoadGridsquare then raw.LoadGridsquare(function() squares = squares + 1 end) end
-- (the interface's own draw, which the rest of the PC disturbs less than the frame: FW.uiReset() starts a count,
-- FW.uiN redraws, FW.uiSum ms, FW.uiMax the slowest)
local uiT = nil
function FW.uiReset() FW.uiN, FW.uiSum, FW.uiMax = 0, 0, 0 end
FW.uiReset()
if raw.OnPreUIDraw then raw.OnPreUIDraw(function() uiT = now() end) end
if raw.OnPostUIDraw then raw.OnPostUIDraw(function()
    uiN = uiN + 1
    drew = true
    if uiT then
        local d = now() - uiT
        uiT = nil
        FW.uiN, FW.uiSum = FW.uiN + 1, FW.uiSum + d
        if d > FW.uiMax then FW.uiMax = d end
    end
end) end
pcall(function()        -- a picture taken from Lua
    local idx = __classmetatables[Core.class].__index
    for _, k in ipairs({ "TakeFullScreenshot", "TakeScreenshot" }) do
        local f = idx[k]
        if f then idx[k] = function(...) pics = pics + 1; return f(...) end end
    end
end)

-- ------------------------------------------------------------------ every window and panel's own functions
local FNS = { "update", "prerender", "render", "onMouseDown", "onMouseUp", "onMouseUpOutside", "onMouseDownOutside", "onRightMouseDown",
    "onRightMouseUp", "onMouseMove", "onMouseMoveOutside", "onMouseWheel" }
local seen, elN = {}, 0
local ORIG = {}             -- each timed function's own (below)
local function done(key, t, ...)
    t = now() - t
    if t > 0 then add(key, t) end
    return ...
end
local function typeName(t)
    for _, k in ipairs({ "Type", "name", "title" }) do
        local v = t[k]
        if type(v) == "string" and v ~= "" and v ~= "ISUIElement" and v ~= "ISPanel" and v ~= "ISButton" then return v end
    end
    return tostring(t.Type or "?")
end
local function keyIn(parent, el)
    for k, v in pairs(parent) do
        if v == el and type(k) == "string" and k ~= "parent" and k ~= "_zedOwner" then return k end
    end
end
local function wrapEl(el, path, depth)
    if type(el) ~= "table" or depth > 6 then return end
    if not seen[el] then
        if elN > 4000 then return end
        seen[el] = path
        elN = elN + 1
        for _, k in ipairs(FNS) do
            local f = el[k]
            if type(f) == "function" then
                local key = path .. "." .. k
                local w = function(...) return done(key, now(), f(...)) end
                ORIG[w] = f
                el[k] = w
            end
        end
    end
    path = seen[el]
    if type(el.children) == "table" then
        for _, c in pairs(el.children) do
            if type(c) == "table" and not seen[c] then wrapEl(c, path .. "/" .. (keyIn(el, c) or typeName(c)), depth + 1)
            elseif seen[c] then wrapEl(c, path, depth + 1) end
        end
    end
end
local uiSize, uiAt = -1, 0
local function lookUI(t)
    local l = UIManager.getUI()
    local n = l:size()
    if n == uiSize and t - uiAt < 1500 then return end
    uiSize, uiAt = n, t
    local t0 = now()
    for i = 0, n - 1 do
        local ok, el = pcall(function() return l:get(i):getTable() end)
        if ok and type(el) == "table" then
            local nm = el == ZEDQA_FW_CW and "char" or el == ZEDQA_FW_WW and "world" or typeName(el)
            wrapEl(el, nm, 0)
        end
    end
    local d = now() - t0
    if d > 0 then add("(the watch looking for windows)", d) end
end

-- ZeD asks whose file a window's function was written in, to carry what other mods hang on the game's windows: a timed one
-- is still its own mod's, not this watch's (the first watched release test had the game's own pages as five more tabs)
local function ownFiles()
    local SA = ZeD and ZeD.StepAside
    if not (SA and SA.ownerOfFn) or SA._fwOwn then return end
    local own = SA.ownerOfFn
    SA._fwOwn = true
    SA.ownerOfFn = function(fn, mods) return own(ORIG[fn] or fn, mods) end
end
if raw.OnGameBoot then raw.OnGameBoot(ownFiles) end
if raw.OnMainMenuEnter then raw.OnMainMenuEnter(ownFiles) end
if raw.OnCreatePlayer then raw.OnCreatePlayer(ownFiles) end

-- ------------------------------------------------------------------ (named) ZeD's own functions
local function named()
    if not ZeD then return end
    local n = 0
    local function timed(t, k, key)
        local f = rawget(t, k)
        if type(f) ~= "function" then return end
        t[k] = function(...) return done(key, now(), f(...)) end
        n = n + 1
    end
    local OUT = { new = true, derive = true, getWindow = true, isOpen = true }
    local was = {}
    local function each(tbl, nm)
        if type(tbl) ~= "table" or was[tbl] then return end
        was[tbl] = true
        local l = {}
        for k, v in pairs(tbl) do if type(k) == "string" and type(v) == "function" and not OUT[k] then l[#l + 1] = k end end
        for _, k in ipairs(l) do timed(tbl, k, "fn " .. nm .. "." .. k) end
    end
    local mods = {}
    for k, v in pairs(ZeD) do if type(k) == "string" and type(v) == "table" and k ~= "T" and k ~= "RefreshWatch" then mods[#mods + 1] = k end end
    for _, k in ipairs(mods) do each(ZeD[k], k) end
    if ZeD.Input then each(ZeD.Input.Focus, "Focus"); each(ZeD.Input.Detector, "Detector") end
    if ZeD.ContextMenu then each(ZeD.ContextMenu.Registry, "Registry") end
    for _, k in ipairs({ "ZeD_CharacterWindow", "ZeD_WorldWindow", "ZeD_Window", "ZeD_Panel", "ZeD_ItemCard", "ZeD_ContextList", "ZeD_BeltHUD",
        "ZeD_BodyFigure", "ZeD_WindowOverlay" }) do
        each(_G[k], k:sub(5))
    end
    -- (a belt box, button or tab icon with someone's function over its draw stays off tape: these are the draws themselves)
    local B, TP = ZeD.Belt, ZeD.TabPx
    if B and ZeD_BeltHUD then B._box0, B._button0 = ZeD_BeltHUD._drawBox, ZeD_BeltHUD._drawButton end
    if TP then TP._icon0, TP._panel0 = TP.drawIcon, TP.drawLitPanel end
    say("NAMED " .. n .. " of ZeD's functions timed")
end

-- ------------------------------------------------------------------ the frame and the second
local last, F = nil, { n = 0, t0 = now(), worst = 0, longs = {} }
local B = { t0 = now(), n = 0, worst = 0, drops = 0, secs = 0, ui = 0, low = 9999, made = 0 }
local T0, memLast, inGame, ticks = now(), nil, false, 0
say(string.format("T0 %d%06d", flr(T0 / 1000000), T0 % 1000000))
local function mem()
    local ok, used = pcall(collectgarbage, "count")
    return (ok and type(used) == "number") and used / 1024 or nil
end
local function parts(from, to)
    local o, prev, pn = {}, from, "frame"
    for i = 1, mn, 2 do
        local g = marks[i + 1] - prev
        if g >= 4 then o[#o + 1] = pn .. ">" .. marks[i] .. " " .. g end
        prev, pn = marks[i + 1], marks[i]
    end
    if to - prev >= 4 then o[#o + 1] = pn .. ">end " .. (to - prev) end
    return table.concat(o, ", ")
end
local function frame()
    local t = now()
    if last == nil then last, F.t0, B.t0, mn = t, t, t, 0; return end
    local d = t - last
    F.n, B.n = F.n + 1, B.n + 1
    if d > F.worst then F.worst = d end
    if AC then acctFrame(last, t, drew, marks, mn) end
    drew = false
    local m = mem()
    if m and memLast and m > memLast then B.made = B.made + (m - memLast) end
    if d >= 16 then
        local s = d .. " ms (" .. parts(last, t) .. (squares > 0 and ("; squares " .. squares) or "") .. (pics > 0 and "; picture" or "")
            .. ((m and memLast and m - memLast < -40) and ("; memory cleared " .. flr(memLast - m) .. " MB") or "") .. ") " .. top(cur, 2, 8)
        if #F.longs < 40 then F.longs[#F.longs + 1] = { d, s } end
        if d >= FW.long then say("LONG T+" .. (t - T0) .. " | " .. s .. " | at " .. label()) end
    end
    if curAny then
        for k, v in pairs(cur) do sec[k] = (sec[k] or 0) + v end
        cur, curAny = {}, false
    end
    F.squares = (F.squares or 0) + squares
    F.pics = (F.pics or 0) + pics
    squares, pics = 0, 0
    local span = t - F.t0
    if span >= 1000 then
        local fps = flr(F.n * 1000 / span + 0.5)
        B.secs = B.secs + 1
        if fps < B.low then B.low = fps end
        if fps <= FW.floor then
            B.drops = B.drops + 1
            table.sort(F.longs, function(a, b) return a[1] > b[1] end)
            local l = {}
            for i = 1, math.min(3, #F.longs) do l[i] = F.longs[i][2] end
            say("DROP T+" .. (t - T0) .. " | fps " .. fps .. " | slowest " .. F.worst .. " | redraws " .. flr(uiN * 1000 / span + 0.5)
                .. " | pictures " .. F.pics .. " | squares " .. F.squares .. " | frames of 16 ms and over: " .. #F.longs .. " | second: " .. top(sec, 8, 12)
                .. " | worst: " .. table.concat(l, " ## ") .. " | at " .. label())
        end
        if F.worst > B.worst then B.worst = F.worst end
        B.ui = B.ui + uiN
        F = { n = 0, t0 = t, worst = 0, longs = {} }
        sec, uiN = {}, 0
        if B.secs >= 10 then
            local bs = t - B.t0
            say("BEAT T+" .. (t - T0) .. " | " .. B.secs .. " s | fps " .. flr(B.n * 1000 / bs + 0.5) .. " | lowest second " .. B.low .. " | drops " .. B.drops
                .. " | slowest " .. B.worst .. " | redraws " .. flr(B.ui * 1000 / bs + 0.5) .. " | mem " .. (m and flr(m) or "?") .. " MB, makes " .. flr(B.made * 1000 / bs) .. " MB a second")
            B = { t0 = t, n = 0, worst = 0, drops = 0, secs = 0, ui = 0, low = 9999, made = 0 }
        end
    end
    mn, memLast = 0, m
    if inGame then
        ticks = ticks + 1
        if ticks > 30 then
            if ZeD_CharacterWindow and ZeD_CharacterWindow.getWindow then pcall(function() ZEDQA_FW_CW = ZeD_CharacterWindow.getWindow(); ZEDQA_FW_WW = ZeD_WorldWindow.getWindow() end) end
            lookUI(now())
        end
        if ticks == 90 and ZEDQA_FW_NAMED then named() end
    end
    last = now()        -- (the watch's own lines are not the game's time)
end
if raw.OnRenderTick then raw.OnRenderTick(frame) end
if raw.OnGameStart then raw.OnGameStart(function() inGame = true; last = nil; say("the game starts T+" .. (now() - T0)) end) end
say("on, floor " .. FW.floor)
