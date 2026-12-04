-- ZeDUI/tools/qa/lifestyle_folder.lua  (Dec 3 2026, QA; tag lsf): AT THE MAIN MENU with ZeD and Lifestyle: Hobbies.
-- Build 81ec558f8, punch 284 piece 5 (Hermit, Dec 3: "one icon and a folder that opens up to all 4"):
--   1. the mod's four bubbles hidden on the desk; a Lifestyle icon in the desktop's left column after In Memoriam;
--      the ZeD menu lists Lifestyle with the apps
--   2. it opens "Lifestyle: Hobbies", 4 items: the four bubbles in a row, a picture box, Close in the band
--   3. the pointer on one: its slideshow in the box and its music (Music and Disco loop one song, Home and Art play
--      pieces), the menu music silenced; off it (onto Close): stopped, the menu music back; the help line the mod's
--   4. Art clicked 12 times (the mod counts from 0, past 10): its picture turns into the mod's secret one
--   5. Disco clicked: the mod's disco ball thrown out of the folder, falls and rests at the screen's foot, draws over
--      the desk; grabbed and thrown with the mouse; Disco again kicks it up; the ball itself hovered plays the mod's
--      own slideshow
--   6. leaving the window (Escape, Close, another view) stops the music
--   7. the pad: it starts on Music and plays it; Disco's prompt reads Throw; onto Close stops; B closes
--   8. Lite: no Lifestyle icon, the mod's bubbles over the desk's main view (put back after)
-- The real cursor through release_check_mouse.ps1 (move, left, down, up, keydown, keyup), started by the caller.
-- Run by zedqa_menu_mods_run.ps1 with lifestyle_zed_mods.txt. Pictures lsfz_NN_<what>.png. grep "ZEDQA lsf".
local TAG = "lsf"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, n = 0, helps = {} }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
-- a music check: only where the game reports music from playMusic at the menu at all (the step 1 probe)
local function mcheck(ok, what, detail)
    if S.probe then return check(ok, what, detail) end
    say("NOT CHECKED " .. what .. " | the game reports no music from playMusic here (step 1 probe); " .. tostring(detail))
