-- ZeDUI/tools/qa/lifestyle_dj.lua  (Dec 3 2026, QA; tag lsd. Redone Dec 4 2026 for punch 287, the booth): IN GAME,
-- with ZeD and Lifestyle: Hobbies, ONLY ON THE THROWAWAY SAVE Saves/Sandbox/ZeD-Shots-LsZed (lifestyle_side_run.ps1
-- -Man lifestyle_dj_only.txt makes and deletes it; with -Mouse, QA's real pointer, release_check_mouse.ps1, is on).
-- Build 2728b1bd9, punch 287: Lifestyle's DJ deck is ZeD's own booth: one plate (776x358 at 1x, a whole multiple
-- above) with the close box's lid over it. The mod's children stay, hidden, and each of the plate's 41 controls
-- calls the matching child's own handler (ModSupport/LifestyleHobbies_DJ.lua; the plate's data _DJBoothPx.lua).
-- Build 519ffcb1e (QA's two findings, Dec 4): the effects pads go the mod's way (no X Record Loop on them; a right
-- click or X there is silent and records nothing; only the drum pads record), and at the screen's foot the booth is
-- always on top (no HUD button over it), an ordinary window anywhere else and in safe mode.
-- The playing four times over (the mod's own action, PlayDJBoothAction, as its menu queues it):
--   1. The mouse; the mod's deck reads the save's Music level (0); no Disco Floor. The booth goes up whole on the
--      screen and clear of the character, at a whole multiple; no mod art; the close box drawn in its lid; the
--      records turn with the arms down. Every one of the 41 controls through the deck's own mouse calls (the ones
--      the game makes): the pads play the mod's keys and sink, a record is the mod's scratch and rocks, the loop
--      keys and REC refuse below their Music levels (the mod's error sound), a bank key with no mode errors, STOP is
--      the mod's, CUSTOM errors with nothing recorded, TEMPO up under Music 3 is the mod's song change, TRACK changes
--      the song and the CD half counts, every light rocker errors with every lamp red. A press on the close box then
--      a click off it leaves no hold; the close box closes.
--      (Once the booth is up the character goes to Music 10: the deck keeps the 0 it read for its key gates, and a
--      player over Music 5 has none of the mod's random misses, which would turn a check's press into a miss.)
--   2. The mouse at Music 10, a Disco Floor by the booth: TEMPO up and down (the digit is the mod's speed), the
--      loop modes at the mod's levels, BANK A to D and the LCD, DRUMS has no D, REC from a right click (REC, the LCD,
--      MEMORY), CUSTOM plays the recordings back, STOP puts MEMORY out, TRACK on each half changes the song, a miss
--      (the mod's own fail flag) lights MISS and lifts the arms, the light rockers with a floor (lit, the booth's
--      light style, the mod's rest between changes); QA's real pointer: over a pad, a click, a right click, the
--      close box.
--   3. The pad (no controller here: Build's stand-in DJ.qaPad and the deck's own pad calls): the strip, Kick first,
--      the prompts, the D-pad reaches all 41, the mark on each and never in the strip, A presses, X records on a drum
--      pad and does nothing on an effects pad or a key (no X prompt there), B closes.
--   (Between 1 and its sweep: the Character window opened over the booth. At 4K it covers the booth; at the
--   screen's foot the booth stays on top. Each place the booth takes is checked for its on-top state, and at the
--   foot for anything the game draws over it.)
--   4. Safe mode for windows gives back the mod's deck (its art, its size, every button inside its window) and the
--      booth comes back after it; when the playing stops the booth goes.
-- What it places it takes away (the booth, the floor, the Music level, the windows switch, the zoom).
-- Pictures lsdz_NN_<what>.png. grep "ZEDQA lsd".
local TAG = "lsd"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0, keys = {}, mouse = true }
local H = {}
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
-- The picture is taken by the runner three frames on, before the next step: the game saves the frame it drew before
-- the call, so a picture taken in the step that clicks showed the booth from before the click (Dec 4, the first runs).
local function shot(what)
    S.n = S.n + 1
    S.shotName = string.format("lsdz_%02d_%s", S.n, what)
    S.shotWait = 0
end
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local function now() return getTimestampMs() end
local p = getPlayer()
local pn = p and p:getPlayerNum() or 0
local DJ = ZeD and ZeD.ModSupport and ZeD.ModSupport.LifestyleDJ
local X = ZeD and ZeD.ModSupport and ZeD.ModSupport.LifestyleDJPx
local BOOTH, FLOOR = "ls_djbooth_01_1", "LS_Disco_0"
local function px(n) return (ZeD.T and ZeD.T.px) and ZeD.T.px(n) or n end
-- the mod's own numbers (its ISUI/DJSoundboardOverlay.lua): the drum pads' keys and words in the plate's order, the
-- effects pads' (its bBR list), the loop modes' Music levels (REC needs 5), the bank keys per mode, the light styles
local DRUM_KP = { 45, 44, 46, 48, 47, 49, 50, 51 }
local DRUM_TX = { "Kickdrum", "ElecKickdrum", "SafariKick", "Snare", "ElecSnareDrum", "Snap", "Clap", "OpenHat" }
local FX_KP = { 80, 81, 75, 76, 77, 71, 72, 73 }
local FX_TX = { "Rewind", "Woosh", "Impact", "Crowd", "War", "Synth", "Airhorn", "Sirens" }
local MODE_LVL = { 2, 4, 6, 8 }
local BANK_KP = { { A = 2, B = 3, C = 4 }, { A = 5, B = 6, C = 7, D = 8 }, { A = 9, B = 10, C = 11, D = 12 }, { A = 19, B = 20, C = 21, D = 22 } }
local LIGHT_KEYS = { "a", "b", "c", "d", "e", "f" }

-- ============================================================================
-- HELPERS
-- ============================================================================
function H.errTotal()
    local n = 0
    pcall(function()
        for _, c in pairs(ZeD.ErrorBox.errorsBySource()) do n = n + (tonumber(c) or (type(c) == "table" and #c) or 0) end
    end)
    return n
end
function H.waitFor(pred, ms, name)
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
function H.waitMs(ms)
    return function()
        if not S.ok then return end
        S.t0 = S.t0 or now()
        if now() - S.t0 < ms then return "wait" end
        S.t0 = nil
    end
end
function H.join(list)
    local out = {}
    for _, v in ipairs(list or {}) do out[#out + 1] = tostring(v) end
    return (#out > 0) and table.concat(out, " ") or "none"
end
function H.has(list, v)
    for _, x in ipairs(list or {}) do if x == v then return true end end
    return false
end

-- the booth, the floor, the playing --------------------------------------------------------------------------
function H.place(dx, dy, sprite)
    local sq = getCell():getGridSquare(math.floor(p:getX()) + dx, math.floor(p:getY()) + dy, math.floor(p:getZ()))
    if not sq then return nil end
    local obj = nil
    pcall(function() obj = IsoObject.new(getCell(), sq, sprite) end)
    if not obj then return nil end
    pcall(function() sq:AddTileObject(obj) end)
    return obj
end
function H.unplace(obj)
    if not obj then return end
    pcall(function() local sq = obj:getSquare(); if sq then sq:RemoveTileObject(obj) end end)
end
function H.action()
    local a = nil
    pcall(function()
        local q = ISTimedActionQueue.getTimedActionQueue(p)
        local f = q and q.queue and q.queue[1]
        if f and f.Type == "PlayDJBoothAction" then a = f end
    end)
    return a
end
function H.up(d)
    local v = false
    pcall(function() v = d:isVisible() and d.javaObject ~= nil and d:isReallyVisible() end)
    return v
end
function H.deck()
    local a = H.action()
    local d = a and a.DJBoothOverlay
    if type(d) == "table" and d.buttons and H.up(d) then return d end
    return nil
end
-- the deck a step works on: nil (and the run stops) when it is gone
function H.need(label)
    if not S.ok then return nil end
    local d = H.deck()
    if not d then check(false, label .. ": the booth is still up"); S.ok = false; return nil end
    S.d = d
    return d
end
function H.start()
    local tracks = require("TimedActions/PlayDJBoothTracks")
    local t = nil
    for _, v in ipairs(tracks or {}) do if v.mode == "slow" then t = v; break end end
    if not t then return false end
    S.track = t.sound
    ISTimedActionQueue.add(PlayDJBoothAction:new(p, S.booth, t.sound, t.mode, t.length * 48, 0, 0, 0, "Bob_PlayDJDefault", false))
    return true
end
function H.stopPlaying() pcall(function() ISTimedActionQueue.clear(p) end) end
function H.setMusic(lv)
    pcall(function() p:setPerkLevelDebug(Perks.Music, lv) end)
    pcall(function() p:getXp():setXPToLevel(Perks.Music, lv) end)
    return p:getPerkLevel(Perks.Music)
end

-- what a press did ---------------------------------------------------------------------------------------------
-- the mod's sound keys: every call of LS_DJBooth.keyPress (its deck's handlers look it up at each call)
function H.spyKeys()
    if S.realKey or not (LS_DJBooth and LS_DJBooth.keyPress) then return end
    S.realKey = LS_DJBooth.keyPress
    LS_DJBooth.keyPress = function(n)
        S.keys[#S.keys + 1] = n
        return S.realKey(n)
    end
end
function H.unspyKeys() if S.realKey then LS_DJBooth.keyPress = S.realKey; S.realKey = nil end end
-- a press, with the mod's keys and the UI and world sounds it asked for (getSoundManager stands in for the call only)
function H.press(fn)
    local real = getSoundManager
    local r = { ui = {}, world = {}, ok = true }
    S.keys = {}
    getSoundManager = function()
        local sm = real()
        local o = {}
        function o.playUISound(_, name, ...) r.ui[#r.ui + 1] = tostring(name); return sm:playUISound(name, ...) end
        function o.PlayWorldSound(_, name, ...) r.world[#r.world + 1] = tostring(name); return sm:PlayWorldSound(name, ...) end
        setmetatable(o, { __index = function(_, k) return function(_, ...) return sm[k](sm, ...) end end })
        return o
    end
    local ok, err = pcall(fn)
    getSoundManager = real
    r.ok, r.err = ok, err
    r.keys = S.keys
    S.keys = {}
    return r
end
function H.fmt(r)
    if not r then return "-" end
    return "keys " .. H.join(r.keys) .. "; UI sounds " .. H.join(r.ui) .. "; world sounds " .. H.join(r.world)
        .. (r.ok and "" or ("; threw " .. tostring(r.err)))
end
function H.stopOf(d, id)
    for i, s in ipairs(DJ.stops(d)) do if s.id == id then return s, i end end
    return nil
end
function H.mid(s) return math.floor(s.x + s.w / 2), math.floor(s.y + s.h / 2) end
-- the deck's own mouse calls on a control's middle (panel pixels), the ones the game makes
function H.click(d, id, right)
    return H.press(function()
        local s = H.stopOf(d, id)
        if not s then error("no control " .. tostring(id)) end
        local x, y = H.mid(s)
        if right then d:onRightMouseUp(x, y)
        else d:onMouseDown(x, y); d:onMouseUp(x, y) end
    end)
end
-- the pad's press on a control (A, or X with record)
function H.padPress(d, id, button)
    local _, i = H.stopOf(d, id)
    d._zedFoc = i
    return H.press(function() d:onJoypadDown(button, nil) end)
end
function H.spr(d) return DJ.sprites(d, now(), {}) end
function H.shows(d, n) return H.has(H.spr(d), n) end
-- the plate's state, less what moves every frame (the records' labels, the meters)
function H.state(d)
    local keep = {}
    for _, n in ipairs(H.spr(d)) do
        if not (string.find(n, "^label_") or string.find(n, "^meter")) then keep[#keep + 1] = n end
    end
    return table.concat(keep, " ")
end
function H.lcd(d) return tostring(DJ.lcdText(d)) end
function H.flags()
    return "keyUP " .. tostring(LS_DJBooth.keyUP) .. ", keyDOWN " .. tostring(LS_DJBooth.keyDOWN) .. ", keyLEFTRIGHT " .. tostring(LS_DJBooth.keyLEFTRIGHT)
end
function H.clearFlags() LS_DJBooth.keyUP, LS_DJBooth.keyDOWN, LS_DJBooth.keyLEFTRIGHT = nil, nil, nil end
function H.rested()
    local a = H.action()
    return a ~= nil and a.keyPause == false
end
function H.sunkSince(d, t)
    local out = {}
    for id, u in pairs(DJ.anim(d).sunk) do if u > t then out[#out + 1] = id end end
    return out
end
-- the plate on the screen, for the pictures beside the mockup
function H.plateRect(d)
    local L = DJ.layout(d)
    local k = L.k or 1
    say("the plate on the screen: " .. math.floor(d:getAbsoluteX() + (L.ox or 0)) .. "," .. math.floor(d:getAbsoluteY() + (L.oy or 0))
        .. " " .. (X.w * k) .. "x" .. (X.h * k) .. " (" .. k .. "x)")
end

-- where it sits and how big ------------------------------------------------------------------------------------
function H.feet()
    local fy, hy = nil, nil
    pcall(function()
        local x, y, z = p:getX(), p:getY(), p:getZ()
        fy = isoToScreenY(pn, x, y, z)
        hy = isoToScreenY(pn, x, y, z + DJ.HEAD_Z)
    end)
    return fy, hy
end
function H.placement(d, label)
    local sw, sh = getPlayerScreenWidth(pn), getPlayerScreenHeight(pn)
    local x, y, w, h = d:getX(), d:getY(), d:getWidth(), d:getHeight()
    local fy, hy = H.feet()
    local whole = x >= 0 and y >= 0 and x + w <= sw and y + h <= sh
    local below = fy ~= nil and y >= fy
    local above = hy ~= nil and y + h <= hy
    local foot = math.abs(y + h - sh) <= 1
    local fits = fy ~= nil and math.floor(fy + px(16)) + h <= sh
    local fitsAbove = hy ~= nil and math.floor(hy - px(16) - h) >= 0
    local where = below and "under the feet" or (above and "over the head" or (foot and "at the screen's foot" or "over the character"))
    local f = math.floor
    local detail = "booth " .. f(x) .. "," .. f(y) .. " " .. f(w) .. "x" .. f(h) .. "; screen " .. f(sw) .. "x" .. f(sh)
        .. "; feet y " .. tostring(fy and f(fy)) .. ", head y " .. tostring(hy and f(hy)) .. "; " .. where
    check(whole, label .. ": the booth is whole on the screen", detail)
    -- at the screen's foot the booth is not clear of the character (it fits neither under the feet nor over the head, so
    -- its top comes up to the feet): the check says so instead of "clear", and the pictures show how close
    local atFoot = foot and not below and not above
    check(below or above or (foot and not fits and not fitsAbove),
        atFoot and (label .. ": at the screen's foot, as it fits neither under the feet nor over the head")
            or (label .. ": clear of the character (" .. where .. ")"), detail)
    if fits then check(below and math.abs(y - (fy + px(16))) <= 2, label .. ": 16u under the feet, where it fits", detail) end
    -- Build 519ffcb1e: at the screen's foot the booth is always on top (over the HUD's bottom row), anywhere else an
    -- ordinary window
    local top = nil
    pcall(function() top = d.javaObject:isAlwaysOnTop() end)
    check((top == true) == atFoot and (d._zedOnTop == true) == atFoot,
        label .. (atFoot and ": at the foot, always on top" or ": an ordinary window, not always on top"),
        "always on top " .. tostring(top) .. " (ZeD's mark " .. tostring(d._zedOnTop) .. "); " .. where)
    if atFoot then
        local bi, over, n = H.drawnOver(d)
        local real = {}
        for _, e in ipairs(over) do if not e.full then real[#real + 1] = e end end
        check(bi ~= nil and #real == 0, label .. ": nothing the game draws comes over the booth (the HUD's row under it)",
            "the booth " .. tostring(bi) .. " of " .. tostring(n) .. " in the game's list; drawn over it: " .. H.fmtOver(over))
    end
    return where
end
-- what the game draws over the booth. The game draws its list in order, the always-on-top ones after the rest, so an
-- element covers the booth when it is shown, overlaps it and comes after it (a whole-screen layer is listed as one)
function H.uiName(el, t)
    local nm = nil
    if type(t) == "table" then
        nm = t.Type or t.name or t.title
        local img = rawget(t, "image") or rawget(t, "texture") or rawget(t, "iconTexture")
        if img then
            pcall(function()
                local s = string.gsub(tostring(img:getName()), "\\", "/")
                nm = tostring(nm) .. " (" .. (string.match(s, "([^/]+)$") or s) .. ")"
            end)
        end
    end
    if not nm then nm = string.match(tostring(el), "([%w_]+)@") or "?" end
    return tostring(nm)
end
function H.drawnOver(d)
    local out = {}
    local ui = nil
    pcall(function() ui = UIManager.getUI() end)
    if not ui then return nil, out, 0 end
    local jo = d.javaObject
    local n = ui:size()
    local bi = nil
    for k = 0, n - 1 do
        local el = ui:get(k)
        local t = nil
        pcall(function() t = el:getTable() end)
        if t == d or el == jo then bi = k; break end
    end
    if not bi then return nil, out, n end
    local bTop = false
    pcall(function() bTop = jo:isAlwaysOnTop() == true end)
    local bx, by, bw, bh = d:getAbsoluteX(), d:getAbsoluteY(), d:getWidth(), d:getHeight()
    local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
    for k = 0, n - 1 do
        if k ~= bi then
            local el = ui:get(k)
            local vis, top, x, y, w, h = false, false, 0, 0, 0, 0
            pcall(function()
                vis = el:isVisible() == true
                top = el:isAlwaysOnTop() == true
                x, y, w, h = el:getAbsoluteX(), el:getAbsoluteY(), el:getWidth(), el:getHeight()
            end)
            local after = (top and not bTop) or (top == bTop and k > bi)
            if vis and after and w > 0 and h > 0 and x < bx + bw and x + w > bx and y < by + bh and y + h > by then
                local t = nil
                pcall(function() t = el:getTable() end)
                out[#out + 1] = { name = H.uiName(el, t), t = t, x = x, y = y, w = w, h = h, top = top, k = k,
                    full = w >= sw and h >= sh }
            end
        end
    end
    return bi, out, n
end
function H.fmtOver(list)
    local s = {}
    local f = math.floor
    for _, e in ipairs(list) do
        s[#s + 1] = e.name .. " " .. f(e.x) .. "," .. f(e.y) .. " " .. f(e.w) .. "x" .. f(e.h) .. " (list " .. e.k
            .. (e.top and ", on top" or "") .. (e.full and ", the whole screen" or "") .. ")"
    end
    return (#s > 0) and table.concat(s, "; ") or "nothing"
end
function H.size(d, label, strip)
    local L = DJ.layout(d)
    local k = L.k or 0
    local lid = DJ.lid()
    local s0 = strip and DJ.stripH() or 0
    local sw, sh = getPlayerScreenWidth(pn), getPlayerScreenHeight(pn)
    local root = (ZeD.Scale and ZeD.Scale.root and ZeD.Scale.root()) or 1
    local k0 = (ZeD.Px and ZeD.Px.k) and ZeD.Px.k(root) or math.max(1, math.floor(root + 0.5))
    local stepped = k < k0 and (X.w * (k + 1) > sw or X.h * (k + 1) + lid + s0 > sh)
    local f = math.floor
    local detail = f(d:getWidth()) .. "x" .. f(d:getHeight()) .. " at " .. tostring(k) .. "x (the scale's own " .. tostring(k0)
        .. ", root " .. string.format("%.2f", root) .. "); the lid " .. tostring(lid) .. (strip and (", the strip " .. tostring(s0)) or "")
        .. "; screen " .. f(sw) .. "x" .. f(sh)
    check(k >= 1 and math.abs(d:getWidth() - X.w * k) < 0.5 and math.abs(d:getHeight() - (lid + X.h * k + s0)) < 0.5,
        label .. ": the plate at a whole multiple with the close box's lid over it" .. (strip and " and the strip under it" or ""), detail)
    check(k == k0 or stepped, label .. ": the scale's own multiple, a step smaller only where it would not fit", detail)
    return k
end
function H.kids(d)
    local n, vis = 0, 0
    for _, c in pairs(d.children or {}) do
        if type(c) == "table" and c.isVisible then
            n = n + 1
            local v = false
            pcall(function() v = c:isVisible() end)
            if v then vis = vis + 1 end
        end
    end
    return n, vis
end

-- the pictures the deck draws, caught for a frame or two ---------------------------------------------------------
-- (the game names a picture by its whole path, with either slash; only the last folder and the file are kept: the
-- booth's "djbooth/booth.png", the mod's "DJBooth_..." files, and no user folder in the report)
function H.noteTex(t)
    local nm = "?"
    pcall(function() nm = tostring(t:getName()) end)
    nm = string.gsub(nm, "\\", "/")
    local short = string.match(nm, "([^/]+/[^/]+)$") or nm
    S.drawn[#S.drawn + 1] = short
end
function H.catchOn(d)
    S.drawn, S.cd = {}, d
    S.dtsOrig, S.dtOrig = rawget(d, "drawTextureScaled"), rawget(d, "drawTexture")
    local o1, o2 = d.drawTextureScaled, d.drawTexture
    d.drawTextureScaled = function(self, t, ...) H.noteTex(t); return o1(self, t, ...) end
    d.drawTexture = function(self, t, ...) H.noteTex(t); return o2(self, t, ...) end
end
function H.catchOff()
    local d = S.cd
    if not d then return end
    d.drawTextureScaled, d.drawTexture = S.dtsOrig, S.dtOrig
    S.cd = nil
end
function H.drawnSummary()
    local booth, mods, other = 0, 0, {}
    for _, nm in ipairs(S.drawn or {}) do
        if string.find(nm, "djbooth/", 1, true) then booth = booth + 1
        elseif string.find(nm, "DJBooth_", 1, true) then mods = mods + 1
        else other[#other + 1] = nm end
    end
    return booth, mods, other
end

-- QA's real pointer (release_check_mouse.ps1) ---------------------------------------------------------------------
function H.mouseReq(line)
    pcall(function() local fw = getFileWriter("zedqa_click_done.txt", true, false); fw:write(""); fw:close() end)
    pcall(function() local f = getFileWriter("zedqa_click.txt", true, false); f:write(line); f:close() end)
end
function H.mouseDone()
    local r = getFileReader("zedqa_click_done.txt", false)
    local l = r and r:readLine()
    if r then r:close() end
    return l ~= nil and string.find(l, "done", 1, true) ~= nil
end
-- a control's middle on the screen (the game's pixels)
function H.screenOf(d, id)
    local s = d and H.stopOf(d, id)
    if not s then return nil end
    local x, y = H.mid(s)
    return math.floor(d:getAbsoluteX() + x), math.floor(d:getAbsoluteY() + y)
end
-- one request: asked, its done waited for (9 s, else the pointer's checks are skipped), then ms for the game to take it
function H.cursor(lineFn, settleMs)
    step(1, function()
        S.mT, S.mDone = nil, nil
        if not (S.ok and S.mouse and S.d) then return end
        local l = lineFn()
        if not l then say("NOTE the real pointer: nowhere to go"); return end
        S.keys = {}
        S.mT = now()
        H.mouseReq(l)
        say("the real pointer: " .. l)
    end)
    step(1, function()
        if not S.mT then return end
        if H.mouseDone() then S.mDone = now(); return end
        if now() - S.mT < 9000 then return "wait" end
        S.mouse, S.mT = false, nil
        say("NOTE the real pointer never answered (no release_check_mouse.ps1): its checks are skipped")
    end)
    step(1, function()
        if not S.mDone then return end
        if now() - S.mDone < (settleMs or 400) then return "wait" end
    end)
end

-- one control with the mouse, at the deck's Music level, no floor: what the mod does with it ------------------------
function H.sweep1(d, id)
    local lvl = d.musicLevel or 0
    local a = DJ.anim(d)
    local n = tonumber(string.match(id, "_(%d)$") or "")
    local nm = tostring(DJ.nameOf(d, id))
    if string.find(id, "^drum_") or string.find(id, "^fx_") then
        local drum = string.find(id, "^drum_") ~= nil
        local want = drum and DRUM_KP[n + 1] or FX_KP[n + 1]
        local r = H.click(d, id)
        check(#r.keys == 1 and r.keys[1] == want and #r.world >= 1 and (a.sunk[id] or 0) > now()
            and H.shows(d, "pad_" .. (drum and "drum_" or "fx_") .. n),
            "C1. " .. id .. " (" .. nm .. ") plays the mod's key " .. want .. ", its sound, and sinks", H.fmt(r))
    elseif id == "disc_A" or id == "disc_B" then
        local s = (id == "disc_A") and 1 or 2
        local el = d.buttons.vynils[s]
        local ph0 = el.phase
        local r = H.click(d, id)
        check(#r.keys == 1 and r.keys[1] == 79 and el.phase ~= ph0 and a.scr[s] == 7,
            "C1. " .. id .. " (" .. nm .. "): a click on the record is the mod's scratch (its key 79, its disc turned over) and rocks it",
            H.fmt(r) .. "; the mod's disc " .. tostring(ph0) .. " -> " .. tostring(el.phase) .. "; rock " .. tostring(a.scr[s]))
    elseif string.find(id, "^mode_") then
        local need = MODE_LVL[n + 1]
        local sw = d.buttons.switch[n + 1]
        local r = H.click(d, id)
        if lvl < need then
            check(H.has(r.ui, "UI_DJBooth_ERROR") and not sw.active and not H.shows(d, "mode_" .. n),
                "C1. " .. id .. " (key " .. (n + 1) .. ", Music " .. need .. ") below its level: the mod's error sound, its lamp dark",
                H.fmt(r) .. "; the deck's Music " .. lvl)
        else
            check(sw.active and H.shows(d, "mode_" .. n), "C1. " .. id .. " switches its loop mode on (Music " .. lvl .. ")", H.fmt(r))
            H.click(d, id)
        end
    elseif string.find(id, "^bank_") then
        local el = DJ.target(d, id)
        local r = H.click(d, id)
        if not el then
            check(H.has(r.ui, "UI_DJBooth_ERROR") and #r.keys == 0, "C1. " .. id .. " with no loop mode on: the mod's error sound", H.fmt(r))
        else
            say("C1. " .. id .. " with a mode on: " .. H.fmt(r))
        end
    elseif id == "stop_loop" then
        local r = H.click(d, id)
        check(H.has(r.keys, 41) and H.has(r.ui, "JukeboxTurnOff") and DJ.memCount(d) == 0,
            "C1. STOP is the mod's Stop Loop (its key 41, its sound)", H.fmt(r))
    elseif id == "custom_loop" then
        local r = H.click(d, id)
        check(H.has(r.ui, "UI_DJBooth_ERROR") and not d.loopPlaying, "C1. CUSTOM with nothing recorded: the mod's error sound", H.fmt(r))
    elseif id == "rec_loop" then
        local sw = d.buttons.switch[5]
        local r = H.click(d, id)
        if lvl < 5 then
            check(H.has(r.ui, "UI_DJBooth_ERROR") and not sw.active and not H.shows(d, "rec"),
                "C1. REC below Music 5: the mod's error sound, REC dark", H.fmt(r) .. "; the deck's Music " .. lvl)
        else
            check(sw.active and H.shows(d, "rec"), "C1. REC records (Music " .. lvl .. ")", H.fmt(r))
            H.click(d, id)
        end
    elseif id == "speed_up" or id == "speed_down" then
        H.clearFlags()
        local sp = LS_DJBooth.speed or 0
        local r = H.click(d, id)
        local fail = LS_DJBooth.failstate == true
        local clicked = H.has(r.ui, "UIActivateButton")
        if id == "speed_down" then
            check(clicked and (fail or LS_DJBooth.keyDOWN == true), "C1. TEMPO down (" .. nm .. ") is the mod's slow down", H.flags() .. "; " .. H.fmt(r))
        else
            local up = sp == 4 or (sp >= 1 and lvl >= 6) or (sp == 1 and lvl >= 3)
            local ok = fail or (up and LS_DJBooth.keyUP == true) or ((not up) and LS_DJBooth.keyLEFTRIGHT == true and not LS_DJBooth.keyUP)
            check(clicked and ok, "C1. TEMPO up (" .. nm .. ") is the mod's " .. (up and "speed up"
                or ("song change (at speed " .. sp .. " with Music " .. lvl .. "; faster needs Music 3)")), H.flags() .. "; " .. H.fmt(r))
        end
    elseif string.find(id, "^track_") then
        local i, dir = string.match(id, "^track_(%d)_(%a+)$")
        i = tonumber(i) + 1
        H.clearFlags()
        local t0 = a.track[i]
        local r = H.click(d, id)
        local want = t0 + ((dir == "next") and 1 or -1)
        if want > 9 then want = 1 elseif want < 1 then want = 9 end
        local half = "track_" .. (i - 1) .. "_"
        local shown = (want == 1 and not H.shows(d, half .. t0)) or (want > 1 and H.shows(d, half .. want))
        check(LS_DJBooth.failstate == true or (LS_DJBooth.keyLEFTRIGHT == true and a.track[i] == want and shown and H.has(r.ui, "UIActivateButton")),
            "C1. " .. id .. " (" .. nm .. ") is the mod's song change and CD half " .. i .. " counts " .. t0 .. " -> " .. want,
            H.flags() .. "; the half reads " .. a.track[i] .. "; " .. H.fmt(r))
    elseif string.find(id, "^light_") then
        local sw = d.switchLight[LIGHT_KEYS[n + 1]]
        local r = H.click(d, id)
        if not d.switchLightInteract then
            check(H.has(r.ui, "UI_DJBooth_ERROR") and not sw.active and H.shows(d, "nofloor") and not H.shows(d, "light_" .. n),
                "C1. light rocker " .. (n + 1) .. " with no Disco Floor: the mod's error sound, every lamp red", H.fmt(r))
        else
            say("C1. light rocker " .. (n + 1) .. " with a floor: " .. H.fmt(r))
        end
    else
        check(false, "C1. " .. id .. " is a control this script knows")
    end
end

-- a TEMPO press after the mod's rest (its keys rest a few seconds after each change): the mod's speed and the digit
function H.tempo(id, wantFn, label, pic)
    step(1, H.waitFor(H.rested, 25000, "rest"))
    step(1, function()
        local d = H.need(label); if not d then return end
        if not S.rest then say("NOTE " .. label .. ": the mod's keys stayed at rest for 25 s") end
        S.spA = LS_DJBooth.speed
        S.spWant = wantFn(S.spA)
        H.clearFlags()
        S.tr = H.click(d, id)
        S.trFlags = H.flags()
    end)
    step(1, H.waitFor(function() return LS_DJBooth.speed == S.spWant end, 6000, "spd"))
    step(3, function()
        local d = H.need(label); if not d then return end
        check(S.spd and H.shows(d, "speed_" .. S.spWant) and (S.spA == S.spWant or not H.shows(d, "speed_" .. tostring(S.spA))),
            label .. ": the mod's speed " .. tostring(S.spA) .. " -> " .. tostring(LS_DJBooth.speed) .. ", the tempo digit reads " .. tostring(S.spWant),
            S.trFlags .. "; " .. H.fmt(S.tr) .. "; " .. H.state(d))
        if pic then shot(pic) end
    end)
end
-- a TRACK press after the mod's rest: the song changes (a new sound from the mod's action) and the half counts
function H.track(id, half, want, label, pic)
    step(1, H.waitFor(H.rested, 25000, "rest"))
    step(1, function()
        local d = H.need(label); if not d then return end
        local a = H.action()
        S.gs0, S.au0 = a and a.gameSound, a and a.audio
        H.clearFlags()
        S.tk = H.click(d, id)
        S.tkFlags = H.flags()
        S.tkHalf = DJ.anim(d).track[half]
    end)
    step(1, H.waitFor(function() local a = H.action(); return a ~= nil and a.gameSound ~= S.gs0 and a.gameSound ~= 0 end, 8000, "song"))
    step(3, function()
        local d = H.need(label); if not d then return end
        local a = H.action()
        check(S.song and S.tkHalf == want and H.shows(d, "track_" .. (half - 1) .. "_" .. want),
            label .. ": the mod changes the song and CD half " .. half .. " reads " .. want,
            S.tkFlags .. "; the song " .. tostring(S.au0) .. " -> " .. tostring(a and a.audio) .. "; the half " .. tostring(S.tkHalf) .. "; " .. H.fmt(S.tk))
        if pic then shot(pic) end
    end)
end

-- ============================================================================
-- 1. THE MOUSE, the deck at the save's Music level, no floor
-- ============================================================================
step(30, function()
    S.ok = p ~= nil and DJ ~= nil and X ~= nil and DJSoundboardOverlay ~= nil and PlayDJBoothAction ~= nil and LS_DJBooth ~= nil
    check(S.ok, "the game with ZeD's booth (punch 287) and the mod's DJ booth",
        "ZeD's booth " .. tostring(DJ ~= nil) .. ", its plate " .. tostring(X ~= nil) .. ", the mod's " .. tostring(DJSoundboardOverlay ~= nil and PlayDJBoothAction ~= nil))
    if not S.ok then return end
    S.err0 = H.errTotal()
    check(DJ.inZeD(), "ZeD looks after the deck (not in its safe mode)")
    check(DJSoundboardOverlay._zedDJ == true, "ZeD has the mod's deck")
    check(X.w == 776 and X.h == 358 and #X.hits == 41, "the plate is 776x358 with 41 controls", X.w .. "x" .. X.h .. ", " .. #X.hits)
    S.lvl0 = p:getPerkLevel(Perks.Music)
    say("the character's Music level " .. tostring(S.lvl0) .. "; the mod's moodles " .. tostring(p:getModData().LSMoodles ~= nil))
    local jd = JoypadState and JoypadState.players and JoypadState.players[pn + 1]
    S.realPad = jd ~= nil
    say("a controller joined to the character: " .. tostring(S.realPad))
    H.spyKeys()
    S.booth = H.place(1, 0, BOOTH)
    check(S.booth ~= nil, "a DJ booth by the character (the mod's " .. BOOTH .. ")")
    if not S.booth then S.ok = false; return end
    S.zoom0 = getCore():getZoom(pn)
    check(H.start(), "the mod's DJ playing queued (a slow track)", tostring(S.track))
end)
step(1, H.waitFor(function() return H.deck() ~= nil end, 8000, "up"))
step(30, function()
    if not S.ok then return end
    local d = H.deck()
    check(d ~= nil, "A1. playing the booth puts up ZeD's booth", d and (math.floor(d:getWidth()) .. "x" .. math.floor(d:getHeight())) or "no booth")
    if not d then S.ok = false; return end
    S.d = d
    say("A1. the mod's deck read Music " .. tostring(d.musicLevel) .. "; the character goes to Music 10 now (see the head)")
    S.lvlNow = H.setMusic(10)
    H.size(d, "A1", false)
    S.where = H.placement(d, "A1")
    local n, vis = H.kids(d)
    check(n > 50 and vis == 0, "A2. no mod art: the mod's pictures and buttons are all hidden", vis .. " of " .. n .. " shown")
    local st = DJ.stops(d)
    local none = {}
    for _, s in ipairs(st) do if not string.find(s.id, "^bank_") and not DJ.target(d, s.id) then none[#none + 1] = s.id end end
    check(#st == 41 and #none == 0, "A2. the booth's 41 controls, each with the mod's control behind it (the bank keys once a mode is on)",
        #st .. " controls; none behind: " .. H.join(none))
    local r = d._popClose
    local lid = DJ.lid()
    check(r ~= nil and r.w > 0 and r.x == 0 and r.y == 0 and r.y + r.h <= lid and (d._popCloseN or 0) >= 3,
        "A3. the close box is drawn at the booth's top left, in its lid over the plate",
        r and (r.x .. "," .. r.y .. " " .. r.w .. "x" .. r.h .. "; the lid " .. tostring(lid) .. "; drawn " .. tostring(d._popCloseN)) or "none")
    H.catchOn(d)
end)
step(2, function()
    H.catchOff()
    if not S.ok then return end
    local d = H.need("A2"); if not d then return end
    local booth, mods, other = H.drawnSummary()
    local base = 0
    for _, nm in ipairs(S.drawn or {}) do if string.find(nm, "djbooth/booth", 1, true) then base = base + 1 end end
    check(booth > 0 and base > 0 and mods == 0,
        "A2. two frames drawn: the booth's plate and its state pictures, none of the mod's art",
        booth .. " of the booth's (the plate " .. base .. " times), " .. mods .. " of the mod's; first " .. tostring(S.drawn[1]) .. "; other " .. H.join(other))
    H.plateRect(d)
    say("A2. the plate: " .. H.state(d))
    shot("booth_up")
    S.fr = { DJ.anim(d).frame[1], DJ.anim(d).frame[2] }
end)
step(1, H.waitMs(900))
step(1, function()
    local d = H.need("B1"); if not d then return end
    local a = DJ.anim(d)
    local turned = a.frame[1] ~= S.fr[1] and a.frame[2] ~= S.fr[2]
    check(turned and H.shows(d, "arm_0") and H.shows(d, "arm_1") and LS_DJBooth.failstate ~= true,
        "B1. both records turn while it plays, the arms down on them",
        "frames " .. S.fr[1] .. "," .. S.fr[2] .. " -> " .. a.frame[1] .. "," .. a.frame[2] .. "; " .. H.state(d))
    check(a.meter[1] > 0 or a.meter[2] > 0, "B1. the mixer's meters move", a.meter[1] .. "," .. a.meter[2])
    -- two zoom steps (out, unless the camera is already far out)
    S.zdir = (S.zoom0 < 1.75) and 1 or -1
    pcall(function() getCore():doZoomScroll(pn, S.zdir); getCore():doZoomScroll(pn, S.zdir) end)
end)
step(120, function()
    local d = H.need("D2"); if not d then return end
    local z = getCore():getZoom(pn)
    check(math.abs(z - S.zoom0) > 0.01, "D2. the camera zoomed", string.format("%.2f -> %.2f", S.zoom0, z))
    H.placement(d, "D2 zoomed " .. ((S.zdir > 0) and "out" or "in"))
    shot("booth_zoomed")
end)
step(1, function()
    pcall(function() getCore():doZoomScroll(pn, -S.zdir); getCore():doZoomScroll(pn, -S.zdir) end)
end)
step(120, function()
    local d = H.need("D2"); if not d then return end
    say(string.format("D2. zoom back %.2f (was %.2f)", getCore():getZoom(pn), S.zoom0))
    H.placement(d, "D2 zoomed back")
    S.ci, S.cgap = 0, 0
end)
-- W. a window opened over the booth (Build 519ffcb1e: where the booth is an ordinary window, at 4K, the Character
-- window covers it as before; at the screen's foot the booth stays on top of it). The Character window opens at its
-- own place (the top of the screen, left of the middle), so for the look it is moved down over the booth's left half,
-- clear of the character, and put back where it was before it closes.
-- (It is opened now, with the booth up, as a player opens it: a window already open when the booth went up is older
-- in the game's list and stays under the booth until it is clicked, the 4K run _287e. So one open is closed first.)
step(1, function()
    local d = H.need("W1"); if not d then return end
    S.cwWas = ZeD_CharacterWindow.isOpen(pn)
    if S.cwWas then pcall(ZeD_CharacterWindow.toggle, pn) end
end)
step(5, function()
    local d = H.need("W1"); if not d then return end
    check(not ZeD_CharacterWindow.isOpen(pn), "W1. the Character window closed before it opens over the booth",
        "open at the start " .. tostring(S.cwWas))
    pcall(ZeD_CharacterWindow.toggle, pn)
end)
step(20, function()
    local d = H.need("W1"); if not d then return end
    local cw = ZeD_CharacterWindow.getWindow(pn)
    check(cw ~= nil and cw:isVisible(), "W1. the Character window opens")
    if not cw then return end
    S.cw, S.cwXY = cw, { cw:getX(), cw:getY() }
    -- (its middle on the booth's middle, its top kept under the character's feet; it may hang off the screen's foot)
    local ny = math.floor(d:getY() + d:getHeight() / 2 - cw:getHeight() / 2)
    local fy = H.feet()
    if fy then ny = math.max(ny, math.floor(fy) + 8) end
    cw:setY(math.max(0, ny))
end)
step(20, function()
    local d = H.need("W1"); if not d then return end
    local cw = S.cw
    if not cw then return end
    local f = math.floor
    local ox = math.min(cw:getX() + cw:getWidth(), d:getX() + d:getWidth()) - math.max(cw:getX(), d:getX())
    local oy = math.min(cw:getY() + cw:getHeight(), d:getY() + d:getHeight()) - math.max(cw:getY(), d:getY())
    local _, over = H.drawnOver(d)
    local covers = false
    for _, e in ipairs(over) do if e.t == cw then covers = true end end
    local top = nil
    pcall(function() top = d.javaObject:isAlwaysOnTop() end)
    local fy = H.feet()
    local detail = "the window " .. f(cw:getX()) .. "," .. f(cw:getY()) .. " " .. f(cw:getWidth()) .. "x" .. f(cw:getHeight())
        .. " (its own place " .. f(S.cwXY[1]) .. "," .. f(S.cwXY[2]) .. "); over the booth " .. f(math.max(ox, 0)) .. "x" .. f(math.max(oy, 0))
        .. "; the booth always on top " .. tostring(top) .. "; drawn over the booth: " .. H.fmtOver(over)
    check(ox > 0 and oy > 0 and (fy == nil or cw:getY() > fy), "W1. the Character window over the booth's half, clear of the character", detail)
    if d._zedOnTop == true then
        check(not covers and top == true, "W1. at the screen's foot the booth stays on top of the Character window (always on top)", detail)
    else
        check(covers, "W1. the Character window opened over the booth covers it (the booth an ordinary window)", detail)
    end
    shot("char_window_over")
end)
step(1, function()
    local cw = S.cw
    if cw and S.cwXY then pcall(function() cw:setX(S.cwXY[1]); cw:setY(S.cwXY[2]) end) end
    if not S.cwWas and ZeD_CharacterWindow.isOpen(pn) then pcall(ZeD_CharacterWindow.toggle, pn) end
end)
step(10, function()
    local d = H.need("W1"); if not d then return end
    local cw = ZeD_CharacterWindow.getWindow(pn)
    local back = (not S.cwWas and cw == nil) or (S.cwWas and cw ~= nil and S.cwXY ~= nil
        and math.abs(cw:getX() - S.cwXY[1]) < 1 and math.abs(cw:getY() - S.cwXY[2]) < 1)
    check(back, "W1. the Character window back as it was (open at its own place, or closed)",
        "open at the start " .. tostring(S.cwWas) .. "; now " .. (cw and (math.floor(cw:getX()) .. "," .. math.floor(cw:getY())) or "closed"))
    S.cw = nil
end)
-- every control with the mouse, one every few frames
step(3, function()
    local d = H.need("C1"); if not d then return end
    S.cgap = S.cgap + 1
    if S.cgap < 4 then return "wait" end
    S.cgap = 0
    S.ci = S.ci + 1
    local st = DJ.stops(d)
    local s = st[S.ci]
    if s then
        local ok, e = pcall(H.sweep1, d, s.id)
        if not ok then check(false, "C1. " .. s.id .. " ran without an error", e) end
    end
    if S.ci < #st then return "wait" end
end)
step(1, H.waitMs(400))
step(1, function()
    local d = H.need("C1"); if not d then return end
    local down = {}
    for _, n in ipairs(H.spr(d)) do if string.find(n, "^pad_") then down[#down + 1] = n end end
    check(#down == 0, "C1. every pad came back up", #down == 0 and "none sunk" or table.concat(down, " "))
    -- a right click on a pad below Music 5 (the deck's level): the mod's recorder refuses
    local r1 = H.click(d, "drum_2", true)
    check(H.has(r1.ui, "UI_DJBooth_ERROR") and not d.buttons.switch[5].active and not H.shows(d, "rec"),
        "C3. a right click on a drum pad below Music 5: the mod's error sound, nothing records",
        H.fmt(r1) .. "; the deck's Music " .. tostring(d.musicLevel))
    -- (Build 519ffcb1e, the mod's way: its effects pads never record, so a right click there is silent)
    local r2 = H.click(d, "fx_2", true)
    check(r2.ok and #r2.keys == 0 and #r2.ui == 0 and #r2.world == 0 and not d.buttons.switch[5].active and not H.shows(d, "rec"),
        "C3. a right click on an effects pad below Music 5: silent, nothing records", H.fmt(r2))
    -- a scratch on record B, watched
    S.rk = { last = DJ.anim(d).frame[2], moves = 0, t = now() }
    local r = H.click(d, "disc_B")
    say("C2. record B scratched: " .. H.fmt(r))
end)
step(1, function()
    local d = H.need("C2"); if not d then return end
    local a = DJ.anim(d)
    if a.frame[2] ~= S.rk.last then S.rk.moves = S.rk.moves + 1; S.rk.last = a.frame[2] end
    if now() - S.rk.t < 600 then return "wait" end
    check(S.rk.moves >= 3 and a.scr[2] == 0, "C2. the scratch rocks record B back and forth, then it turns on",
        S.rk.moves .. " moves in 600 ms; the rock left " .. tostring(a.scr[2]))
end)
-- the close box: a press on it whose release never comes (outside the booth), then a click on Kick; then it closes
step(3, function()
    local d = H.need("X1"); if not d then return end
    local r = d._popClose
    if not (r and r.w and r.w > 0) then check(false, "X1. the close box has its place"); return end
    S.bx, S.by = math.floor(r.x + r.w / 2), math.floor(r.y + r.h / 2)
    local held = d:onMouseDown(S.bx, S.by)
    local hold1 = d._popCloseHeld == true
    local rr = H.click(d, "drum_0")
    check(held == true and hold1 and d._popCloseHeld == nil and H.has(rr.keys, 45) and H.up(d),
        "X1. a press on the close box, then a click on Kick: Kick plays and the booth stays (no hold left over)",
        "the box held " .. tostring(hold1) .. "; " .. H.fmt(rr))
    S.closing = d
    d:onMouseDown(S.bx, S.by)
    d:onMouseUp(S.bx, S.by)
end)
step(10, function()
    if not S.ok then return end
    check(not H.up(S.closing), "X2. a click on the close box closes the booth")
    say("X2. after the close box the playing goes on: " .. tostring(H.action() ~= nil) .. " (the mod's own Close is the same)")
    H.stopPlaying()
end)

-- ============================================================================
-- 2. THE MOUSE at Music 10, a Disco Floor by the booth
-- ============================================================================
step(30, function()
    if not S.ok then return end
    check(H.action() == nil, "S2. the first playing stopped")
    local lv = H.setMusic(10)
    check(lv == 10, "S2. the character's Music is 10 (it was " .. tostring(S.lvl0) .. ")", tostring(lv))
    -- a Disco Floor two tiles south, its master tile as the mod's Connect makes it (IsMainDF, Connected)
    S.floor = H.place(0, 2, FLOOR)
    local cn = nil
    if S.floor then
        pcall(function()
            local md = S.floor:getModData()
            md.IsMainDF = true
            md.Connected = { S.floor:getX(), S.floor:getY() }
            local pr = S.floor:getSprite():getProperties()
            if pr:has("CustomName") then cn = pr:get("CustomName") end
        end)
    end
    check(S.floor ~= nil and cn == "Disco Floor", "S2. a Disco Floor by the booth (the mod's " .. FLOOR .. ", its master tile)", tostring(cn))
    check(H.start(), "S2. the playing again")
end)
step(1, H.waitFor(function() return H.deck() ~= nil end, 8000, "up2"))
step(30, function()
    if not S.ok then return end
    local d = H.deck()
    check(d ~= nil, "S2. the booth is up again")
    if not d then S.ok = false; return end
    S.d = d
    check(d.musicLevel == 10, "S2. the mod's deck reads Music 10", tostring(d.musicLevel))
    check(d.switchLightInteract == true and not H.shows(d, "nofloor"), "S2. the mod found the floor: the light lamps are not red",
        "the mod's floor " .. tostring(d.switchLightInteract) .. "; " .. H.state(d))
end)
-- TEMPO up (the mod takes a key only once its keys are off their rest)
H.tempo("speed_up", function(sp) return (sp == 1) and 2 or sp end, "T1. TEMPO up")
-- the loop modes at the mod's levels: a Music 4 player (QA sets the deck's own musicLevel, the one the mod read)
step(3, function()
    local d = H.need("L1"); if not d then return end
    S.ml = d.musicLevel
    d.musicLevel = 4
    local r1 = H.click(d, "mode_1")
    local r2 = H.click(d, "mode_2")
    d.musicLevel = S.ml
    check(d.buttons.switch[2].active and H.shows(d, "mode_1") and H.has(r1.ui, "JukeboxTurnOn") and DJ.lcdText(d) == "DREAM:-" and H.shows(d, "lcd_DREAM:-"),
        "L1. at Music 4 key 2 (DREAM, Music 4) switches on: its lamp, the mod's sound, the LCD reads DREAM:-", H.fmt(r1) .. "; LCD " .. H.lcd(d))
    check(H.has(r2.ui, "UI_DJBooth_ERROR") and not d.buttons.switch[3].active and not H.shows(d, "mode_2"),
        "L1. at Music 4 key 3 (ELECTRO, Music 6) refuses: the mod's error sound, its lamp dark", H.fmt(r2))
end)
step(3, function()
    local d = H.need("L2"); if not d then return end
    local r0 = H.click(d, "mode_0")
    check(d.buttons.switch[1].active and not d.buttons.switch[2].active and H.shows(d, "mode_0") and not H.shows(d, "mode_1") and DJ.lcdText(d) == "DRUMS:-",
        "L2. key 1 switches to DRUMS (DREAM goes off), the LCD reads DRUMS:-", H.fmt(r0) .. "; LCD " .. H.lcd(d))
    for _, L in ipairs({ "A", "B", "C" }) do
        local r = H.click(d, "bank_" .. L)
        local want = BANK_KP[1][L]
        check(#r.keys == 1 and r.keys[1] == want and DJ.lcdText(d) == "DRUMS:" .. L and H.shows(d, "lcd_DRUMS:" .. L),
            "L2. BANK " .. L .. " plays the DRUMS loop " .. L .. " (the mod's key " .. want .. "), the LCD reads DRUMS:" .. L, H.fmt(r) .. "; LCD " .. H.lcd(d))
    end
    local rd = H.click(d, "bank_D")
    check(H.has(rd.ui, "UI_DJBooth_ERROR") and #rd.keys == 0 and DJ.lcdText(d) == "DRUMS:C",
        "L2. DRUMS has no D: the error sound, the LCD keeps DRUMS:C", H.fmt(rd) .. "; LCD " .. H.lcd(d))
end)
step(3, function()
    local d = H.need("L3"); if not d then return end
    H.click(d, "mode_1")
    local r = H.click(d, "bank_D")
    check(H.has(r.keys, BANK_KP[2].D) and DJ.lcdText(d) == "DREAM:D" and H.shows(d, "lcd_DREAM:D") and H.shows(d, "mode_1"),
        "L3. key 2 then BANK D: the DREAM loop D (the mod's key " .. BANK_KP[2].D .. "), the LCD reads DREAM:D", H.fmt(r) .. "; LCD " .. H.lcd(d))
    H.click(d, "mode_3")
    r = H.click(d, "bank_A")
    check(H.has(r.keys, BANK_KP[4].A) and DJ.lcdText(d) == "LOFI:A" and H.shows(d, "lcd_LOFI:A") and H.shows(d, "mode_3"),
        "L3. key 4 (LOFI, Music 8) then BANK A: the LOFI loop A (the mod's key " .. BANK_KP[4].A .. "), the LCD reads LOFI:A", H.fmt(r) .. "; LCD " .. H.lcd(d))
end)
step(3, function()
    local d = H.need("L4"); if not d then return end
    H.click(d, "mode_2")
    local on1 = d.buttons.switch[3].active and DJ.lcdText(d) == "ELECTRO:-"
    H.click(d, "mode_2")
    local off = (not d.buttons.switch[3].active) and DJ.lcdText(d) == nil and not H.shows(d, "mode_2")
    local offState = H.state(d)
    H.click(d, "mode_2")
    local r = H.click(d, "bank_B")
    check(on1 and off, "L4. key 3 on, then again: ELECTRO off (no lamp, the LCD blank), as the mod's own key", offState)
    check(H.has(r.keys, BANK_KP[3].B) and DJ.lcdText(d) == "ELECTRO:B" and H.shows(d, "lcd_ELECTRO:B") and H.shows(d, "mode_2"),
        "L4. key 3 then BANK B: the ELECTRO loop B (the mod's key " .. BANK_KP[3].B .. "), the LCD reads ELECTRO:B", H.fmt(r) .. "; LCD " .. H.lcd(d))
    shot("electro_b")
end)
-- the light rockers with a floor
step(3, function()
    local d = H.need("G1"); if not d then return end
    S.bmd = S.booth:getModData()
    local r = H.click(d, "light_3")
    check(d.switchLight.d.active and H.shows(d, "light_3") and S.bmd.LightStyle == "electronic1" and H.has(r.ui, "UI_Button_SELECT"),
        "G1. with a floor, rocker 4 (ELEC 1) lights and the booth's light style is the mod's electronic1 (what the floor shows)",
        H.fmt(r) .. "; style " .. tostring(S.bmd.LightStyle) .. "; " .. H.state(d))
    local r2 = H.click(d, "light_4")
    check(H.has(r2.ui, "UI_DJBooth_ERROR") and not d.switchLight.e.active and H.shows(d, "light_3") and not H.shows(d, "light_4"),
        "G1. another rocker straight after: the mod's error sound (its rest between changes), ELEC 1 stays lit",
        H.fmt(r2) .. "; the mod's rest " .. tostring(d.switchLightDelay))
end)
-- the floor's own state a moment after ELEC 1 (the mod's floor reads the booth's style on its own tick)
step(1, H.waitMs(2500))
step(1, function()
    if not (S.ok and S.floor) then return end
    local md = S.floor:getModData()
    S.fm1, S.fo1 = md.Mode, md.DFOnOff
    say("G1. the floor after ELEC 1 (the mod's own state): on " .. tostring(md.DFOnOff) .. ", mode " .. tostring(md.Mode)
        .. ", main light " .. tostring(md.MainLight))
end)
step(1, H.waitFor(function() local d = H.deck(); return d ~= nil and (d.switchLightDelay or 0) <= 0 end, 20000, "lrest"))
step(2, function()
    local d = H.need("G2"); if not d then return end
    local r = H.click(d, "light_1")
    check(d.switchLight.b.active and not d.switchLight.d.active and H.shows(d, "light_1") and not H.shows(d, "light_3")
        and S.bmd.LightStyle == "disco" and H.has(r.ui, "UI_Button_SELECT"),
        "G2. after the mod's rest, rocker 2 (DISCO) lights, ELEC 1 goes out, the style is disco",
        H.fmt(r) .. "; style " .. tostring(S.bmd.LightStyle) .. "; " .. H.state(d))
end)
step(1, H.waitMs(2500))
step(1, function()
    if not (S.ok and S.floor) then return end
    local md = S.floor:getModData()
    local power = nil
    pcall(function() power = S.floor:getSquare():haveElectricity() end)
    say("G3. the floor after DISCO (the mod's own state): on " .. tostring(md.DFOnOff) .. ", mode " .. tostring(md.Mode) .. ", main light "
        .. tostring(md.MainLight) .. "; its square has power " .. tostring(power))
    if S.fo1 == "on" and md.DFOnOff == "on" then
        check(md.Mode ~= nil and md.Mode ~= S.fm1, "G3. the floor's scheme follows the rocker: ELEC 1 then DISCO",
            tostring(S.fm1) .. " -> " .. tostring(md.Mode))
    else
        say("NOTE G3. the floor was not on both times (" .. tostring(S.fo1) .. ", " .. tostring(md.DFOnOff) .. "): its scheme not checked")
    end
end)
-- REC from a right click, a second loop from another drum pad (an effects pad records nothing), CUSTOM, STOP
step(3, function()
    local d = H.need("R1"); if not d then return end
    local r = H.click(d, "drum_0", true)
    check(d.buttons.switch[5].active and H.shows(d, "rec") and DJ.lcdText(d) == "REC" and H.shows(d, "lcd_REC")
        and DJ.memCount(d) == 1 and H.shows(d, "mem_1") and H.has(r.ui, "UI_Button_SELECT"),
        "R1. a right click on Kick records (the mod's Record Loop): REC lit, the LCD reads REC, MEMORY 1 lit",
        H.fmt(r) .. "; LCD " .. H.lcd(d) .. "; memory " .. DJ.memCount(d))
    shot("recording")
end)
step(1, H.waitMs(350))
step(1, function() local d = H.need("R1"); if d then S.rp1 = H.click(d, "drum_1") end end)
step(1, H.waitMs(350))
step(1, function() local d = H.need("R1"); if d then S.rp2 = H.click(d, "drum_3") end end)
step(1, H.waitMs(350))
step(1, function()
    local d = H.need("R1"); if not d then return end
    local r = H.click(d, "rec_loop")
    check(not d.buttons.switch[5].active and not H.shows(d, "rec") and DJ.memCount(d) == 1 and DJ.lcdText(d) == "ELECTRO:B",
        "R1. REC again stops the recording: REC out, MEMORY 1 stays lit, the LCD back to ELECTRO:B",
        H.fmt(r) .. "; LCD " .. H.lcd(d) .. "; memory " .. DJ.memCount(d))
    say("R1. played while recording: " .. H.fmt(S.rp1) .. " / " .. H.fmt(S.rp2))
end)
step(1, H.waitMs(400))
step(1, function()
    local d = H.need("R2"); if not d then return end
    -- an effects pad at Music 10 (Build 519ffcb1e, the mod's way: only drum hits go in its loop): silent, no REC
    local rf = H.click(d, "fx_0", true)
    check(rf.ok and #rf.keys == 0 and #rf.ui == 0 and #rf.world == 0 and not d.buttons.switch[5].active and not H.shows(d, "rec")
        and DJ.memCount(d) == 1,
        "R2. a right click on an effects pad (" .. tostring(DJ.nameOf(d, "fx_0")) .. ") at Music 10: silent, nothing records, MEMORY 1 alone",
        H.fmt(rf) .. "; LCD " .. H.lcd(d) .. "; memory " .. DJ.memCount(d))
    -- the second loop from another drum pad (one not sounded in this playing: the mod takes a lit pad as a stop)
    local r = H.click(d, "drum_2", true)
    local ok = check(d.buttons.switch[5].active and DJ.lcdText(d) == "REC" and DJ.memCount(d) == 2 and H.shows(d, "mem_2")
        and H.has(r.ui, "UI_Button_SELECT"),
        "R2. a right click on a drum pad (" .. tostring(DJ.nameOf(d, "drum_2")) .. ") records the second loop: REC lit, MEMORY 2 lit",
        H.fmt(r) .. "; LCD " .. H.lcd(d) .. "; memory " .. DJ.memCount(d))
    if not ok and not d.buttons.switch[5].active then
        -- (so the run goes on: the second loop from REC itself, the mod's own key)
        local r2 = H.click(d, "rec_loop")
        say("R2. (the run goes on) REC starts the second loop instead: " .. H.fmt(r2) .. "; REC " .. tostring(d.buttons.switch[5].active)
            .. ", memory " .. DJ.memCount(d))
    end
end)
step(1, H.waitMs(350))
step(1, function() local d = H.need("R2"); if d then S.rp3 = H.click(d, "drum_5") end end)
step(1, H.waitMs(350))
step(1, function()
    local d = H.need("R2"); if not d then return end
    local r = H.click(d, "rec_loop")
    check(not d.buttons.switch[5].active and DJ.memCount(d) == 2 and DJ.lcdText(d) == "ELECTRO:B",
        "R2. REC stops it: MEMORY 1 and 2 stay lit", H.fmt(r) .. "; LCD " .. H.lcd(d) .. "; memory " .. DJ.memCount(d))
end)
step(20, function()
    local d = H.need("R2"); if not d then return end
    -- the booth as the mockup shows it: ELECTRO:B, the tempo at 2, DISCO lit, MEMORY 1 and 2, the records turning
    say("R2. the plate like the mockup: " .. H.state(d))
    H.plateRect(d)
    shot("like_mockup")
end)
step(3, function()
    local d = H.need("R3"); if not d then return end
    local r = H.click(d, "custom_loop")
    S.cuT = now()
    check(d.loopPlaying == true and DJ.lcdText(d) == "CUSTOM" and H.shows(d, "lcd_CUSTOM"),
        "R3. CUSTOM plays the recordings: the LCD reads CUSTOM", H.fmt(r) .. "; LCD " .. H.lcd(d))
end)
step(1, H.waitFor(function()
    for _, k in ipairs(S.keys) do if type(k) == "number" and k >= 44 and k <= 51 then return true end end
    return false
end, 10000, "played"))
step(1, function()
    local d = H.need("R3"); if not d then return end
    local sunk = H.sunkSince(d, S.cuT)
    check(S.played and #sunk > 0, "R3. the recording plays back by itself: the mod's pad keys, and their pads sink",
        "keys " .. H.join(S.keys) .. "; sunk " .. H.join(sunk))
    shot("custom")
end)
step(3, function()
    local d = H.need("R4"); if not d then return end
    local r = H.click(d, "stop_loop")
    check((not d.loopPlaying) and DJ.memCount(d) == 0 and not H.shows(d, "mem_1") and not H.shows(d, "mem_2")
        and DJ.lcdText(d) ~= "CUSTOM" and H.has(r.keys, 41),
        "R4. STOP: the playback stops and the MEMORY lamps go out (the mod's Stop Loop)", H.fmt(r) .. "; LCD " .. H.lcd(d) .. "; memory " .. DJ.memCount(d))
end)
-- TEMPO: up to 3, down to 2, 1, then the house mix (4) when the mod has one
H.tempo("speed_up", function(sp) return (sp == 2) and 3 or sp end, "T2. TEMPO up", "tempo_3")
H.tempo("speed_down", function(sp) return (sp == 3) and 2 or sp end, "T3. TEMPO down")
H.tempo("speed_down", function(sp) return (sp == 2) and 1 or sp end, "T4. TEMPO down")
H.tempo("speed_down", function(sp)
    local a = H.action()
    if sp == 1 then return (a and a.housemix == 1) and 4 or 1 end
    return sp
end, "T5. TEMPO down from 1 (the house mix)")
-- TRACK: forward on the left half, then again during the mod's rest; back on the right half
-- (Dec 22 2026: the prelude's character is invisible, and the game starts no sound for an invisible character, so the
-- mod's gameSound stayed 0 and K1 and K3 failed with the booth fine. Visible for these steps, then back; no zombie attacks)
step(1, function() if S.ok and p:isInvisible() then S.unhid = true; p:setInvisible(false) end end)
H.track("track_0_next", 1, 2, "K1. TRACK forward on the left CD half")
step(1, function()
    local d = H.need("K2"); if not d then return end
    local a = H.action()
    S.gs1, S.pz = a and a.gameSound, a and a.keyPause
    H.clearFlags()
    S.k2 = H.click(d, "track_0_next")
    S.k2half = DJ.anim(d).track[1]
end)
step(1, H.waitMs(4000))
step(1, function()
    if not S.ok then return end
    local a = H.action()
    local same = a ~= nil and a.gameSound == S.gs1
    say("NOTE K2. TRACK forward again during the mod's rest (its keyPause " .. tostring(S.pz) .. "): the song "
        .. (same and "stayed" or "changed") .. ", the left half reads " .. tostring(S.k2half) .. "; " .. H.fmt(S.k2))
end)
H.track("track_1_prev", 2, 9, "K3. TRACK back on the right CD half", "tracks")
step(1, function() if S.unhid then S.unhid = nil; p:setInvisible(true) end end)
-- a miss: the mod's own fail flag (its dice set it now and then for Music 5 or less), set by QA
step(3, function()
    if not S.ok then return end
    local a = H.action()
    if not a then check(false, "M1. still playing"); S.ok = false; return end
    a.Failstate = true
end)
step(1, H.waitFor(function() return LS_DJBooth.failstate == true end, 15000, "missed"))
step(1, function()
    local d = H.need("M1"); if not d then return end
    S.mf = { DJ.anim(d).frame[1], DJ.anim(d).frame[2] }
    check(S.missed and H.shows(d, "fail") and not H.shows(d, "arm_0") and not H.shows(d, "arm_1"),
        "M1. a miss (the mod's fail sound plays): MISS lit, both arms up", H.state(d))
    local r = H.click(d, "drum_0")
    check(H.has(r.ui, "UI_DJBooth_ERROR") and #r.keys == 0, "M1. a pad during the miss: the mod's error sound, no beat", H.fmt(r))
    shot("miss")
end)
step(1, H.waitMs(700))
step(1, function()
    local d = H.need("M1"); if not d then return end
    local a = DJ.anim(d)
    check(LS_DJBooth.failstate ~= true or (a.frame[1] == S.mf[1] and a.frame[2] == S.mf[2]), "M1. the records stand still in the miss",
        "frames " .. S.mf[1] .. "," .. S.mf[2] .. " -> " .. a.frame[1] .. "," .. a.frame[2] .. "; the miss " .. tostring(LS_DJBooth.failstate))
end)
step(1, H.waitFor(function() return LS_DJBooth.failstate ~= true end, 45000, "recovered"))
step(30, function()
    local d = H.need("M2"); if not d then return end
    check(S.recovered and H.shows(d, "arm_0") and H.shows(d, "arm_1") and not H.shows(d, "fail"),
        "M2. the next song: MISS out, the arms down again", H.state(d))
end)
-- QA's real pointer: over a pad, a click, a right click, REC, the close box
H.cursor(function() local x, y = H.screenOf(S.d, "drum_6"); return x and ("move " .. x .. " " .. y) or nil end, 500)
step(1, function()
    if not (S.ok and S.mDone) then return end
    local d = H.need("Q1"); if not d then return end
    local over = false
    pcall(function() over = d:isMouseOver() end)
    local h = DJ.at(d, d:getMouseX(), d:getMouseY())
    check(over and h ~= nil and h.id == "drum_6", "Q1. the real pointer over CLAP: the booth has it (the hover wash on CLAP)",
        "over " .. tostring(over) .. ", under it " .. tostring(h and h.id))
    shot("hover")
end)
H.cursor(function() local x, y = H.screenOf(S.d, "drum_6"); return x and ("left " .. x .. " " .. y) or nil end, 400)
step(1, function()
    if not (S.ok and S.mDone) then return end
    local d = H.need("Q2"); if not d then return end
    check(H.has(S.keys, 50) and (DJ.anim(d).sunk.drum_6 or 0) > S.mT, "Q2. a real click on CLAP plays the mod's Clap (key 50) and sinks it",
        "keys " .. H.join(S.keys))
end)
H.cursor(function() local x, y = H.screenOf(S.d, "drum_7"); return x and ("right " .. x .. " " .. y) or nil end, 400)
step(1, function()
    if not (S.ok and S.mDone) then return end
    local d = H.need("Q3"); if not d then return end
    check(d.buttons.switch[5].active and DJ.lcdText(d) == "REC", "Q3. a real right click on OPEN HAT records: REC lit, the LCD reads REC", H.state(d))
end)
H.cursor(function() local x, y = H.screenOf(S.d, "rec_loop"); return x and ("left " .. x .. " " .. y) or nil end, 400)
step(1, function()
    if not (S.ok and S.mDone) then return end
    local d = H.need("Q3"); if not d then return end
    check(not d.buttons.switch[5].active, "Q3. a real click on REC stops it", H.state(d))
    S.closing = d
end)
H.cursor(function()
    local d = S.d
    local r = d and d._popClose
    if not r then return nil end
    return "left " .. math.floor(d:getAbsoluteX() + r.x + r.w / 2) .. " " .. math.floor(d:getAbsoluteY() + r.y + r.h / 2)
end, 500)
step(1, function()
    if not S.ok then return end
    if S.mDone then
        check(not H.up(S.d), "Q4. a real click on the close box closes the booth")
    else
        say("NOTE Q. no real pointer: the booth closes through its own mouse calls")
        local d = H.deck()
        if d and S.bx then d:onMouseDown(S.bx, S.by); d:onMouseUp(S.bx, S.by) end
    end
end)
step(10, function()
    if not S.ok then return end
    H.stopPlaying()
end)

-- ============================================================================
-- 3. THE PAD (Build's stand-in DJ.qaPad and the deck's own pad calls)
-- ============================================================================
step(30, function()
    if not S.ok then return end
    check(H.action() == nil, "S3. the second playing stopped")
    check(H.start(), "S3. the playing again (for the pad)")
end)
step(1, H.waitFor(function() return H.deck() ~= nil end, 8000, "up3"))
step(10, function()
    if not S.ok then return end
    local d = H.deck()
    check(d ~= nil, "S3. the booth is up again")
    if not d then S.ok = false; return end
    S.d = d
    if S.realPad then
        check(DJ.hasPad(d) and d._zedFoc ~= nil, "P0. the booth took the controller", tostring(d._zedFoc))
    else
        check(d._zedFoc == nil and not DJ.hasPad(d), "P0. no controller here: the booth takes none and the mouse works it", tostring(d._zedFoc))
    end
    DJ.qaPad = true
    d._zedFoc = nil
end)
step(20, function()
    local d = H.need("P0"); if not d then return end
    H.size(d, "P0", true)
    H.placement(d, "P0 with the strip")
    d:onJoypadDirRight()
end)
step(5, function()
    local d = H.need("P1"); if not d then return end
    local f = DJ.focused(d)
    check(f ~= nil and f.id == "drum_0", "P1. the first D-pad lands on Kick", tostring(f and f.id))
    local nm = f and DJ.nameOf(d, f.id)
    local want = getText("UI_DJBooth_Kickdrum")
    check(nm == want and want ~= "UI_DJBooth_Kickdrum", "P1. the strip names it in the mod's words", tostring(nm))
    local pr = {}
    for _, x in ipairs(DJ.prompts(d)) do pr[#pr + 1] = x.glyph .. " " .. x.label end
    local prs = table.concat(pr, ", ")
    check(prs == "A " .. ZeD.tr("UI_ZeD_Prompt_Press") .. ", X " .. getText("UI_DJBooth_LoopRecord") .. ", B " .. getText("UI_DJBooth_Close"),
        "P1. the prompts: A Press, X Record Loop, B Close", prs)
    shot("pad_kick")
end)
-- (a picture comes three frames after its step, so the walk below is a step of its own)
step(1, function()
    local d = H.need("P2"); if not d then return end
    -- every control named in the strip: the pads in the mod's words, the arrows in ZeD's
    local st = DJ.stops(d)
    local bad = {}
    for _, s in ipairs(st) do
        local got = DJ.nameOf(d, s.id)
        local n = tonumber(string.match(s.id, "_(%d)$") or "")
        local w = nil
        if string.find(s.id, "^drum_") then w = getText("UI_DJBooth_" .. DRUM_TX[n + 1])
        elseif string.find(s.id, "^fx_") then w = getText("UI_DJBooth_" .. FX_TX[n + 1])
        elseif string.find(s.id, "^track_") then w = ZeD.tr("UI_ZeD_DJ_Song")
        elseif s.id == "speed_up" then w = ZeD.tr("UI_ZeD_DJ_Faster")
        elseif s.id == "speed_down" then w = ZeD.tr("UI_ZeD_DJ_Slower") end
        if got == nil or got == "" or (w ~= nil and got ~= w) then bad[#bad + 1] = s.id .. " (" .. tostring(got) .. ")" end
    end
    check(#bad == 0, "P1. every control has its name for the strip (the pads the mod's words, the arrows ZeD's)",
        #bad == 0 and ("all " .. #st) or table.concat(bad, ", "))
    -- the D-pad from Kick reaches every control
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
    for i, s in ipairs(st) do if not seen[i] then missing[#missing + 1] = s.id end end
    check(#missing == 0, "P2. the D-pad reaches every control from Kick", #list .. " of " .. #st .. (#missing > 0 and (": not " .. table.concat(missing, ", ")) or ""))
    -- a walk
    local seq = { { "Right", 1, 0, "drum_1" }, { "Left", -1, 0, "drum_0" }, { "Down", 0, 1, "drum_4" }, { "Up", 0, -1, "drum_0" },
        { "Up", 0, -1, "disc_A" }, { "Down", 0, 1, "drum_2" } }
    local got, ok = {}, true
    for _, m in ipairs(seq) do
        if m[2] == 1 then d:onJoypadDirRight() elseif m[2] == -1 then d:onJoypadDirLeft()
        elseif m[3] == 1 then d:onJoypadDirDown() else d:onJoypadDirUp() end
        local g = DJ.focused(d)
        got[#got + 1] = m[1] .. " " .. tostring(g and g.id)
        if not (g and g.id == m[4]) then ok = false end
    end
    check(ok, "P2. the D-pad walks the plate: Right, Left, Down, Up, Up (the record), Down (the pad under its middle)", table.concat(got, ", "))
end)
-- the pad's mark on every control, never into the strip
step(3, function()
    local d = H.need("M3"); if not d then return end
    S.st = DJ.stops(d)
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
    S.markAt, S.markTick, S.markSeen = 1, 0, S.overlays
    d._zedFoc = 1
end)
step(2, function()
    if not S.ok then return end
    local d = H.deck()
    if not d then return end
    -- (waits for two redraws of the booth, not for two game frames: the interface is drawn less often than the game's
    -- frames, and one control of 41 went by between two redraws; Dec 22 2026)
    S.markTick = S.markTick + 1
    if S.overlays < S.markSeen + 2 and S.markTick < 60 then return "wait" end
    S.markTick, S.markSeen = 0, S.overlays
    if S.markAt < #S.st then
        S.markAt = S.markAt + 1
        d._zedFoc = S.markAt
        return "wait"
    end
end)
step(3, function()
    ZeD.Focus.mark, ZeD.Focus.drawOverlay = S.markOrig, S.ovOrig
    S.markOrig, S.ovOrig, S.markAt = nil, nil, nil
    local d = H.need("M3"); if not d then return end
    local L = DJ.layout(d)
    local hair = (ZeD.T and ZeD.T.hair) or 1
    local plateFoot = (L.oy or 0) + X.h * (L.k or 1)
    local limit = plateFoot - px(3) - hair
    local low, side, missing = {}, {}, {}
    local dw = d:getWidth()
    for i, s in ipairs(S.st) do
        local m = S.marks[i]
        if not m then missing[#missing + 1] = s.id
        else
            if m.y + m.h > limit + 0.5 then low[#low + 1] = s.id .. string.format(" ends at %d", math.floor(m.y + m.h)) end
            if m.x < 0 or m.x + m.w > dw then side[#side + 1] = s.id .. string.format(" %d to %d", math.floor(m.x), math.floor(m.x + m.w)) end
        end
    end
    check(#missing == 0, "M3. the pad's mark is drawn on every control", (#S.st - #missing) .. " of " .. #S.st
        .. (#missing > 0 and (": not " .. table.concat(missing, ", ")) or ""))
    check(#low == 0, "M3. no mark runs below the plate into the strip",
        (#low == 0) and ("all end by " .. math.floor(limit) .. ", the plate's foot " .. math.floor(plateFoot)) or table.concat(low, "; "))
    check(#side == 0, "M3. no mark runs past the booth's sides", (#side == 0) and "none" or table.concat(side, "; "))
    check(S.overlays > 0, "M3. the hand's pass runs on the booth (its overlay, after the controls draw)", S.overlays .. " passes")
end)
step(3, function()
    local d = H.need("P3"); if not d then return end
    local rA = H.padPress(d, "drum_0", Joypad.AButton)
    check(H.has(rA.keys, 45) and (DJ.anim(d).sunk.drum_0 or 0) > now(), "P3. A on Kick plays it and sinks it", H.fmt(rA))
end)
-- (the recorder takes a pad still lit as a stop: neither pad has sounded in this playing)
step(1, H.waitMs(600))
step(3, function()
    local d = H.need("P4"); if not d then return end
    local rX = H.padPress(d, "drum_1", Joypad.XButton)
    check(d.buttons.switch[5].active and DJ.lcdText(d) == "REC" and H.has(rX.ui, "UI_Button_SELECT"),
        "P4. X on a drum pad (" .. tostring(DJ.nameOf(d, "drum_1")) .. ") records: REC lit, the LCD reads REC", H.fmt(rX) .. "; LCD " .. H.lcd(d))
    local rA = H.padPress(d, "rec_loop", Joypad.AButton)
    check(not d.buttons.switch[5].active, "P4. A on REC stops it", H.fmt(rA))
    -- an effects pad (Build 519ffcb1e, the mod's way): no X prompt in the strip, and X there is silent with no REC
    local _, fm = H.stopOf(d, "fx_1")
    d._zedFoc = fm
    local pf = {}
    for _, x in ipairs(DJ.prompts(d)) do pf[#pf + 1] = x.glyph .. " " .. x.label end
    local pfs = table.concat(pf, ", ")
    local rF = H.padPress(d, "fx_1", Joypad.XButton)
    check(rF.ok and #rF.keys == 0 and #rF.ui == 0 and #rF.world == 0 and not d.buttons.switch[5].active and not H.shows(d, "rec")
        and pfs == "A " .. ZeD.tr("UI_ZeD_Prompt_Press") .. ", B " .. getText("UI_DJBooth_Close"),
        "P4. on an effects pad (" .. tostring(DJ.nameOf(d, "fx_1")) .. "): the prompts A Press, B Close (no X), and X is silent with no REC",
        "prompts " .. pfs .. "; " .. H.fmt(rF) .. "; LCD " .. H.lcd(d))
    if d.buttons.switch[5].active then H.padPress(d, "rec_loop", Joypad.AButton) end
    d._zedFoc = fm
    shot("pad_fx")
end)
-- (a picture comes three frames after its step: the loop key is a step of its own)
step(1, function()
    local d = H.need("P5"); if not d then return end
    local _, m = H.stopOf(d, "mode_0")
    d._zedFoc = m
    local pm = {}
    for _, x in ipairs(DJ.prompts(d)) do pm[#pm + 1] = x.glyph end
    local rX2 = H.padPress(d, "mode_0", Joypad.XButton)
    check(#rX2.keys == 0 and #rX2.ui == 0 and table.concat(pm, " ") == "A B" and not d.buttons.switch[1].active,
        "P5. on a loop key: no X prompt, and X does nothing", "prompts " .. table.concat(pm, " ") .. "; " .. H.fmt(rX2))
    local rA2 = H.padPress(d, "mode_0", Joypad.AButton)
    check(d.buttons.switch[1].active and H.shows(d, "mode_0") and DJ.lcdText(d) == "DRUMS:-", "P5. A on key 1 switches DRUMS on", H.fmt(rA2) .. "; LCD " .. H.lcd(d))
    local _, dk = H.stopOf(d, "disc_A")
    d._zedFoc = dk
end)
step(10, function()
    local d = H.need("P6"); if not d then return end
    local pr = {}
    for _, x in ipairs(DJ.prompts(d)) do pr[#pr + 1] = x.glyph .. " " .. x.label end
    say("P6. the pad on record A: " .. tostring(DJ.nameOf(d, "disc_A")) .. "; prompts " .. table.concat(pr, ", "))
    shot("pad_disc")
end)
step(1, function()
    local d = H.need("P6"); if not d then return end
    S.closing = d
    d:onJoypadDown(Joypad.BButton, nil)
end)
step(10, function()
    if not S.ok then return end
    check(not H.up(S.closing), "P6. B closes the booth")
    DJ.qaPad = nil
    H.stopPlaying()
end)

-- ============================================================================
-- 4. SAFE MODE FOR WINDOWS; the playing stops
-- ============================================================================
step(30, function()
    if not S.ok then return end
    check(H.action() == nil, "S4. the third playing stopped")
    check(H.start(), "S4. the playing again (for safe mode)")
end)
step(1, H.waitFor(function() return H.deck() ~= nil end, 8000, "up4"))
step(20, function()
    if not S.ok then return end
    local d = H.deck()
    check(d ~= nil, "S4. the booth is up again")
    if not d then S.ok = false; return end
    S.d = d
    local n, vis = H.kids(d)
    check(vis == 0 and DJ.inZeD(), "S4. ZeD's booth (the mod's pictures hidden)", vis .. " of " .. n .. " shown")
    local o = ZeD.Settings and ZeD.Settings.screenOptions and ZeD.Settings.screenOptions.windows
    S.winOpt = o
    if not o then check(false, "Z1. the windows switch in ZeD setup (screenOptions.windows)"); return end
    S.win0 = o:getValue()
    pcall(function() o:setValue(2) end)
    pcall(function() ZeD.Safe.reread() end)
end)
step(1, H.waitFor(function() return not DJ.inZeD() end, 5000, "safeOn"))
step(15, function()
    if not S.ok then return end
    local d = H.deck()
    if not d then check(false, "Z1. the deck is up in safe mode"); return end
    local n, vis = H.kids(d)
    local img = false
    pcall(function() img = d.DJSoundboardOverlayImage:isVisible() end)
    local f = math.floor
    -- (Dec 22 2026: Lifestyle 0.4.1.1 scales its deck and everything on it, d.lsS; before that there is no lsS. Its own
    -- size is 860 x DECK_H times that, and a button past the window's edge can not be clicked)
    local k = tonumber(d.lsS) or 1
    local dw, dh = d:getWidth(), d:getHeight()
    check(S.safeOn and n > 50 and vis == n and img and math.abs(dw - 860 * k) <= 2 and math.abs(dh - DJ.DECK_H * k) <= 2,
        "Z1. safe mode for windows gives back the mod's deck: all its pictures and buttons, its own size",
        "switch " .. tostring(S.winOpt and S.winOpt:getValue()) .. "; " .. vis .. " of " .. n .. " shown; " .. f(dw) .. "x" .. f(dh)
        .. " at " .. f(d:getX()) .. "," .. f(d:getY()) .. "; the mod's scale " .. string.format("%.2f", k))
    local out, btns = {}, 0
    for _, c in pairs(d:getChildren() or {}) do
        if c.internal and c:isVisible() then
            btns = btns + 1
            if c:getX() + c:getWidth() / 2 >= dw or c:getY() + c:getHeight() / 2 >= dh then out[#out + 1] = c.internal end
        end
    end
    check(btns > 0 and #out == 0, "Z1. every button of the mod's deck is inside its window (Close is one)",
        btns .. " buttons; outside: " .. H.join(out))
    -- (Build 519ffcb1e: in safe mode the mod's deck is an ordinary window, as the mod made it)
    local top = nil
    pcall(function() top = d.javaObject:isAlwaysOnTop() end)
    check(top == false and d._zedOnTop ~= true, "Z1. in safe mode the mod's deck is an ordinary window, not always on top",
        "always on top " .. tostring(top) .. " (ZeD's mark " .. tostring(d._zedOnTop) .. ")")
    H.catchOn(d)
end)
step(2, function()
    H.catchOff()
    if not S.ok then return end
    local booth = H.drawnSummary()
    check(booth == 0, "Z1. ZeD's plate is not drawn over the mod's deck", booth .. " of the booth's pictures drawn")
    shot("safe_mod_deck")
end)
step(1, function()
    if S.winOpt then pcall(function() S.winOpt:setValue(S.win0) end) end
    pcall(function() ZeD.Safe.reread() end)
end)
step(1, H.waitFor(function() return DJ.inZeD() end, 5000, "safeOff"))
step(15, function()
    local d = H.need("Z2"); if not d then return end
    local n, vis = H.kids(d)
    local k = DJ.layout(d).k or 0
    check(S.safeOff and vis == 0 and math.abs(d:getWidth() - X.w * k) < 0.5, "Z2. safe mode off again: ZeD's booth comes back",
        "switch " .. tostring(S.winOpt and S.winOpt:getValue()) .. "; " .. vis .. " of " .. n .. " shown; " .. math.floor(d:getWidth()) .. " wide at " .. k .. "x")
    H.placement(d, "Z2 back in ZeD")
    S.d4 = d
    shot("back_zed")
end)
step(1, function() H.stopPlaying() end)
step(20, function()
    if not S.ok then return end
    check(S.d4 ~= nil and not H.up(S.d4) and H.action() == nil, "E1. when the playing stops, the booth goes")
end)

-- the end (always: the hooks off, the booth and the floor away, the Music level and the windows switch back)
step(10, function()
    if S.unhid then S.unhid = nil; p:setInvisible(true) end
    H.catchOff()
    if S.markOrig then ZeD.Focus.mark = S.markOrig end
    if S.ovOrig then ZeD.Focus.drawOverlay = S.ovOrig end
    if DJ then DJ.qaPad = nil end
    if S.winOpt and S.win0 ~= nil then
        local v = nil
        pcall(function() v = S.winOpt:getValue() end)
        if v ~= S.win0 then pcall(function() S.winOpt:setValue(S.win0) end); say("the windows switch put back to " .. tostring(S.win0)) end
    end
    H.stopPlaying()
    local d = H.deck()
    if d then pcall(function() d:destroy() end) end
    H.unspyKeys()
    H.unplace(S.booth)
    H.unplace(S.floor)
    if S.lvl0 ~= nil then say("Music put back to " .. tostring(H.setMusic(S.lvl0)) .. " (was " .. tostring(S.lvl0) .. ")") end
    if S.zoom0 then
        local z = getCore():getZoom(pn)
        if math.abs(z - S.zoom0) > 0.01 then say(string.format("the zoom is %.2f, was %.2f", z, S.zoom0)) end
    end
    if not S.err0 then return end
    local e = H.errTotal()
    check(e == S.err0, "no new errors", tostring(S.err0) .. " -> " .. e)
end)

local frames, fin = 0, 0
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnRenderTick.Remove(tick); say("DONE") end
        return
    end
    -- a picture asked for in the last step: three frames on (the booth drawn with that step's clicks), then the next step
    if S.shotName then
        S.shotWait = (S.shotWait or 0) + 1
        if S.shotWait < 3 then return end
        local name = S.shotName
        S.shotName = nil
        pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
        say("shot " .. name)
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
