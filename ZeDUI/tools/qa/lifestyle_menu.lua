-- ZeDUI/tools/qa/lifestyle_menu.lua  (Dec 3 2026, QA; tag lsm): AT THE MAIN MENU, Lifestyle: Hobbies (3403870858) for
-- the director's side by side: the mod alone (ZeDQAShim's bridge, ZeD off) or with ZeD. The mod hooks the game's
-- MainScreen (instantiate, update, setBottomPanelVisible, onKeyRelease): its bubbles (music, disco, home, art) beside
-- the bug-report button, a disco bubble that falls with gravity, a screenshot frame on hover, its disco logo and its
-- menu music. This says which of them are made and seen, and takes the picture. Run by zedqa_menu_mods_run.ps1
-- (-NoZeD for the mod alone). Pictures lsm<v|z>_NN_<what>.png in Zomboid/Screenshots. grep "ZEDQA lsm".
-- (Dec 3 2026, Build fab1d08c1, Hermit: "Show them over the desk": with ZeD the bubbles are added again over the desk
-- and hide while a desk window is open.) Then, with the real cursor (release_check_mouse.ps1 "move"/"down"/"up",
-- started by the caller; without it these steps say so and are skipped): pointing at the music bubble shows the
-- mod's picture and plays its music; with ZeD the Mods window hides the bubbles and closing it brings them back; the
-- disco bubble is thrown with a real drag.
local TAG = "lsm"
local Z = (ZeD ~= nil)
local SIDE = Z and "z" or "v"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, n = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("lsm%s_%02d_%s", SIDE, S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
local function seen(e)
    local ok, d = false, "none"
    pcall(function()
        local x, y = e:getAbsoluteX(), e:getAbsoluteY()
        d = string.format("%d,%d %dx%d visible %s reallyVisible %s", x, y, e:getWidth(), e:getHeight(), tostring(e:isVisible()), tostring(e:isReallyVisible()))
        ok = e:isReallyVisible() and x >= 0 and y >= 0 and x < sw and y < sh
    end)
    return ok, d
end
-- where a child of the main screen sits in its draw order (later draws over earlier); -1 when not found
local function order(ms, e)
    local i = -1
    pcall(function() i = ms.javaObject:getControls():indexOf(e.javaObject) end)
    return i
end
local BUB = { "music", "disco", "home", "art" }
-- (Dec 4 2026, Build's ask) what the game's sound manager reports: the music volume, whether music plays, its name;
-- and the Music Volume option (0 to 10)
local function sound()
    local v, p, n, o = nil, nil, nil, nil
    pcall(function() local m = getSoundManager(); v = m:getMusicVolume(); p = m:isPlayingMusic(); n = m:getCurrentMusicName() end)
    pcall(function() o = getCore():getOptionMusicVolume() end)
    return "music volume " .. tostring(v) .. ", playing " .. tostring(p) .. ", name " .. tostring(n) .. "; the option " .. tostring(o)
end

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
local function centre(e) return e:getAbsoluteX() + e:getWidth() / 2, e:getAbsoluteY() + e:getHeight() / 2 end

-- ---- the queue: step(ms, fn) runs fn ms after the step before; fn returning "wait" runs it again next frame
local Q, qi, tNext = {}, 0, nil
local function step(ms, fn) Q[#Q + 1] = { ms = ms, fn = fn } end
local MOUSE = true   -- false once a move goes unanswered
local function waitMouse(t0) -- "wait" until the helper answers (8 s at most)
    if mouseDone() then return nil end
    if getTimestampMs() - t0 < 8000 then return "wait" end
    MOUSE = false
    say("the real cursor never answered (no release_check_mouse.ps1): the cursor steps are skipped")
    return nil
end

local ms
-- 1. the bubbles made, seen, and (with ZeD) drawn over the desk
step(6000, function()
    ms = MainScreen and MainScreen.instance
    check(ms ~= nil, "the game's main screen is there", tostring(ms ~= nil))
    say("sound at the menu: " .. sound())
    if not ms then return end
    local made, shown = {}, {}
    for _, k in ipairs(BUB) do
        local b = ms["bubble_" .. k]
        if b then
            made[#made + 1] = k
            local ok, d = seen(b)
            say("bubble " .. k .. ": " .. d .. ", order " .. order(ms, b))
            if ok then shown[#shown + 1] = k end
        end
    end
    check(#made > 0, "the mod made its main menu bubbles", #made > 0 and table.concat(made, ", ") or "none")
    check(#shown == #made and #made > 0, "the mod's bubbles are seen on the screen", (#shown > 0 and table.concat(shown, ", ") or "none") .. " of " .. #made)
    if Z then
        local MM = ZeD.MainMenu
        local root = MM and MM.root
        local ro = root and order(ms, root) or -1
        local under = {}
        for _, k in ipairs(BUB) do
            local b = ms["bubble_" .. k]
            if b and order(ms, b) <= ro then under[#under + 1] = k end
        end
        say("ZeD's desk: order " .. ro .. ", view " .. tostring(MM and MM.view))
        check(ro >= 0 and #under == 0, "the mod's bubbles draw over ZeD's desk", #under == 0 and "all over it" or ("under it: " .. table.concat(under, ", ")))
        local fr = ms.LSMenuScreenshotFrame
        check(fr ~= nil and order(ms, fr) > ro, "the mod's picture frame draws over ZeD's desk", fr and ("order " .. order(ms, fr)) or "no frame")
    end
    shot("main_menu")
end)
-- 2. pointing at the music bubble: the mod's picture shows and its music plays
step(500, function()
    local b = ms and ms.bubble_music
    if not b then return end
    local x, y = centre(b)
    S.t = getTimestampMs()
    say("clock: the pointer sent to the music bubble at " .. string.format("%.0f", S.t))
    mouseReq("move", x, y)
end)
step(0, function() if ms and ms.bubble_music then return waitMouse(S.t) end end)
step(0, function() say("clock: the pointer on the music bubble at " .. string.format("%.0f", getTimestampMs())) end)
step(2500, function()
    if not (MOUSE and ms and ms.bubble_music) then return end
    local b = ms.bubble_music
    local over = false
    pcall(function() over = b:isMouseOver() end)
    check(over, "pointing at the music bubble reaches it", string.format("cursor %d,%d", getMouseX(), getMouseY()))
    local fr, pic = ms.LSMenuScreenshotFrame, ms.LSMenuScreenshot
    local fok, fd = false, "no frame"
    if fr then fok, fd = seen(fr) end
    local pok = pic and seen(pic) or false
    check(fok and pok, "pointing at it shows the mod's picture", fd)
    local bd = ms.bubbleData or {}
    check(bd.menuPlay ~= nil and bd.menuPlay ~= false, "pointing at it plays the mod's music", "menuPlay " .. tostring(bd.menuPlay))
    say("sound while the music bubble plays: " .. sound() .. "; the mod kept " .. tostring(bd.menuOV) .. " to give back")
    shot("hover_music")
end)
-- 3. away again; with ZeD, the Mods window hides the bubbles and closing it brings them back
step(500, function()
    if not MOUSE then return end
    S.t = getTimestampMs()
    mouseReq("move", math.floor(sw / 2), math.floor(sh / 3))
end)
step(0, function() if MOUSE then return waitMouse(S.t) end end)
step(1500, function()
    if not (Z and ms) then return end
    pcall(function() ZeD.MainMenu.openMods() end)
end)
step(2500, function()
    if not (Z and ms) then return end
    local still = {}
    for _, k in ipairs(BUB) do
        local b = ms["bubble_" .. k]
        if b and b:isReallyVisible() then still[#still + 1] = k end
    end
    check(ZeD.MainMenu.view == "mods", "ZeD's Mods window is open", tostring(ZeD.MainMenu.view))
    check(#still == 0, "the mod's bubbles hide while the Mods window is open", #still == 0 and "none showing" or ("showing: " .. table.concat(still, ", ")))
    shot("mods_window")
    pcall(function() ZeD.MainMenu.showView("main") end)
end)
step(2500, function()
    if not (Z and ms) then return end
    local back = {}
    for _, k in ipairs(BUB) do
        local b = ms["bubble_" .. k]
        if b and seen(b) then back[#back + 1] = k end
    end
    check(ZeD.MainMenu.view == "main" and #back == #BUB, "the bubbles come back when the Mods window closes", tostring(ZeD.MainMenu.view) .. ": " .. table.concat(back, ", "))
    shot("mods_closed")
end)
-- 4. the disco bubble thrown: pressed with the real button, carried up and left, let go
step(500, function()
    local b = ms and ms.bubble_disco
    if not (MOUSE and b) then return end
    S.dx, S.dy = b:getAbsoluteX(), b:getAbsoluteY()
    local x, y = centre(b)
    S.t = getTimestampMs()
    mouseReq("down", x, y)
end)
step(0, function() if MOUSE and S.dx then return waitMouse(S.t) end end)
step(300, function()
    if not (MOUSE and S.dx) then return end
    local b = ms.bubble_disco
    S.drag = b.dragging
    local x, y = centre(b)
    S.t = getTimestampMs()
    mouseReq("up", x - 300, y - 250)
end)
step(0, function() if MOUSE and S.dx then return waitMouse(S.t) end end)
step(1500, function()
    if not (MOUSE and S.dx) then return end
    local b = ms.bubble_disco
    local ax, ay = b:getAbsoluteX(), b:getAbsoluteY()
    local moved = math.abs(ax - S.dx) + math.abs(ay - S.dy)
    check(S.drag == true, "the disco bubble takes the real button press", "dragging " .. tostring(S.drag))
    check(moved > 20 and b.gravityActive == true, "the disco bubble is thrown and falls", string.format("from %d,%d to %d,%d, gravity %s", S.dx, S.dy, ax, ay, tostring(b.gravityActive)))
    shot("disco_thrown")
end)
step(1000, function()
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
