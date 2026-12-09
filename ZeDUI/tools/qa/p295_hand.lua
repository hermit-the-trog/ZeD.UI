-- ZeDUI/tools/qa/p295_hand.lua  (Dec 9 2026, QA; tag p95): punch 295c and 295d with the real mouse and keys.
-- Only through p295_hand_run.ps1, which reads the READY lines below and presses the real mouse and keys (user32).
--   295d  from a fresh load, the bar's bag button (the belt's "bag" box) clicked four times, 2.5 s apart: the first
--         click should open the Character and World windows, and each click after flips them. Every press the belt
--         sees is logged (where, the HUD's fade, the box) with the windows' state 0.6 s after it.
--   295c  windows shut, a real right-click on the ground beside the character opens the right-click menu; a real
--         Escape (down, 80 ms, up): the menu shuts and no pause screen; a second Escape: the pause screen; a third
--         puts it away. The menu and the pause screen are sampled every frame and each change is logged.
-- grep "ZEDQA p95".
local TAG = "p95"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local pn = 0
local t0 = getTimestampMs()
local function ms() return getTimestampMs() - t0 end
local B = ZeD.Belt
local fails, passes = 0, 0
local function check(ok, what, why)
    if ok then passes = passes + 1; say("PASS " .. what) else fails = fails + 1; say("FAIL " .. what .. (why and (": " .. tostring(why)) or "")) end
end
local function isOpen() local o = false; pcall(function() o = ZeD_CharacterWindow.isOpen(pn) end); return o and true or false end
local function pairShut() if isOpen() then pcall(ZeD_CharacterWindow.toggleBothPaired, pn) end end
-- run alone (no prelude, no rt_kit: a fresh load); the game's Lua console closed, as the prelude does, and the game
-- unpaused if it came up paused (both logged)
pcall(function()
    local jc = UIManager.getDebugConsole()
    if jc and jc:isVisible() then jc:setVisible(false); print("ZEDQA p95 the Lua console was open: closed") end
end)
local function menuUp()
    local up = false
    pcall(function()
        local c = getPlayerContextMenu(pn)
        if c and c:isVisible() and c.numOptions and c.numOptions > 1 then up = true end
        if c and c._zedMenu and c._zedMenu:isVisible() then up = true end
    end)
    return up
end
local function pauseUp()
    local ms_ = MainScreen and MainScreen.instance
    return (ms_ and ms_.inGame and ms_:isVisible()) and true or false
end

-- ------------------------------------------------------------ the belt's presses, logged
local D = { presses = {}, opens = {} }
local origDown = ZeD_BeltHUD.onMouseDown
ZeD_BeltHUD.onMouseDown = function(self, x, y)
    local b = nil
    pcall(function() b = self:boxAt(x, y) end)
    local live = true
    pcall(function() live = ZeD.HudFade.live(self.playerNum or 0) ~= false end)
    local r = origDown(self, x, y)
    local e = { at = ms(), kind = b and b.kind or "none", live = live, drawn = self._drawn and true or false, ret = r, before = isOpen() }
    D.presses[#D.presses + 1] = e
    say(string.format("D press %d at %d,%d on %s; HUD live %s, drawn %s; returned %s; windows open before %s", #D.presses, x, y, e.kind, tostring(live), tostring(e.drawn), tostring(r), tostring(e.before)))
    return r
end
local origBag = B.bagAct
B.bagAct = function(pn_, pad)
    say("D bagAct (" .. tostring(pad and "pad" or "mouse") .. ")")
    return origBag(pn_, pad)
end

local S = { phase = "start", n = 0 }
local function bagCentre()
    local h = B.getHUD(pn)
    if not h or not h._boxes then return nil end
    for _, b in ipairs(h._boxes) do
        if b.kind == "bag" then return math.floor(h:getAbsoluteX() + b.x + b.w / 2), math.floor(h:getAbsoluteY() + b.y + b.h / 2), h end
    end
    return nil
end

local function tick()
    S.n = S.n + 1
    local t = ms()
    if S.phase == "start" then
        -- wait for the belt to be laid out (a fresh load)
        local x, y, h = bagCentre()
        local paused = false
        pcall(function() paused = UIManager.getSpeedControls():getCurrentGameSpeed() == 0 end)
        if paused and not S.unpaused then S.unpaused = true; pcall(function() UIManager.getSpeedControls():SetCurrentGameSpeed(1) end); say("the game came up paused: set to x1") end
        if x and h._drawn and not paused then
            pcall(function() getPlayer():setGodMod(true); getPlayer():setInvisible(true) end)
            S.dOpen = isOpen()
            local live = true
            pcall(function() live = ZeD.HudFade.live(pn) ~= false end)
            say(string.format("D READY %d %d (windows open %s, HUD live %s, %d ms after the script began)", x, y, tostring(S.dOpen), tostring(live), t))
            S.phase, S.at, S.last = "d", t, S.dOpen
        elseif t > 30000 then say("FAIL the belt's bag box never laid out"); S.phase = "c0"; fails = fails + 1 end
    elseif S.phase == "d" then
        local o = isOpen()
        if o ~= S.last then say(string.format("D windows %s at %d ms", o and "OPEN" or "shut", t - S.at)); D.opens[#D.opens + 1] = o; S.last = o end
        if t - S.at > 16000 then
            local first = D.presses[1]
            say(#D.presses .. " presses on the belt, " .. #D.opens .. " changes of the windows")
            check(#D.presses >= 4, "295d: the belt saw the four real clicks", #D.presses .. " presses")
            check(S.dOpen == false, "295d: the windows were shut at the fresh load", tostring(S.dOpen))
            check(first and first.kind == "bag" and D.opens[1] == true, "295d: the first click on the bag button opened the windows",
                first and (first.kind .. ", live " .. tostring(first.live) .. ", changes " .. #D.opens) or "no press")
            check(#D.opens == #D.presses, "295d: every click flipped the windows (" .. #D.opens .. " changes for " .. #D.presses .. " clicks)")
            S.phase, S.at = "c0", t
        end
    elseif S.phase == "c0" then
        pairShut()
        if t - S.at > 1500 then
            local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
            local x, y = math.floor(sw / 2 + sw * 0.06), math.floor(sh / 2 - sh * 0.02)
            say(string.format("C READY %d %d (windows open %s, menu %s, pause %s)", x, y, tostring(isOpen()), tostring(menuUp()), tostring(pauseUp())))
            S.phase, S.at, S.m, S.p, S.log = "c", t, menuUp(), pauseUp(), {}
        end
    elseif S.phase == "c" then
        local m, p = menuUp(), pauseUp()
        if m ~= S.m or p ~= S.p then
            say(string.format("C at %d ms: menu %s, pause %s", t - S.at, m and "UP" or "down", p and "UP" or "down"))
            S.log[#S.log + 1] = { m = m, p = p }
            S.m, S.p = m, p
        end
        if t - S.at > 20000 then
            -- expected: menu up; menu down (pause down); pause up; pause down
            local seq = {}
            for _, e in ipairs(S.log) do seq[#seq + 1] = (e.m and "M" or "-") .. (e.p and "P" or "-") end
            local s = table.concat(seq, " ")
            say("C states in order: " .. s)
            check(S.log[1] and S.log[1].m and not S.log[1].p, "295c: the real right-click opened a menu", s)
            check(S.log[2] and not S.log[2].m and not S.log[2].p, "295c: the first Escape shut the menu and no pause screen came up", s)
            check(S.log[3] and S.log[3].p, "295c: the second Escape opened the pause screen", s)
            check(not pauseUp(), "295c: the third Escape put the pause screen away", s)
            S.phase = "end"
        end
    elseif S.phase == "end" then
        ZeD_BeltHUD.onMouseDown = origDown
        B.bagAct = origBag
        say(passes .. " passed, " .. fails .. " failed")
        say("VERDICT " .. (fails == 0 and "PASS" or "FAIL") .. " " .. passes)
        say("DONE")
        Events.OnRenderTick.Remove(tick)
    end
end
Events.OnRenderTick.Add(tick)
say("armed")