end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("lsfz_%02d_%s", S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
local MM = ZeD and ZeD.MainMenu
local LM = ZeD and ZeD.ModSupport and ZeD.ModSupport.LifestyleMenu
local KS = { "music", "disco", "home", "art" }
local function ms() return MainScreen and MainScreen.instance end
local function sm() return getSoundManager() end
local function win() return MM and MM.root and MM.root.lifestyleWin end
local function playing() return LM and LM.P and LM.P.k or nil end
local function vol() local v = nil; pcall(function() v = sm():getMusicVolume() end); return v end
local function musicName() local n = nil; pcall(function() if sm():isPlayingMusic() then n = sm():getCurrentMusicName() end end); return n end
local function order(e)
    local i = -1
    pcall(function() i = ms().javaObject:getControls():indexOf(e.javaObject) end)
    return i
end
local function seen(e)
    local ok = false
    pcall(function() ok = e:isReallyVisible() end)
    return ok
end
local function rect(e)
    local d = "?"
    pcall(function() d = string.format("%d,%d %dx%d", e:getAbsoluteX(), e:getAbsoluteY(), e:getWidth(), e:getHeight()) end)
    return d
end
local function errTotal()
    local n = 0
    pcall(function()
        for _, c in pairs(ZeD.ErrorBox.errorsBySource()) do n = n + (tonumber(c) or (type(c) == "table" and #c) or 0) end
    end)
    return n
end
local function bubblesShown()
    local t = {}
    local m = ms()
    for _, k in ipairs(KS) do
        local b = m and m["bubble_" .. k]
        if b and seen(b) then t[#t + 1] = k end
    end
    return t
end
local function texName(t) local n = "nil"; pcall(function() n = t and t:getName() or "nil" end); return n end

-- the help line, watched for the run
local realHelpSet = ZeD and ZeD.Help and ZeD.Help.set
local function watchHelp(on)
    if not realHelpSet then return end
    if on then
        ZeD.Help.set = function(panel, text)
            if text and text ~= "" then
                S.helps[#S.helps + 1] = tostring(text)
                if #S.helps > 40 then table.remove(S.helps, 1) end
            end
            return realHelpSet(panel, text)
        end
    else
        ZeD.Help.set = realHelpSet
    end
end
local function helpHas(words)
    for i = #S.helps, 1, -1 do if S.helps[i]:find(words, 1, true) then return true, S.helps[i] end end
    return false, S.helps[#S.helps] or "(none)"
end

-- where things are (screen pixels)
local function cellXY(k)
    local w = win()
    local c = w and w._cellAt and w._cellAt[k]
    if not c then return nil end
    return w:getAbsoluteX() + c.x + math.floor(c.w / 2), w:getAbsoluteY() + c.y + math.floor(c.h / 2)
end
local function closeXY()
    local w = win()
    for _, h in ipairs(w and w._hits or {}) do
        if tostring(h.id):find("close", 1, true) and not tostring(h.id):find("ls:", 1, true) then
            return h.x + math.floor(h.w / 2), h.y + math.floor(h.h / 2), h.id
        end
    end
    return nil
end
local function iconCell(id)
    local ic = MM and MM.root and MM.root.icons
    for _, c in ipairs(ic and ic._cells or {}) do if c.item and c.item.id == id then return c end end
    return nil
end
local function ball() local m = ms(); return m and m.bubble_disco end
local function ballXY() local b = ball(); return b:getAbsoluteX() + math.floor(b:getWidth() / 2), b:getAbsoluteY() + math.floor(b:getHeight() / 2) end

-- ---- the real cursor (release_check_mouse.ps1)
local function mouseReq(kind, x, y)
    pcall(function() local fw = getFileWriter("zedqa_click_done.txt", true, false); fw:write(""); fw:close() end)
    pcall(function() local f = getFileWriter("zedqa_click.txt", true, false); f:write(kind .. " " .. math.floor(x) .. " " .. math.floor(y)); f:close() end)
end
local function mouseDone()
    local r = getFileReader("zedqa_click_done.txt", false)
    local l = r and r:readLine()
    if r then r:close() end
    return l ~= nil and l:find("done", 1, true) ~= nil
end

-- ---- the queue: step(ms, fn) runs fn ms after the step before; "wait" runs it again next tick
local Q, qi, tNext = {}, 0, nil
local function step(msec, fn) Q[#Q + 1] = { ms = msec, fn = fn } end
local MOUSE = true
local function waitMouse()
    if mouseDone() then return nil end
    if getTimestampMs() - S.t < 8000 then return "wait" end
    MOUSE = false
    say("the real cursor never answered (no release_check_mouse.ps1): the cursor steps are skipped")
    return nil
end
-- a cursor request and its wait, as two steps
local function cursor(msec, kind, where)
    step(msec, function()
        if not (MOUSE and S.ok) then return end
        local x, y = where()
        if not x then say("cursor " .. kind .. ": nowhere to go"); return end
        S.t = getTimestampMs()
        mouseReq(kind, x, y)
    end)
    step(0, function() if MOUSE and S.ok and S.t then return waitMouse() end end)
end

-- ============================================================================
-- 1. the desk
-- ============================================================================
step(6000, function()
    S.ok = MM ~= nil and LM ~= nil and ms() ~= nil and MM.root ~= nil
    check(S.ok, "the main menu with ZeD's desk and the Lifestyle folder's code", "desk " .. tostring(MM and MM.root ~= nil) .. ", folder code " .. tostring(LM ~= nil))
    if not S.ok then return end
    S.err0 = errTotal()
    -- (this machine's music volume is 0: the run sets 0.7 so the music checks mean something, and puts it back)
    S.volOrig = vol()
    pcall(function() sm():setMusicVolume(0.7) end)
    S.vol0 = vol()
    watchHelp(true)
    say("1. music volume " .. tostring(S.volOrig) .. ", set to " .. tostring(S.vol0) .. " for the run; music " .. tostring(musicName()) .. ", view " .. tostring(MM.view))
    local shown = bubblesShown()
    check(#shown == 0, "1. the mod's four bubbles do not show on the desk", #shown == 0 and "none showing" or table.concat(shown, ", "))
    local ids, mi, li = {}, nil, nil
    for i, it in ipairs(MM.leftItems()) do
        ids[#ids + 1] = tostring(it.id)
        if it.id == "memoriam" then mi = i end
        if it.id == "lifestyle" then li = i end
    end
    check(li ~= nil and mi ~= nil and li == mi + 1, "1. the Lifestyle icon is in the left column, after In Memoriam", table.concat(ids, ", "))
    local c = iconCell("lifestyle")
    check(c ~= nil and c.x >= 0 and c.y >= 0 and c.x + c.w <= sw and c.y + c.h <= sh, "1. its icon is on the screen",
        c and string.format("%d,%d %dx%d", c.x, c.y, c.w, c.h) or "no cell")
    local menu = {}
    pcall(function()
        for _, it in ipairs(MM.menuItems("zed") or {}) do menu[#menu + 1] = tostring(it.id or it.label or it.text) end
    end)
    check(table.concat(menu, ","):lower():find("lifestyle", 1, true) ~= nil, "1. the ZeD menu lists Lifestyle", table.concat(menu, ", "))
    -- does the game's playMusic play at the main menu at all? (the mod's own way, the volume up)
    pcall(function() sm():playMusic("slow4LOOP") end)
end)
step(1500, function()
    if not S.ok then return end
    local p, n = false, nil
    pcall(function() p = sm():isPlayingMusic(); n = sm():getCurrentMusicName() end)
    S.probe = p == true
    say("1. probe: playMusic(slow4LOOP) at volume " .. tostring(vol()) .. ": playing " .. tostring(p) .. ", name " .. tostring(n) .. "; the sound manager " .. tostring(sm()))
    pcall(function() sm():stopMusic("slow4LOOP") end)
    pcall(function() MM.showView("desktop") end)
end)
step(1500, function() if S.ok then shot("desk") end end)

-- ============================================================================
-- 2. the icon opens the folder
-- ============================================================================
cursor(300, "left", function() local c = iconCell("lifestyle"); if c then return c.x + math.floor(c.w / 2), c.y + math.floor(c.h / 2) end end)
cursor(0, "left", function() local c = iconCell("lifestyle"); if c then return c.x + math.floor(c.w / 2), c.y + math.floor(c.h / 2) end end)
step(1200, function()
    if not S.ok then return end
    local ic = MM.root.icons
    S.byClicks = MM.view == "lifestyle"
    say("2. two real clicks on the icon: view " .. tostring(MM.view) .. ", selected " .. tostring(ic and ic.focusId))
    if MM.view ~= "lifestyle" then pcall(function() ic:open("lifestyle") end) end
end)
step(1200, function()
    if not S.ok then return end
    local w = win()
    check(MM.view == "lifestyle" and w ~= nil and seen(w), "2. the icon opens the Lifestyle folder" .. (S.byClicks and " (a real double-click)" or " (the icon's open)"),
        "view " .. tostring(MM.view) .. ", window " .. (w and rect(w) or "none"))
    if not w then return end
    check(w.title == getText("UI_mainscreen_ls"), "2. its title is the mod's: " .. tostring(getText("UI_mainscreen_ls")), tostring(w.title))
    local st = w.titleStats and w.titleStats[1] and w.titleStats[1].text
    check(st == "4 items", "2. it says 4 items", tostring(st))
    local names, n = {}, 0
    for _, k in ipairs(KS) do
        if w._cellAt and w._cellAt[k] then n = n + 1 end
        names[#names + 1] = getText("UI_mainscreen_ls_" .. k)
    end
    check(n == 4, "2. the four in a row: " .. table.concat(names, ", "), n .. " cells")
    local x, y, id = closeXY()
    check(x ~= nil, "2. Close is in the band", tostring(id))
    check(playing() == nil, "2. nothing plays until one is pointed at", tostring(playing()))
    local x0 = w._cellAt.music and w._cellAt.music.x or 0
    local ok = true
    for i = 2, 4 do if not (w._cellAt[KS[i]].x > w._cellAt[KS[i - 1]].x) then ok = false end end
    check(ok, "2. in the mod's order, left to right", "music at " .. x0)
end)
cursor(300, "move", function() return cellXY("music") end)
step(2500, function()
    if not S.ok then return end
    local P = LM.P
    local th = LM.theme("music")
    check(playing() == "music", "3. the pointer on Music plays it", "hot " .. tostring(MM.ctx.hot) .. ", playing " .. tostring(playing()))
    check(P ~= nil and P.tex ~= nil, "3. its slideshow is in the picture box", P and texName(P.tex) or "nothing")
    local mn = musicName()
    mcheck(mn == th.loop, "3. its music plays (one song looped): " .. tostring(th.loop), "playing " .. tostring(mn))
    say("3. the music volume while it plays: " .. tostring(vol()) .. " (was " .. tostring(S.vol0) .. "; the mod sets 0 before playMusic)")
    local hok, hl = helpHas(getText("UI_mainscreen_ls_music"))
    check(hok, "3. the help line reads the mod's words", hl)
    S.n1, S.t1 = P and P.n, P and texName(P.tex)
    shot("music")
end)
step(1500, function()
    if not S.ok then return end
    local P = LM.P
    check(P ~= nil and texName(P.tex) ~= S.t1, "3. the slideshow moves on", tostring(S.t1) .. " -> " .. (P and texName(P.tex) or "nothing"))
end)
cursor(0, "move", function() return cellXY("home") end)
step(2500, function()
    if not S.ok then return end
    local mn = musicName()
    local inList = false
    for _, s in ipairs(LM.PIECES.home) do if s == mn then inList = true end end
    mcheck(playing() == "home" and inList, "3. Home plays one of its pieces", "playing " .. tostring(playing()) .. ", music " .. tostring(mn))
    check(musicName() ~= LM.theme("music").loop, "3. Music's song stopped", tostring(mn))
    shot("home")
end)
cursor(0, "move", function() return closeXY() end)
step(1500, function()
    if not S.ok then return end
    check(playing() == nil, "3. off them (on Close) nothing plays", tostring(playing()))
    check(vol() == S.vol0, "3. the menu music's volume is back", tostring(vol()) .. " (was " .. tostring(S.vol0) .. ")")
    local mn = musicName()
    local still = false
    for _, s in ipairs(LM.PIECES.home) do if s == mn then still = true end end
    check(not still, "3. Home's piece stopped", "music now " .. tostring(mn))
    shot("off")
end)

-- ============================================================================
-- 4. Art, 12 clicks (the mod's count starts at 0 and turns past 10: the twelfth)
-- ============================================================================
step(300, function()
    if not S.ok then return end
    S.art0 = texName(LM.bubbleTex("art"))
    S.clicks = 0
end)
for i = 1, 12 do
    cursor(0, "left", function() S.clicks = S.clicks + 1; return cellXY("art") end)
    if i == 11 then
        step(600, function()
            if not S.ok then return end
            local b = ms().bubble_art
            check(texName(LM.bubbleTex("art")) == S.art0, "4. after 11 clicks Art is still its own picture (the mod's count is at " .. tostring(b and b.clickNum) .. ")", texName(LM.bubbleTex("art")))
        end)
    end
end
step(1500, function()
    if not S.ok then return end
    local now = texName(LM.bubbleTex("art"))
    local b = ms().bubble_art
    check(now ~= S.art0, "4. the twelfth click turns Art into the mod's secret picture", S.art0 .. " -> " .. now .. " (" .. tostring(S.clicks) .. " real clicks, the mod's count " .. tostring(b and b.clickNum) .. ")")
    shot("art_secret")
end)

-- ============================================================================
-- 5. Disco: the ball
-- ============================================================================
-- the ball at rest: the mod's floor (its screen's foot less 5) and no speed, waited for up to 15 s
local function atRest()
    local b, m = ball(), ms()
    local maxY = m:getHeight() - b:getHeight() - 5
    return (b.vy or 0) == 0 and math.abs(b.vx or 0) < 0.05 and math.abs(b:getY() - maxY) <= 1 and not b.dragging
end
-- near rest: on the floor give or take a third of itself, slow (the pointer can still find it)
local function nearRest()
    local b, m = ball(), ms()
    local maxY = m:getHeight() - b:getHeight() - 5
    return math.abs(b:getY() - maxY) <= b:getHeight() / 3 and math.abs(b.vy or 0) < 8 and not b.dragging
end
local function restWait(what)
    return function()
        if not S.ok then return end
        if not S.rw then S.rw, S.rwF, S.rwMs, S.near = getTimestampMs(), 0, 0, nil end
        S.rwF = S.rwF + 1
        pcall(function() S.rwMs = S.rwMs + UIManager.getMillisSinceLastRender() end)
        local secs = (getTimestampMs() - S.rw) / 1000
        if nearRest() and not S.near then S.near = secs end
        local function fr() return string.format("%d frames, %.1f ms a frame", S.rwF, S.rwMs / math.max(1, S.rwF)) end
        if atRest() then
            say(string.format("5. %s: at rest after %.1f s (%s), at %s", what, secs, fr(), rect(ball())))
            S.rw = nil
            return
        end
        if secs < 30 then return "wait" end
        say(string.format("5. %s: not at rest after 30 s (%s), at %s, vy %s; near rest from %s s", what, fr(), rect(ball()), tostring(ball().vy), tostring(S.near)))
        S.rw = nil
        if nearRest() then return end
        S.rw = nil
    end
end
cursor(300, "left", function() return cellXY("disco") end)
step(500, function()
    if not S.ok then return end
    local b = ball()
    check(LM.ballOut() and b ~= nil and seen(b), "5. Disco throws the mod's disco ball out of the folder", b and rect(b) or "no ball")
    check(b ~= nil and b.gravityActive == true, "5. it falls (the mod's gravity)", "gravity " .. tostring(b and b.gravityActive))
    check(b ~= nil and order(b) > order(MM.root), "5. it draws over the desk", "ball " .. order(b) .. ", desk " .. order(MM.root))
    local w = win()
    local c = w and w._cellAt and w._cellAt.disco
    if c then
        local dx = math.abs(b:getAbsoluteX() - (w:getAbsoluteX() + c.ix))
        local dy = math.abs(b:getAbsoluteY() - (w:getAbsoluteY() + c.iy))
        say(string.format("5. it left from %s; Disco's picture at %d,%d", rect(b), w:getAbsoluteX() + c.ix, w:getAbsoluteY() + c.iy))
    end
end)
step(0, restWait("thrown"))
step(200, function()
    if not S.ok then return end
    local b = ball()
    local y1 = b:getAbsoluteY() + b:getHeight()
    local w = win()
    say(string.format("5. the ball rests at %s; the folder at %s; the screen %dx%d", rect(b), w and rect(w) or "?", sw, sh))
    check(y1 >= sh - b:getHeight() and y1 <= sh, "5. it bounces down to the screen's foot", string.format("its foot at %d of %d", y1, sh))
    -- (Build: worth a look at 1280x800, the ball over a window's band)
    local over = false
    pcall(function()
        local ax, ay, aw, ah = w:getAbsoluteX(), w:getAbsoluteY(), w:getWidth(), w:getHeight()
        local bx, by, bw, bh = b:getAbsoluteX(), b:getAbsoluteY(), b:getWidth(), b:getHeight()
        over = bx < ax + aw and ax < bx + bw and by < ay + ah and ay < by + bh
    end)
    say("5. the ball at rest over the folder window: " .. tostring(over))
    shot("ball_rest")
    S.bx, S.by = b:getAbsoluteX(), b:getAbsoluteY()
end)
-- a real drag: press on it, move with the button held, let go
cursor(0, "down", function() return ballXY() end)
step(300, function() if S.ok then S.drag = ball().dragging end end)
cursor(0, "move", function() return math.max(5, S.bx - math.floor(sw / 10)), math.max(5, S.by - math.floor(sh / 8)) end)
cursor(0, "move", function() return math.max(5, S.bx - math.floor(sw / 5)), math.max(5, S.by - math.floor(sh / 4)) end)
step(200, function() if S.ok then S.held = rect(ball()) end end)
cursor(0, "up", function() return math.max(5, S.bx - math.floor(sw / 5)), math.max(5, S.by - math.floor(sh / 4)) end)
step(300, function()
    if not S.ok then return end
    local b = ball()
    check(S.drag == true, "5. the mouse grabs the ball (a real press)", "dragging " .. tostring(S.drag))
    check(S.held ~= nil and S.held ~= string.format("%d,%d %dx%d", S.bx, S.by, b:getWidth(), b:getHeight()), "5. it goes with the pointer while held", "rested at " .. S.bx .. "," .. S.by .. ", held at " .. tostring(S.held))
    check(not b.dragging and b.gravityActive, "5. let go, it falls again", "dragging " .. tostring(b.dragging) .. ", at " .. rect(b))
end)
step(0, restWait("let go"))
step(200, function() if S.ok then S.ky = ball():getAbsoluteY() end end)
cursor(0, "left", function() return cellXY("disco") end)
step(350, function()
    if not S.ok then return end
    local b = ball()
    check(b:getAbsoluteY() < S.ky - 5 or (b.vy or 0) < 0, "5. Disco again kicks it up from where it lies", string.format("y %d -> %d, vy %s", S.ky, b:getAbsoluteY(), tostring(b.vy)))
end)
step(0, restWait("kicked"))
cursor(200, "move", function() return ballXY() end)
cursor(300, "move", function() return ballXY() end)
step(1800, function()
    if not S.ok then return end
    local m = ms()
    local bd = m.bubbleData or {}
    local fr = m.LSMenuScreenshotFrame
    local b = ball()
    local over = nil
    pcall(function() over = b:isMouseOver() end)
    say(string.format("5. probe: the pointer at %d,%d, the ball at %s, the ball's isMouseOver %s", getMouseX(), getMouseY(), rect(b), tostring(over)))
    check(bd.menuPlay ~= nil and bd.menuPlay ~= 0 and bd.menuPlay ~= false, "5. the pointer on the ball plays the mod's own slideshow", "menuPlay " .. tostring(bd.menuPlay))
    check(fr ~= nil and seen(fr), "5. the mod's own picture frame shows", fr and rect(fr) or "no frame")
    check(playing() == nil, "5. the folder's own player stays quiet meanwhile", tostring(playing()))
    shot("ball_hover")
end)
cursor(0, "move", function() local w = win(); return w:getAbsoluteX() + math.floor(w:getWidth() / 2), w:getAbsoluteY() + math.floor(w:getHeight() * 0.6) end)

-- ============================================================================
-- 6. leaving stops the music: Escape, Close, another view
-- ============================================================================
cursor(1500, "move", function() return cellXY("music") end)
step(1500, function() if S.ok then check(playing() == "music", "6. Music plays again", tostring(playing())) end end)
step(0, function()
    if not (MOUSE and S.ok) then return end
    S.t = getTimestampMs()
    mouseReq("keydown", 27, 1)
end)
step(0, function() if MOUSE and S.ok then return waitMouse() end end)
step(80, function()
    if not (MOUSE and S.ok) then return end
    S.t = getTimestampMs()
    mouseReq("keyup", 27, 1)
end)
step(0, function() if MOUSE and S.ok then return waitMouse() end end)
step(1200, function()
    if not S.ok then return end
    check(MM.view ~= "lifestyle" and playing() == nil and vol() == S.vol0, "6. Escape closes the folder and stops the music",
        "view " .. tostring(MM.view) .. ", playing " .. tostring(playing()) .. ", volume " .. tostring(vol()))
    pcall(MM.openLifestyle)
end)
cursor(1200, "move", function() return cellXY("music") end)
step(1500, function() if S.ok then S.p2 = playing() end end)
cursor(0, "left", function() return closeXY() end)
step(1200, function()
    if not S.ok then return end
    check(S.p2 == "music" and MM.view ~= "lifestyle" and playing() == nil and vol() == S.vol0, "6. Close (a real click) closes it and stops the music",
        "before " .. tostring(S.p2) .. "; view " .. tostring(MM.view) .. ", playing " .. tostring(playing()) .. ", volume " .. tostring(vol()))
    pcall(MM.openLifestyle)
end)
cursor(1200, "move", function() return cellXY("home") end)
step(1500, function()
    if not S.ok then return end
    S.p3 = playing()
    pcall(function() MM.showView("load") end)
end)
step(1200, function()
    if not S.ok then return end
    check(S.p3 == "home" and MM.view == "load" and playing() == nil and vol() == S.vol0, "6. another view (Load) stops the music",
        "before " .. tostring(S.p3) .. "; view " .. tostring(MM.view) .. ", playing " .. tostring(playing()) .. ", volume " .. tostring(vol()))
    pcall(function() MM.showView("desktop") end)
end)
cursor(300, "move", function() return math.floor(sw / 2), 5 end)

-- ============================================================================
-- 7. the pad
-- ============================================================================
step(800, function()
    if not S.ok then return end
    MM.forceGamepad = true
    pcall(MM.openLifestyle)
end)
step(1500, function()
    if not S.ok then return end
    local w = win()
    check(w and w.focusId == "ls:music" and playing() == "music", "7. the pad starts on Music and plays it", "focus " .. tostring(w and w.focusId) .. ", playing " .. tostring(playing()))
    pcall(function() w:joyDir("right") end)
end)
step(1200, function()
    if not S.ok then return end
    local w = win()
    local pr = {}
    pcall(function() for _, p in ipairs(w:getFooterPrompts() or {}) do pr[#pr + 1] = p.glyph .. " " .. p.label end end)
    check(w.focusId == "ls:disco" and playing() == "disco", "7. Right moves onto Disco and plays it", "focus " .. tostring(w.focusId) .. ", playing " .. tostring(playing()))
    check(table.concat(pr, ", "):find("A Throw", 1, true) ~= nil, "7. Disco's prompt reads Throw", table.concat(pr, ", "))
    mcheck(musicName() == LM.theme("disco").loop, "7. Disco's song plays: " .. tostring(LM.theme("disco").loop), tostring(musicName()))
    local hok, hl = helpHas(ZeD.tr("UI_ZeD_LS_HelpDiscoPad"))
    check(hok, "7. the help line says what A does", hl)
    shot("pad_disco")
    pcall(function() w:joyDir("down") end)
end)
step(1200, function()
    if not S.ok then return end
    local w = win()
    check(w.focusId == "close" and playing() == nil and vol() == S.vol0, "7. Down onto Close stops it",
        "focus " .. tostring(w.focusId) .. ", playing " .. tostring(playing()) .. ", volume " .. tostring(vol()))
    pcall(function() w:joyB() end)
end)
step(1000, function()
    if not S.ok then return end
    check(MM.view ~= "lifestyle" and playing() == nil, "7. B closes the folder", "view " .. tostring(MM.view))
    MM.forceGamepad = false
end)

-- ============================================================================
-- 8. Lite
-- ============================================================================
step(500, function()
    if not S.ok then return end
    local o = ZeD.Settings and ZeD.Settings.lookStyleOption
    S.lite = o
    if not o then say("8. no Lite switch found: not checked"); return end
    S.lite0 = o:getValue()
    pcall(function() o:setValue(2) end)
    pcall(function() MM.showView("main") end)
end)
step(2500, function()
    if not (S.ok and S.lite) then return end
    local has = false
    for _, it in ipairs(MM.leftItems()) do if it.id == "lifestyle" then has = true end end
    check(not has and ZeD.Settings.lite(), "8. Lite: no Lifestyle icon", "lite " .. tostring(ZeD.Settings.lite()) .. ", icon " .. tostring(has))
    local shown = bubblesShown()
    check(#shown == 4, "8. Lite: the mod's bubbles show over the desk's main view", table.concat(shown, ", ") .. "; view " .. tostring(MM.view))
    shot("lite")
end)
-- the mod's own bubble in Lite, for comparison: its hover, its picture frame, its music
cursor(0, "move", function() local b = ms().bubble_music; if b and seen(b) then return b:getAbsoluteX() + math.floor(b:getWidth() / 2), b:getAbsoluteY() + math.floor(b:getHeight() / 2) end end)
step(2000, function()
    if not (S.ok and S.lite) then return end
    local m = ms()
    local b, fr = m.bubble_music, m.LSMenuScreenshotFrame
    local over, p, n = nil, false, nil
    pcall(function() over = b:isMouseOver() end)
    pcall(function() p = sm():isPlayingMusic(); n = sm():getCurrentMusicName() end)
    say(string.format("8. probe, the mod's own Music bubble in Lite: pointer %d,%d, bubble %s, isMouseOver %s, menuPlay %s, frame %s, music playing %s (%s), volume %s",
        getMouseX(), getMouseY(), rect(b), tostring(over), tostring(m.bubbleData and m.bubbleData.menuPlay), fr and rect(fr) or "none", tostring(p), tostring(n), tostring(vol())))
    shot("lite_mod_hover")
end)
cursor(0, "move", function() return math.floor(sw / 2), 5 end)
step(1000, function()
    if not (S.ok and S.lite) then return end
    pcall(function() S.lite:setValue(S.lite0) end)
end)
step(2000, function()
    if not (S.ok and S.lite) then return end
    local shown = bubblesShown()
    local others = 0
    for _, k in ipairs(shown) do if k ~= "disco" then others = others + 1 end end
    check(S.lite:getValue() == S.lite0 and others == 0, "8. put back: the bubbles hidden again (the ball may stay out)", "switch " .. tostring(S.lite:getValue()) .. ", showing " .. table.concat(shown, ", "))
end)

-- the end
step(500, function()
    watchHelp(false)
    if S.volOrig ~= nil then pcall(function() sm():setMusicVolume(S.volOrig) end); say("the music volume put back: " .. tostring(vol())) end
    MM.forceGamepad = false
    if S.ok then
        local e = errTotal()
        check(e == S.err0, "no new errors", tostring(S.err0) .. " -> " .. e)
    end
    say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
    say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
    say("DONE")
end)

local function tick()
    local now = getTimestampMs()
    if qi == 0 then qi, tNext = 1, now + Q[1].ms end
    local it = Q[qi]
    if not it then Events.OnFETick.Remove(tick); return end
    if now < tNext then return end
    local ok, r = pcall(it.fn)
    if not ok then say("ERR step " .. qi .. ": " .. tostring(r)) end
    if ok and r == "wait" then return end
    qi = qi + 1
    if Q[qi] then tNext = now + Q[qi].ms end
end
Events.OnFETick.Add(tick)
