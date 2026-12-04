-- ZeDUI/tools/qa/lifestyle_dj.lua  (Dec 3 2026, QA; tag lsd): IN GAME, with ZeD and Lifestyle: Hobbies, ONLY ON THE
-- THROWAWAY SAVE Saves/Sandbox/ZeD-Shots-LsZed (lifestyle_side_run.ps1 -Man lifestyle_hobbies_zed.txt makes and deletes it).
-- Build 4c2567ca6, punch 284 piece 6, part 3: the mod's DJ deck, kept clear of the character and whole on a pad.
--   D. Playing a DJ booth (the mod's own action, PlayDJBoothAction, as its menu queues it) puts up the mod's deck:
--      whole on the screen and clear of the character (under the feet when it fits, else over the head, else at the
--      screen's foot), also after a zoom out and back. The mod's own spot is logged (it ran off a 1080 or 800 tall
--      screen).
--   K. Its 51 controls are all on the deck, and the D-pad reaches every one from where the pad lands.
--   P. The pad, through the deck's own pad calls (no controller here; Build's hook DJ.qaPad draws the pad's mark and
--      strip): the first D-pad lands on the Kick pad, the strip names it with the prompts A Press, X Loop record,
--      B Close; the D-pad walks; A on the song arrow is the mod's click on it; A on a pad is its click; X on a left
--      pad is its right click (records a loop), X elsewhere does nothing; B closes the deck.
--   M. (Dec 4, 5162d1d11 and 496e185ef) The pad's mark is drawn on every control and none runs below the deck into
--      the strip (the platters' boxes do); the hand's overlay pass runs on the deck; Close is named in the strip.
--   E. When the playing stops, the deck goes.
-- What it places it takes away. Pictures lsdz_NN_<what>.png. grep "ZEDQA lsd".
local TAG = "lsd"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("lsdz_%02d_%s", S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local function now() return getTimestampMs() end
local p = getPlayer()
local pn = p and p:getPlayerNum() or 0

local DJ = ZeD and ZeD.ModSupport and ZeD.ModSupport.LifestyleDJ
local BOOTH = "ls_djbooth_01_1"

local function errTotal()
    local n = 0
    pcall(function()
        for _, c in pairs(ZeD.ErrorBox.errorsBySource()) do n = n + (tonumber(c) or (type(c) == "table" and #c) or 0) end
    end)
    return n
end
local function waitFor(pred, ms, name)
    return function()
        if not S.ok then return end
        S.w0 = S.w0 or now()
        local ok, r = pcall(pred)
        if ok and r then S.w0 = nil; S[name] = true; return end
        if now() - S.w0 < ms then return "wait" end
        S.w0 = nil
        S[name] = false
    end
end
local function px(n) return (ZeD.T and ZeD.T.px) and ZeD.T.px(n) or n end

-- the booth, the playing, the deck
local function placeBooth()
    local sq = getCell():getGridSquare(math.floor(p:getX()) + 1, math.floor(p:getY()), math.floor(p:getZ()))
    if not sq then return nil end
    local obj = nil
    pcall(function() obj = IsoObject.new(getCell(), sq, BOOTH) end)
    if not obj then return nil end
    pcall(function() sq:AddTileObject(obj) end)
    return obj
end
local function unplace(obj)
    if not obj then return end
    pcall(function() local sq = obj:getSquare(); if sq then sq:RemoveTileObject(obj) end end)
end
local function action()
    local a = nil
    pcall(function()
        local q = ISTimedActionQueue.getTimedActionQueue(p)
        local f = q and q.queue and q.queue[1]
        if f and f.Type == "PlayDJBoothAction" then a = f end
    end)
    return a
end
local function deckOf(a)
    local d = a and a.DJBoothOverlay
    if type(d) == "table" and d.buttons then return d end
    return nil
end
local function up(d)
    local v = false
    pcall(function() v = d:isVisible() and d.javaObject ~= nil and d:isReallyVisible() end)
    return v
end
local function deck()
    local d = deckOf(action())
    if d and up(d) then return d end
    return nil
end
local function startPlaying()
    local tracks = require("TimedActions/PlayDJBoothTracks")
    local t = nil
    for _, v in ipairs(tracks or {}) do if v.mode == "slow" then t = v; break end end
    if not t then return false end
    S.track = t.sound
    ISTimedActionQueue.add(PlayDJBoothAction:new(p, S.booth, t.sound, t.mode, t.length * 48, 0, 0, 0, "Bob_PlayDJDefault", false))
    return true
end
local function stopPlaying() pcall(function() ISTimedActionQueue.clear(p) end) end

-- where the character is on the screen this frame
local function feet()
    local fy, hy = nil, nil
    pcall(function()
        local x, y, z = p:getX(), p:getY(), p:getZ()
        fy = isoToScreenY(pn, x, y, z)
        hy = isoToScreenY(pn, x, y, z + DJ.HEAD_Z)
    end)
    return fy, hy
end
-- is the deck whole on the screen and clear of the character, by Build's rule?
local function placement(d, label)
    local sw, sh = getPlayerScreenWidth(pn), getPlayerScreenHeight(pn)
    local x, y, w, h = d:getX(), d:getY(), d:getWidth(), d:getHeight()
    local fy, hy = feet()
    local whole = x >= 0 and y >= 0 and x + w <= sw and y + h <= sh
    local below = fy ~= nil and y >= fy
    local above = hy ~= nil and y + h <= hy
    local foot = math.abs(y + h - sh) <= 1
    local fits = fy ~= nil and math.floor(fy + px(16)) + h <= sh
    local where = below and "under the feet" or (above and "over the head" or (foot and "at the screen's foot" or "over the character"))
    local f = math.floor
    local detail = "deck " .. f(x) .. "," .. f(y) .. " " .. f(w) .. "x" .. f(h) .. "; screen " .. f(sw) .. "x" .. f(sh)
        .. "; feet y " .. tostring(fy and f(fy)) .. ", head y " .. tostring(hy and f(hy)) .. "; " .. where
    check(whole, label .. ": the deck is whole on the screen", detail)
    check(below or above or (foot and not fits), label .. ": clear of the character (" .. where .. ")", detail)
    if fits then check(below, label .. ": under the feet, where it fits", detail) end
    return where
end

-- ============================================================================
-- D. the deck goes up
-- ============================================================================
step(30, function()
    S.ok = p ~= nil and DJ ~= nil and DJSoundboardOverlay ~= nil and PlayDJBoothAction ~= nil
    check(S.ok, "the game with ZeD's Lifestyle deck support and the mod's DJ booth",
        "ZeD deck " .. tostring(DJ ~= nil) .. ", the mod's " .. tostring(DJSoundboardOverlay ~= nil and PlayDJBoothAction ~= nil))
    if not S.ok then return end
    S.err0 = errTotal()
    check(DJ.inZeD(), "ZeD looks after the deck (not in its safe mode)")
    check(DJSoundboardOverlay._zedDJ == true, "ZeD has the mod's deck")
    say("the mod's moodles on the character: " .. tostring(p:getModData().LSMoodles ~= nil) .. "; Music level " .. tostring(p:getPerkLevel(Perks.Music)))
    local jd = JoypadState and JoypadState.players and JoypadState.players[pn + 1]
    S.realPad = jd ~= nil
    say("a controller joined to the character: " .. tostring(S.realPad))
    S.booth = placeBooth()
    check(S.booth ~= nil, "a DJ booth by the character (the mod's " .. BOOTH .. ")")
    if not S.booth then S.ok = false; return end
    S.zoom0 = getCore():getZoom(pn)
    check(startPlaying(), "the mod's DJ playing queued (a slow track)", tostring(S.track))
end)
step(1, waitFor(function() return deck() ~= nil end, 8000, "up"))
step(30, function()
    if not S.ok then return end
    local d = deck()
    check(d ~= nil, "D1. playing the booth puts up the mod's deck", d and string.format("%dx%d", d:getWidth(), d:getHeight()) or "no deck")
    if not d then S.ok = false; return end
    S.d = d
    -- the mod's own spot: the screen's middle, 420 down
    local sh = math.floor(getPlayerScreenHeight(pn))
    local modY = math.floor(getPlayerScreenTop(pn) + (sh - 320) / 2 + 420)
    say("D1. the mod's own spot: y " .. modY .. ", its foot " .. (modY + 320) .. " on a screen " .. sh .. " tall ("
        .. ((modY + 320 > sh) and ("off the bottom by " .. (modY + 320 - sh) .. " px") or "on the screen") .. ")")
    S.where = placement(d, "D1")
    shot("deck_up")
    -- two zoom steps (out, unless the camera is already far out)
    S.zdir = (S.zoom0 < 1.75) and 1 or -1
    pcall(function() getCore():doZoomScroll(pn, S.zdir); getCore():doZoomScroll(pn, S.zdir) end)
end)
step(120, function()
    if not S.ok then return end
    local d = deck()
    local z = getCore():getZoom(pn)
    say(string.format("D2. zoom %.2f -> %.2f", S.zoom0, z))
    check(math.abs(z - S.zoom0) > 0.01, "D2. the camera zoomed", string.format("%.2f -> %.2f", S.zoom0, z))
    if d then placement(d, "D2 zoomed " .. ((S.zdir > 0) and "out" or "in")) end
    shot("deck_zoomed")
    pcall(function() getCore():doZoomScroll(pn, -S.zdir); getCore():doZoomScroll(pn, -S.zdir) end)
end)
step(120, function()
    if not S.ok then return end
    local d = deck()
    local z = getCore():getZoom(pn)
    say(string.format("D2. zoom back %.2f (was %.2f)", z, S.zoom0))
    if d then placement(d, "D2 zoomed back") end
end)

-- ============================================================================
-- K. the controls
-- ============================================================================
step(5, function()
    if not S.ok then return end
    local d = deck()
    if not d then check(false, "K. the deck is still up"); S.ok = false; return end
    local st = DJ.stops(d)
    local b = d.buttons
    local lights = 0
    for _, k in ipairs({ "a", "b", "c", "d", "e", "f" }) do if type(d.switchLight and d.switchLight[k]) == "table" then lights = lights + 1 end end
    local groups = string.format("arrows %d, discs %d, switches %d, lights %d, small %d, right pads %d, left pads %d, close %d",
        #(b.arrows or {}), #(b.vynils or {}), #(b.switch or {}), lights, #(b.sB or {}), #(b.bBR or {}), #(b.bBL or {}), d.ok and 1 or 0)
    check(#st == 51, "K1. the deck has its 51 controls", #st .. ": " .. groups)
    check(d._zedStops ~= nil and #d._zedStops == #st, "K1. ZeD found them all", tostring(d._zedStops and #d._zedStops))
    -- the mod draws its two platters wider than the deck and lets the deck's edge cut them, so a control counts as
    -- on the deck when its middle is; the ones whose box runs past an edge are named in a line of their own
    local out, past, unnamed = {}, {}, {}
    local dw = d:getWidth()
    for i, s in ipairs(st) do
        local mx, my = s.x + s.w / 2, s.y + s.h / 2
        local nm = (DJ.nameOf(s.el) or s.kind) .. " " .. i
        local box = math.floor(s.x) .. "," .. math.floor(s.y) .. " " .. math.floor(s.w) .. "x" .. math.floor(s.h)
        if mx < 0 or my < 0 or mx > dw or my > DJ.DECK_H then out[#out + 1] = nm .. " at " .. box
        elseif s.x < 0 or s.y < 0 or s.x + s.w > dw or s.y + s.h > DJ.DECK_H then past[#past + 1] = nm .. " at " .. box end
        if not DJ.nameOf(s.el) then unnamed[#unnamed + 1] = tostring(s.kind) .. " " .. i end
    end
    check(#out == 0, "K1. every control is on the deck (its middle)", #out == 0 and ("all " .. #st) or table.concat(out, "; "))
    say("K1. controls whose box runs past the deck's edge (the deck " .. math.floor(dw) .. "x" .. DJ.DECK_H .. "): "
        .. (#past > 0 and table.concat(past, "; ") or "none"))
    S.disc = nil
    for i, s in ipairs(st) do if b.vynils and s.el == b.vynils[1] then S.disc = i end end
    say("K1. controls with no name for the strip: " .. (#unnamed > 0 and table.concat(unnamed, ", ") or "none"))
    -- the D-pad from the landing reaches every control
    local land = DJ.landing(d, st)
    local seen, list, head = {}, {}, 1
    if land then seen[land] = true; list[1] = land end
    while head <= #list do
        local cur = st[list[head]]
        head = head + 1
        for _, dir in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
            local nx = DJ.nearest(st, cur, dir[1], dir[2])
            if nx and not seen[nx] then seen[nx] = true; list[#list + 1] = nx end
        end
    end
    local missing = {}
    for i, s in ipairs(st) do if not seen[i] then missing[#missing + 1] = (DJ.nameOf(s.el) or s.kind) .. " " .. i end end
    check(#missing == 0, "K2. the D-pad reaches every control from where it lands", #list .. " of " .. #st .. (#missing > 0 and (": not " .. table.concat(missing, ", ")) or ""))
    S.st = st
    S.kick = nil
    for i, s in ipairs(st) do if s.el == b.bBL[2] then S.kick = i end end
    check(land ~= nil and land == S.kick, "K2. the pad lands on the Kick pad", tostring(land) .. " (Kick " .. tostring(S.kick) .. ")")
end)

-- ============================================================================
-- P. the pad
-- ============================================================================
step(3, function()
    if not S.ok then return end
    local d = deck()
    if S.realPad then
        check(DJ.hasPad(d) and d._zedFoc == S.kick, "P0. the deck took the controller and landed on Kick", tostring(d._zedFoc))
    else
        check(d._zedFoc == nil and not DJ.hasPad(d), "P0. no controller here: the deck takes none and the mouse works it", tostring(d._zedFoc))
    end
    DJ.qaPad = true
    d._zedFoc = nil
    d:onJoypadDirRight()
end)
step(10, function()
    if not S.ok then return end
    local d = deck()
    local f = DJ.focused(d)
    check(f ~= nil and d._zedFoc == S.kick, "P1. the first D-pad lands on the Kick pad", tostring(d._zedFoc))
    local nm = f and DJ.nameOf(f.el)
    local want = getText("UI_DJBooth_Kickdrum")
    check(nm == want and want ~= "UI_DJBooth_Kickdrum", "P1. the strip names it in the mod's words", tostring(nm))
    local pr = {}
    for _, x in ipairs(DJ.prompts(d)) do pr[#pr + 1] = x.glyph .. " " .. x.label end
    local prs = table.concat(pr, ", ")
    check(prs == "A " .. ZeD.tr("UI_ZeD_Prompt_Press") .. ", X " .. getText("UI_DJBooth_LoopRecord") .. ", B " .. getText("UI_DJBooth_Close"),
        "P1. the prompts: A Press, X Loop record, B Close", prs)
    shot("pad_kick")
    S.walk = {}
    S.walkFrom = d._zedFoc
    d:onJoypadDirRight()
    S.walk[#S.walk + 1] = d._zedFoc
    d:onJoypadDirUp()
    S.walk[#S.walk + 1] = d._zedFoc
    d:onJoypadDirUp()
    S.walk[#S.walk + 1] = d._zedFoc
    d:onJoypadDirRight()
    S.walk[#S.walk + 1] = d._zedFoc
end)
step(10, function()
    if not S.ok then return end
    local d = deck()
    local names, moved, prev = {}, true, S.walkFrom
    for _, i in ipairs(S.walk) do
        local s = S.st[i]
        names[#names + 1] = s and (DJ.nameOf(s.el) or s.kind) or "?"
        if i == prev then moved = false end
        prev = i
    end
    check(moved, "P2. the D-pad walks: Right, Up, Up, Right", table.concat(names, " > "))
    shot("pad_walked")
    if not d then check(false, "M. the deck is still up"); S.ok = false; return end
    -- M. the pad's mark on every control (Dec 4, 5162d1d11 and 496e185ef): the box each mark is drawn in, caught as
    -- the deck draws it, and the overlay pass the hand is drawn in
    S.marks, S.overlays = {}, 0
    S.markOrig, S.ovOrig = ZeD.Focus.mark, ZeD.Focus.drawOverlay
    local mk, ov = S.markOrig, S.ovOrig
    ZeD.Focus.mark = function(win, x, y, w, h, ...)
        if win == d and S.markAt then S.marks[S.markAt] = { x = x, y = y, w = w, h = h } end
        return mk(win, x, y, w, h, ...)
    end
    ZeD.Focus.drawOverlay = function(win, ...)
        if win == d then S.overlays = S.overlays + 1 end
        return ov(win, ...)
    end
    S.markAt, S.markTick = 1, 0
    d._zedFoc = 1
end)
-- (each control for two frames: its mark is caught on a draw after the focus moved there)
step(2, function()
    if not S.ok then return end
    local d = deck()
    if not d then return end
    S.markTick = S.markTick + 1
    if S.markTick < 2 then return "wait" end
    S.markTick = 0
    if S.markAt < #S.st then
        S.markAt = S.markAt + 1
        d._zedFoc = S.markAt
        return "wait"
    end
end)
step(3, function()
    if not S.ok then return end
    local d = deck()
    ZeD.Focus.mark, ZeD.Focus.drawOverlay = S.markOrig, S.ovOrig
    S.markOrig, S.ovOrig, S.markAt = nil, nil, nil
    if not d then check(false, "M. the deck is still up"); S.ok = false; return end
    -- (the corners look draws px(3) and a hair outside its box, the ants px(2): the box ends that much above the strip)
    local hair = (ZeD.T and ZeD.T.hair) or 1
    local limit = DJ.DECK_H - px(3) - hair
    local low, side, missing = {}, {}, {}
    local dw = d:getWidth()
    for i, s in ipairs(S.st) do
        local m = S.marks[i]
        local nm = (DJ.nameOf(s.el) or s.kind) .. " " .. i
        if not m then
            missing[#missing + 1] = nm
        else
            if m.y + m.h > limit + 0.5 then low[#low + 1] = nm .. string.format(" ends at %d", math.floor(m.y + m.h)) end
            if m.x < 0 or m.x + m.w > dw then side[#side + 1] = nm .. string.format(" %d to %d", math.floor(m.x), math.floor(m.x + m.w)) end
        end
    end
    check(#missing == 0, "M1. the pad's mark is drawn on every control", (#S.st - #missing) .. " of " .. #S.st
        .. (#missing > 0 and (": not " .. table.concat(missing, ", ")) or ""))
    check(#low == 0, "M2. no mark runs below the deck into the strip (the platters' too)",
        (#low == 0) and ("all end by " .. math.floor(limit) .. ", the deck " .. DJ.DECK_H .. " tall") or table.concat(low, "; "))
    say("M2. marks past the deck's sides (the platters are drawn wider than the deck): " .. (#side > 0 and table.concat(side, "; ") or "none"))
    check(S.overlays > 0, "M3. the hand's pass runs on the deck (its overlay, after the controls draw)", S.overlays .. " passes")
    -- C. Close named in the strip
    S.closeAt = nil
    for i, s in ipairs(S.st) do if s.kind == "close" then S.closeAt = i end end
    if S.closeAt then d._zedFoc = S.closeAt end
end)
step(10, function()
    if not S.ok then return end
    local d = deck()
    local s = S.closeAt and S.st[S.closeAt]
    local nm = s and DJ.nameOf(s.el)
    local want = getText("UI_DJBooth_Close")
    check(nm ~= nil and nm == want and want ~= "UI_DJBooth_Close", "C1. Close is named in the strip (the mod's word)", tostring(nm))
    shot("pad_close")
    -- the highlight on a platter (its box runs past the deck's edge): a picture to look at
    if S.disc and d then d._zedFoc = S.disc end
end)
step(10, function()
    if not S.ok then return end
    local d = deck()
    if not d then check(false, "P2. the deck is still up"); S.ok = false; return end
    if S.disc then
        local s = S.st[S.disc]
        local pr = {}
        for _, x in ipairs(DJ.prompts(d)) do pr[#pr + 1] = x.glyph .. " " .. x.label end
        say("P2. the pad on the left platter: " .. tostring(DJ.nameOf(s.el) or s.kind) .. " at " .. math.floor(s.x) .. "," .. math.floor(s.y)
            .. " " .. math.floor(s.w) .. "x" .. math.floor(s.h) .. "; prompts " .. table.concat(pr, ", "))
        shot("pad_disc")
    end
    -- A on the song arrow (the mod's click on it)
    local arrow = nil
    for i, s in ipairs(S.st) do if s.kind == "button" and s.el.internal == "RIGHTLEFT" then arrow = i; break end end
    S.arrow = arrow
    d._zedFoc = arrow
    S.fail0 = LS_DJBooth.failstate == true
    LS_DJBooth.keyLEFTRIGHT = nil
    d:onJoypadDown(Joypad.AButton, nil)
    check(arrow ~= nil and (LS_DJBooth.keyLEFTRIGHT == true or S.fail0), "P3. A on the song arrow is the mod's click on it",
        (arrow and tostring(DJ.nameOf(S.st[arrow].el)) or "no arrow") .. ": the song key " .. tostring(LS_DJBooth.keyLEFTRIGHT) .. (S.fail0 and " (the mod's fail state)" or ""))
end)
step(30, function()
    if not S.ok then return end
    local d = deck()
    if not d then check(false, "P4. the deck is still up"); S.ok = false; return end
    -- A on Kick: its click; X on Kick: its right click (a loop record)
    local el = d.buttons.bBL[2]
    local oUp, oRight = el.onMouseUp, el.onRightMouseUp
    S.ups, S.rights = 0, 0
    el.onMouseUp = function(self, x, y) S.ups = S.ups + 1; return oUp(self, x, y) end
    el.onRightMouseUp = function(self, x, y) S.rights = S.rights + 1; return oRight(self, x, y) end
    d._zedFoc = S.kick
    d:onJoypadDown(Joypad.AButton, nil)
    check(S.ups == 1 and S.rights == 0, "P4. A on a pad is its click", "clicks " .. S.ups .. ", right clicks " .. S.rights .. ", lit " .. tostring(el.active))
    S.loop0 = d.loopActive
    d:onJoypadDown(Joypad.XButton, nil)
    local lvl = d.buttons.switch[5] and d.buttons.switch[5].lvl
    check(S.ups == 1 and S.rights == 1, "P4. X on a left pad is its right click (the mod's loop record)",
        string.format("right clicks %d; loop %s -> %s; Music level %s, the record needs %s", S.rights, tostring(S.loop0), tostring(d.loopActive), tostring(d.musicLevel), tostring(lvl)))
    el.onMouseUp, el.onRightMouseUp = oUp, oRight
    -- X on a right pad: nothing (they have no right click)
    local r = d.buttons.bBR[1]
    local rIdx = nil
    for i, s in ipairs(S.st) do if s.el == r then rIdx = i end end
    local rUp = r.onMouseUp
    S.rUps = 0
    r.onMouseUp = function(self, x, y) S.rUps = S.rUps + 1; return rUp(self, x, y) end
    d._zedFoc = rIdx
    d:onJoypadDown(Joypad.XButton, nil)
    check(S.rUps == 0, "P4. X on a right pad does nothing", "clicks " .. S.rUps)
    r.onMouseUp = rUp
    -- B closes the deck
    d._zedFoc = S.kick
    S.closed = d
    d:onJoypadDown(Joypad.BButton, nil)
end)
step(10, function()
    if not S.ok then return end
    check(not up(S.closed), "P5. B closes the deck")
    say("P5. after B the playing goes on: " .. tostring(action() ~= nil) .. " (the mod's own Close is the same)")
    DJ.qaPad = nil
    stopPlaying()
end)

-- ============================================================================
-- E. the playing stops: the deck goes
-- ============================================================================
step(30, function()
    if not S.ok then return end
    check(action() == nil, "E0. the playing stopped")
    startPlaying()
end)
step(1, waitFor(function() return deck() ~= nil end, 8000, "up2"))
step(30, function()
    if not S.ok then return end
    local d = deck()
    check(d ~= nil, "E1. playing again puts the deck up again")
    if not d then return end
    S.d2 = d
    placement(d, "E1")
    stopPlaying()
end)
step(20, function()
    if not S.ok then return end
    check(S.d2 ~= nil and not up(S.d2), "E2. when the playing stops, the deck goes")
end)

-- the end (always: the booth away, the zoom back, the hook off)
step(10, function()
    if S.markOrig then ZeD.Focus.mark = S.markOrig end
    if S.ovOrig then ZeD.Focus.drawOverlay = S.ovOrig end
    DJ.qaPad = nil
    stopPlaying()
    local d = deck()
    if d then pcall(function() d:destroy() end) end
    unplace(S.booth)
    if S.zoom0 then
        local z = getCore():getZoom(pn)
        if math.abs(z - S.zoom0) > 0.01 then say(string.format("the zoom is %.2f, was %.2f", z, S.zoom0)) end
    end
    if not S.err0 then return end
    local e = errTotal()
    check(e == S.err0, "no new errors", tostring(S.err0) .. " -> " .. e)
end)

local frames, fin = 0, 0
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnRenderTick.Remove(tick); say("DONE") end
        return
    end
    local st0 = S.steps[S.i]
    if not st0 then
        say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
        say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
        fin = 1
        return
    end
    frames = frames + 1
    if frames >= st0.n then
        local ok, r = pcall(st0.fn)
        if not ok then check(false, "step " .. S.i .. " ran without an error", r) end
        if ok and r == "wait" then return end
        frames = 0
        S.i = S.i + 1
    end
end
Events.OnRenderTick.Add(tick)
