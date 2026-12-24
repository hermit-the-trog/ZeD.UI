-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_DJ.lua
-- ============================================================================
-- LIFESTYLE: HOBBIES' DJ DECK AS ZeD'S OWN GEAR: THE BOOTH (punch 284, piece 6, part 3; the booth, Dec 4 2026).
-- Client.
--
-- Playing a DJ booth puts up the mod's deck (DJSoundboardOverlay). Piece 6 (Dec 3 2026) kept the mod's art, placed
-- it clear of the character and gave it the pad. The booth (Hermit, Dec 4 2026: "can we mockup a new DJ booth for
-- Lifestyle support? in our own pixel graphic appliance plate look", then the mockup he passed, and "A record on
-- both decks.") replaces the mod's art: ZeD draws one plate, a black tolex road case holding two Audiotronique AT-120
-- turntables, the Audiotronique mixer with the Dennon CD controller under it, and on the case's lip the Rowland drum
-- pads, the Rowland sampler, the Yamada rhythm programmer and the light rockers. The plate, its state pictures and
-- its controls' boxes are generated (ZeDUI/mockups/make_dj_booth_v2.py, then "pack":
-- ModSupport/LifestyleHobbies_DJBoothPx.lua and media/textures/ZeD/physpx/djbooth/).
--
-- The mod's deck is still the one doing the work: its children (the discs, switches, buttons, pads, arrows, Close)
-- stay, hidden, and each control on the plate calls the matching one's own handler, so the mod's rules, sounds,
-- Music levels, misses and recorded loops are its own. The plate reads the mod's state each frame: the loop modes'
-- lamps, the sampler's LCD, REC and the MEMORY lamps, the tempo digit and the MISS lamp, the lit light rocker (every
-- lamp red without a Disco Floor). ZeD's own: the records turning while the booth plays (a scratch rocks one), the
-- tonearms down on them, each CD half's track number, the mixer's meters, a pad sunk while pressed.
--
-- Where it sits (piece 6): under the character's feet when it fits on the player's screen, else over the head, else
-- at the screen's foot; across, the middle. It follows the zoom. It is drawn at a whole multiple of its 1080p size,
-- a step smaller where the screen is too small for it.
-- The pad (piece 6): the deck takes the pad when it goes up; the D-pad walks the plate's controls (the Kick pad
-- first), A presses, X on a drum or effects pad records a loop (the mod's right click), B closes. ZeD's Controller
-- highlight marks the control, and a strip under the plate names it in the mod's words and shows the prompts.
-- The mouse: a click presses a control, a right click on a pad records a loop, the close box (top left, over the
-- case, as on every ZeD pop-out) closes.
-- In safe mode (windows) the deck is the mod's in full: its own art and children.
-- ============================================================================

local MOD_ID = "LifestyleHobbies"

-- Is the mod on? An id from getActivatedMods() can carry a leading backslash.
local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        local id = tostring(list:get(i)):gsub("^\\", "")
        if id == MOD_ID then return true end
    end
    return false
end
if not modOn() then return end

require "ZeD/ModSupport/LifestyleHobbies_DJBoothPx"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local DJ = ZeD.ModSupport.LifestyleDJ or {}
ZeD.ModSupport.LifestyleDJ = DJ

DJ.DECK_H = 320          -- (the mod's deck, in its own art: the height it is made at)
DJ.HEAD_Z = 0.62         -- (the top of the head above the feet, in floors: ZeD_ActionBar's measure)
DJ.TURN_MS = 227         -- (33 rpm: an eighth of a turn every 227 ms)
DJ.STEP_MS = 60          -- (a scratch's rock and the meters' step)
DJ.PAD_MS = 160          -- (a pad stays sunk this long after a press)
local U = { MARGIN = 16, STRIP_H = 24 }

-- ZeD's own words for the controls the mod names with an arrow (the rest are the mod's)
if ZeD.trDefaults then
    ZeD.trDefaults({
        UI_ZeD_DJ_Song = "Change the song",
        UI_ZeD_DJ_Faster = "Speed up",
        UI_ZeD_DJ_Slower = "Slow down",
    })
end

local function tr(key, ...) return ZeD.tr and ZeD.tr(key, ...) or key end
local function px(n) return (ZeD.T and ZeD.T.px) and ZeD.T.px(n) or n end
local function nowMs() return getTimestampMs and getTimestampMs() or 0 end
local function plateData() return ZeD.ModSupport.LifestyleDJPx end
local function rnd(n) if ZombRand then return ZombRand(n) end return math.random(0, n - 1) end
local function uiSound(name) pcall(function() getSoundManager():playUISound(name) end) end

--- The strip's height: 24u, or taller where its words or the pad's pictures need it (a small screen's large text
--- would otherwise run its letters and the buttons' circles past the strip's foot).
function DJ.stripH()
    local T, TM = ZeD.T, ZeD.TM
    local h = px(U.STRIP_H)
    if not (T and TM) then return h end
    local fh = 0
    for _, f in ipairs({ T.fontF2, T.fontF5 }) do
        if f then fh = math.max(fh, TM:getFontHeight(f)) end
    end
    -- (the pad's pictures are 13 px at the smallest; the prompts' box is the strip less 4u)
    return math.max(h, fh + px(6), 13 + px(4) + px(2))
end

--- Does the deck show its strip? (the pad in it, or QA's stand-in for one)
function DJ.showsStrip(deck) return DJ.hasPad(deck) or DJ.qaPad == true end

--- Is ZeD looking after the deck? (Safe mode for windows hands it back to the mod.)
function DJ.inZeD()
    if ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on("windows") then return false end
    return ZeD.T ~= nil and plateData() ~= nil
end

local function padOf(pn)
    return JoypadState and JoypadState.players and JoypadState.players[pn + 1] or nil
end

--- Does the deck hold the player's pad?
function DJ.hasPad(deck)
    local jd = padOf(deck.playerNum or 0)
    return jd ~= nil and jd.focus == deck
end

-- ---------------------------------------------------------------------------
-- WHERE IT SITS AND HOW BIG
-- ---------------------------------------------------------------------------
--- The deck's place on the player's screen: under the feet when it fits, else over the head, else the screen's
--- foot; across, the middle of the screen (the mod's). Returns x, y and true when it is the screen's foot.
function DJ.place(pn, chr, w, h)
    local l, t = getPlayerScreenLeft(pn), getPlayerScreenTop(pn)
    local sw, sh = getPlayerScreenWidth(pn), getPlayerScreenHeight(pn)
    local m = px(U.MARGIN)
    local x = l + math.floor((sw - w) / 2)
    local foot = t + sh - h
    if not chr then return x, foot, true end
    local ok, fy, hy = pcall(function()
        local cx, cy, cz = chr:getX(), chr:getY(), chr:getZ()
        return isoToScreenY(pn, cx, cy, cz), isoToScreenY(pn, cx, cy, cz + DJ.HEAD_Z)
    end)
    if not (ok and fy and hy) then return x, foot, true end
    local below = math.floor(fy + m)
    if below + h <= t + sh then return x, below end
    local above = math.floor(hy - m - h)
    if above >= t then return x, above end
    return x, foot, true
end

--- The room over the plate for the close box (the box and its gap, ZeD.Atoms.popCloseLid).
function DJ.lid()
    local A = ZeD.Atoms
    if A and A.popCloseLid then return A.popCloseLid() end
    return px(19)
end

--- The plate's whole multiple on this player's screen: the scale's own (ZeD.Px), a step smaller while the plate,
--- its lid and its strip would not fit across or down.
function DJ.kFor(pn, strip)
    local X = plateData()
    local sw, sh = getPlayerScreenWidth(pn), getPlayerScreenHeight(pn)
    local Sc = ZeD.Scale
    local P = ZeD.Px
    local root = (Sc and Sc.root and Sc.root()) or 1
    local k = (P and P.k) and P.k(root) or math.max(1, math.floor(root + 0.5))
    local extra = DJ.lid() + (strip and DJ.stripH() or 0)
    while k > 1 and (X.w * k > sw or X.h * k + extra > sh) do k = k - 1 end
    return k
end

-- ---------------------------------------------------------------------------
-- THE CONTROLS: the plate's boxes, each one calling the mod's own control
-- ---------------------------------------------------------------------------
local LIGHT_KEYS = { "a", "b", "c", "d", "e", "f" }
-- the plate's drum pads, in the plate's order, by the mod's pad names (its bBL list is in another order)
local DRUMS = { "Kickdrum", "ElecKickdrum", "SafariKick", "Snare", "ElecSnareDrum", "Snap", "Clap", "OpenHat" }
-- the plate's effects pads are the mod's bBR list in its own order (Rewind, Woosh, Impact, Crowd, War, Synth,
-- Airhorn, Sirens)
local ARROW_WORDS = { RIGHTLEFT = "UI_ZeD_DJ_Song", UP = "UI_ZeD_DJ_Faster", DOWN = "UI_ZeD_DJ_Slower" }

local function bt(deck) return deck.buttons or {} end

-- the mod's drum pad with this name: its bBL entry, found by the pointer text's key it was made with (kP)
local DRUM_KP = { ElecKickdrum = 44, Kickdrum = 45, SafariKick = 46, ElecSnareDrum = 47, Snare = 48, Snap = 49,
    Clap = 50, OpenHat = 51 }
local function drumEl(deck, n)
    local want = DRUM_KP[DRUMS[n + 1]]
    for _, el in ipairs(bt(deck).bBL or {}) do if el.kP == want then return el end end
    return nil
end

-- the loop mode last switched on (1 to 4): the one on, else the last one pressed
local function curMode(deck)
    for i = 1, 4 do
        local s = bt(deck).switch and bt(deck).switch[i]
        if s and s.active then return i end
    end
    return deck._zedLastMode
end

-- the mod's small loop key for a letter in a mode: the mode's keys in the mod's order are A, B, C (, D)
local function bankEl(deck, mode, letter)
    if not mode then return nil end
    local want = string.byte(letter) - string.byte("A") + 1
    local n = 0
    for _, el in ipairs(bt(deck).sB or {}) do
        if el.switch == mode then
            n = n + 1
            if n == want then return el end
        end
    end
    return nil
end

--- The mod's control behind a plate control: el (the mod's child) and how it is pressed: "click" (deck:onClick,
--- the mod's arrows), "up" (its own onMouseUp). nil for a bank key with no mode (or a letter its mode lacks).
function DJ.target(deck, id)
    local b = bt(deck)
    local s
    if id == "disc_A" then return b.vynils and b.vynils[1], "up" end
    if id == "disc_B" then return b.vynils and b.vynils[2], "up" end
    if id:find("^track_") then return b.arrows and b.arrows[1], "click" end
    if id == "speed_up" then return b.arrows and b.arrows[3], "click" end
    if id == "speed_down" then return b.arrows and b.arrows[4], "click" end
    if id == "stop_loop" then return b.sB and b.sB[1], "up" end
    if id == "custom_loop" then return b.sB and b.sB[17], "up" end
    if id == "rec_loop" then return b.switch and b.switch[5], "up" end
    s = id:match("^mode_(%d)$")
    if s then return b.switch and b.switch[tonumber(s) + 1], "up" end
    s = id:match("^bank_(%u)$")
    if s then return bankEl(deck, curMode(deck), s), "up" end
    s = id:match("^drum_(%d)$")
    if s then return drumEl(deck, tonumber(s)), "up" end
    s = id:match("^fx_(%d)$")
    if s then return b.bBR and b.bBR[tonumber(s) + 1], "up" end
    s = id:match("^light_(%d)$")
    if s then return deck.switchLight and deck.switchLight[LIGHT_KEYS[tonumber(s) + 1]], "up" end
    return nil
end

--- A plate control's name, in the mod's words (its pointer text) or ZeD's for the arrows.
function DJ.nameOf(deck, id)
    local el = DJ.target(deck, id)
    if not el and id:find("^bank_") then el = bankEl(deck, deck._zedLastMode or 1, id:sub(-1)) or bankEl(deck, 2, id:sub(-1)) end
    if type(el) ~= "table" then return nil end
    if el.internal and ARROW_WORDS[el.internal] then return tr(ARROW_WORDS[el.internal]) end
    local t = el.mouseovertext
    if t and t ~= "" then return tostring(t) end
    return nil
end

local function isPad(id) return id:find("^drum_") ~= nil or id:find("^fx_") ~= nil end
-- (only the drum pads record: the mod's loop keeps drum hits alone, and its effects pads never had a Record Loop)
local function isDrum(id) return id:find("^drum_") ~= nil end
DJ.records = isDrum

--- Press a plate control (record: a drum pad's right click or X, the mod's Record Loop). Returns true when it did
--- something (the mod's own error sound counts).
function DJ.act(deck, id, record)
    if record then
        if not isDrum(id) then return false end
        -- (the mod's right click on a drum pad runs its recorder on that pad: a pad still sounding stops a
        -- recording instead of starting one. The pad's own handler is the mod's, set on the pad itself: one other
        -- than its class's, since an ISImage inherits the game's empty onRightMouseUp, and the game's rawget
        -- answers with the class's too, Dec 21 2026)
        local el = DJ.target(deck, id)
        local cls = el and getmetatable(el)
        local own = el and el.onRightMouseUp or nil
        if own ~= nil and type(cls) == "table" and own == cls.onRightMouseUp then own = nil end
        local fn = own or deck.onMouseUpRecorder
        if not (el and fn) then return false end
        fn(el, 0, 0)
        return true
    end
    local el, how = DJ.target(deck, id)
    local fail = LS_DJBooth and LS_DJBooth.failstate
    if not el then
        if id:find("^bank_") then uiSound("UI_DJBooth_ERROR"); return true end
        return false
    end
    if how == "click" then
        uiSound("UIActivateButton")   -- (a click's own sound: the mod's arrows are buttons)
        if deck.onClick then deck:onClick(el) end
        if not fail then
            local i, dir = id:match("^track_(%d)_(%a+)$")
            if i then DJ.stepTrack(deck, tonumber(i) + 1, dir == "next" and 1 or -1) end
        end
        return true
    end
    if not el.onMouseUp then return false end
    el:onMouseUp(0, 0)
    local m = id:match("^mode_(%d)$")
    if m then deck._zedLastMode = tonumber(m) + 1 end
    if id == "disc_A" or id == "disc_B" then
        if not fail then DJ.scratch(deck, id == "disc_A" and 1 or 2) end
    elseif isPad(id) then
        DJ.sink(deck, id)
    end
    return true
end

-- ---------------------------------------------------------------------------
-- ZeD'S OWN MOTION: the records, the tracks, the meters, a pad sunk
-- ---------------------------------------------------------------------------
local function anim(deck)
    local a = deck._zedAnim
    if not a then
        a = { frame = { 0, 0 }, scr = { 0, 0 }, track = { 1, 1 }, meter = { 0, 0 }, lvl = { 0, 0 }, sunk = {},
              turnAt = 0, stepAt = 0 }
        deck._zedAnim = a
    end
    return a
end
DJ.anim = anim

--- Each CD half counts its own track, 1 to 9.
function DJ.stepTrack(deck, i, d)
    local a = anim(deck)
    local t = a.track[i] + d
    if t > 9 then t = 1 elseif t < 1 then t = 9 end
    a.track[i] = t
end

--- A scratch rocks the record: seven steps, back and forth.
function DJ.scratch(deck, s) anim(deck).scr[s] = 7 end

--- A pad sinks for a moment.
function DJ.sink(deck, id) anim(deck).sunk[id] = nowMs() + DJ.PAD_MS end

local function playing() return not (LS_DJBooth and LS_DJBooth.failstate) end

--- The motion to now: the records turn an eighth every TURN_MS while the booth plays, a scratch rocks a record each
--- STEP_MS, the meters move toward a level each STEP_MS (louder with the tempo).
function DJ.advance(deck, now)
    local a = anim(deck)
    local on = playing()
    if now - a.stepAt >= DJ.STEP_MS then
        a.stepAt = now
        for s = 1, 2 do
            if a.scr[s] > 0 then
                -- (an odd step forward, an even one back: the record rocks under the hand)
                local odd = math.floor(a.scr[s] / 2) * 2 ~= a.scr[s]
                local f = a.frame[s] + (odd and 1 or -1)
                if f > 7 then f = f - 8 elseif f < 0 then f = f + 8 end
                a.frame[s] = f
                a.scr[s] = a.scr[s] - 1
            end
        end
        for c = 1, 2 do
            local target = 0
            if on then target = 4 + rnd(6) + math.floor(((LS_DJBooth and LS_DJBooth.speed) or 0) / 2) end
            local v = math.floor(a.lvl[c] * 0.4 + target * 0.6 + 0.5)
            if v < 0 then v = 0 elseif v > 12 then v = 12 end
            a.lvl[c] = v
            a.meter[c] = v
        end
    end
    if on and now - a.turnAt >= DJ.TURN_MS then
        a.turnAt = now
        for s = 1, 2 do
            if a.scr[s] <= 0 then
                local f = a.frame[s] + 1
                if f > 7 then f = 0 end
                a.frame[s] = f
            end
        end
    end
end

-- ---------------------------------------------------------------------------
-- THE PLATE'S STATE: the sprites to lay over the base, read from the mod's deck
-- ---------------------------------------------------------------------------
-- the sampler LCD's text: REC while it records, CUSTOM while a recorded loop plays, the mode and its loop while a
-- mode is on, nothing (the plate's LOOP:-) otherwise
local function lcdText(deck)
    local X = plateData()
    local b = bt(deck)
    if b.switch and b.switch[5] and b.switch[5].active then return "REC" end
    if deck.loopPlaying then return "CUSTOM" end
    local m = nil
    for i = 1, 4 do if b.switch and b.switch[i] and b.switch[i].active then m = i end end
    if not m then return nil end
    local letter = "-"
    local keys = X.keys[m] or ""
    for j = 1, #keys do
        local el = bankEl(deck, m, keys:sub(j, j))
        if el and el.active then letter = keys:sub(j, j) end
    end
    return X.modes[m] .. ":" .. letter
end
DJ.lcdText = lcdText

-- the MEMORY lamps: the mod's own three (images sSI5 to sSI7: lit as a recording starts in that slot, dark after
-- Stop Loop or a miss, when its loops can no longer play)
local function memCount(deck)
    local n = 0
    local im = deck.images or {}
    for i = 5, 7 do
        local l = im["sSI" .. i]
        if type(l) == "table" and l.active then n = n + 1 end
    end
    return n
end
DJ.memCount = memCount

--- The sprite names to draw over the base, in order (the tonearms last: they lie over the records).
function DJ.sprites(deck, now, out)
    out = out or {}
    for i = #out, 1, -1 do out[i] = nil end
    local a = anim(deck)
    local b = bt(deck)
    local on = playing()
    local function add(n) out[#out + 1] = n end
    for s = 1, 2 do if a.frame[s] > 0 then add("label_" .. (s - 1) .. "_" .. a.frame[s]) end end
    local speed = LS_DJBooth and LS_DJBooth.speed or 0
    if on and speed >= 1 and speed <= 4 then add("speed_" .. speed) end
    if not on then add("fail") end
    for i = 1, 2 do if a.track[i] > 1 then add("track_" .. (i - 1) .. "_" .. a.track[i]) end end
    if a.meter[1] > 0 then add("meterL_" .. a.meter[1]) end
    if a.meter[2] > 0 then add("meterR_" .. a.meter[2]) end
    for i = 1, 4 do if b.switch and b.switch[i] and b.switch[i].active then add("mode_" .. (i - 1)) end end
    local lcd = lcdText(deck)
    if lcd then add("lcd_" .. lcd) end
    local mem = memCount(deck)
    if mem > 0 then add("mem_" .. mem) end
    if b.switch and b.switch[5] and b.switch[5].active then add("rec") end
    if not deck.switchLightInteract then add("nofloor")
    else
        for i = 1, 6 do
            local sw = deck.switchLight and deck.switchLight[LIGHT_KEYS[i]]
            if type(sw) == "table" and sw.active then add("light_" .. (i - 1)) end
        end
    end
    for id, untilMs in pairs(a.sunk) do
        if now < untilMs then
            local kind, n = id:match("^(%a+)_(%d)$")
            if kind then add("pad_" .. kind .. "_" .. n) end
        end
    end
    -- (the records turn while the booth plays: the arms are down on them)
    if on then add("arm_0"); add("arm_1") end
    return out
end

-- ---------------------------------------------------------------------------
-- LAYOUT: the panel holds the lid (the close box), the plate, and the strip while the pad is in it
-- ---------------------------------------------------------------------------
--- The plate's screen layout inside the deck: ox, oy (the plate's top left) and k.
function DJ.layout(deck)
    local L = deck._zedL
    if not L then L = {}; deck._zedL = L end
    return L
end

--- The plate's controls in panel pixels, for the pad's walk and the mouse: { id, x, y, w, h, record }.
function DJ.stops(deck)
    local X = plateData()
    local L = DJ.layout(deck)
    local k, ox, oy = L.k or 1, L.ox or 0, L.oy or 0
    if deck._zedStops and deck._zedStopsK == k and deck._zedStopsOy == oy then return deck._zedStops end
    local out = {}
    for _, h in ipairs(X.hits) do
        out[#out + 1] = { id = h.id, x = ox + h.x * k, y = oy + h.y * k, w = h.w * k, h = h.h * k, record = isDrum(h.id) }
    end
    deck._zedStops, deck._zedStopsK, deck._zedStopsOy = out, k, oy
    return out
end

--- Where the pad lands: the Kick pad, else the first control.
function DJ.landing(deck, stops)
    for i, st in ipairs(stops) do if st.id == "drum_0" then return i end end
    return (#stops > 0) and 1 or nil
end

-- the nearest control in a direction: first the ones in line with it, the closest; else centre to centre with
-- straight lines preferred (the playlists' and the car radio's way)
local function nearest(stops, cur, dx, dy)
    if not cur then return nil end
    local cx, cy = cur.x + cur.w / 2, cur.y + cur.h / 2
    local best, bestScore, line, lineAlong, lineAcross = nil, nil, nil, nil, nil
    for i, h in ipairs(stops or {}) do
        if h ~= cur then
            local hx, hy = h.x + h.w / 2, h.y + h.h / 2
            local along = (hx - cx) * dx + (hy - cy) * dy
            local across = math.abs((hx - cx) * dy) + math.abs((hy - cy) * dx)
            if along > 2 then
                local ov
                if dx ~= 0 then ov = math.min(cur.y + cur.h, h.y + h.h) - math.max(cur.y, h.y)
                else ov = math.min(cur.x + cur.w, h.x + h.w) - math.max(cur.x, h.x) end
                if ov > 0 and (not lineAlong or along < lineAlong or (along == lineAlong and across < lineAcross)) then
                    line, lineAlong, lineAcross = i, along, across
                end
                local score = along + across * 2.5
                if not bestScore or score < bestScore then best, bestScore = i, score end
            end
        end
    end
    return line or best
end
DJ.nearest = nearest

function DJ.focused(deck)
    local st = deck._zedStops
    return st and deck._zedFoc and st[deck._zedFoc] or nil
end

function DJ.move(deck, dx, dy)
    local st = DJ.stops(deck)
    local cur = DJ.focused(deck)
    if not cur then deck._zedFoc = DJ.landing(deck, st); return end
    local n = nearest(st, cur, dx, dy)
    if n then
        deck._zedFoc = n
        uiSound("UISelectListItem")
    end
end

--- A press on the focused control (record: X).
function DJ.press(deck, record)
    local st = DJ.focused(deck)
    if not st then return false end
    return DJ.act(deck, st.id, record)
end

--- The control under a point in panel pixels.
function DJ.at(deck, x, y)
    local st = DJ.stops(deck)
    for i = #st, 1, -1 do
        local h = st[i]
        if x >= h.x and x < h.x + h.w and y >= h.y and y < h.y + h.h then return h end
    end
    return nil
end

--- The pad's prompts for the focused control.
function DJ.prompts(deck)
    local st = DJ.focused(deck)
    local out = { { glyph = "A", label = tr("UI_ZeD_Prompt_Press") } }
    if st and st.record then out[#out + 1] = { glyph = "X", label = getText("UI_DJBooth_LoopRecord") } end
    out[#out + 1] = { glyph = "B", label = getText("UI_DJBooth_Close") }
    return out
end

-- ---------------------------------------------------------------------------
-- EACH FRAME: the mod's art hidden, the size, the place, the pad
-- ---------------------------------------------------------------------------
-- the mod's own pictures and buttons: hidden while ZeD draws the booth, shown again in safe mode
local function showMods(deck, show)
    if deck._zedModShown == show then return end
    deck._zedModShown = show
    for _, c in pairs(deck.children or {}) do
        if type(c) == "table" and c.setVisible then c:setVisible(show) end
    end
end
DJ.showMods = showMods

function DJ.tick(deck)
    local pn = deck.playerNum or 0
    showMods(deck, false)
    -- the first frame up: the pad for a player on one
    if not deck._zedInit then
        deck._zedInit = true
        if padOf(pn) and setJoypadFocus then setJoypadFocus(pn, deck) end
    end
    local X = plateData()
    local strip = DJ.showsStrip(deck)
    local k = DJ.kFor(pn, strip)
    local L = DJ.layout(deck)
    L.k, L.ox, L.oy = k, 0, DJ.lid()
    local w = X.w * k
    local h = L.oy + X.h * k + (strip and DJ.stripH() or 0)
    if deck.width ~= w then deck:setWidth(w) end
    if deck.height ~= h then deck:setHeight(h) end
    local st = DJ.stops(deck)
    if not deck._zedFoc and DJ.hasPad(deck) then deck._zedFoc = DJ.landing(deck, st) end
    local x, y, atFoot = DJ.place(pn, deck.character, w, h)
    if deck.x ~= x or deck.y ~= y then deck:setX(x); deck:setY(y) end
    DJ.onTop(deck, atFoot == true)
end

--- At the screen's foot the booth covers the HUD's bottom row: it stays over that row's buttons (always on top,
--- and put back at the end of the game's list once, as the journal book), and goes back to an ordinary window
--- when it sits clear of the HUD again (or in safe mode, the mod's deck as the mod made it).
-- (QA Dec 4 2026, 1280x800: a HUD button drew over the booth's ELEC 2 rocker)
function DJ.onTop(deck, want)
    if (deck._zedOnTop == true) == want then return end
    deck._zedOnTop = want
    pcall(function()
        deck:setAlwaysOnTop(want)
        if want then deck:addToUIManager() end
    end)
end

-- ---------------------------------------------------------------------------
-- DRAWING: the plate and its state, the pointer's wash, the close box (prerender); the mark and the strip (render)
-- ---------------------------------------------------------------------------
local _list, _cv = {}, {}
local _ready = {}
local _allReady = false
local function tex(name)
    local P = ZeD.Px
    local X = plateData()
    local path = X.texdir .. name .. ".png"
    if P and P.tex then return P.tex(path) end
    return getTexture and getTexture(path) or nil
end
local function texReady(t)
    if _ready[t] then return true end
    local ok, r = pcall(function() return t:isReady() end)
    if not ok or r then _ready[t] = true; return true end
    return false
end

function DJ.drawPlate(deck)
    local X = plateData()
    local L = DJ.layout(deck)
    local k, ox, oy = L.k or 1, L.ox or 0, L.oy or 0
    local base = tex(X.base)
    if not (base and texReady(base)) then return false end   -- (the whole booth waits for its picture)
    -- (and for every state picture, the first time: a lamp asked for first on the frame it lights would blink out
    -- for a frame or two while it loads; QA Dec 4 2026, REC and MEMORY 1 missing from one picture in four)
    if not _allReady then
        local all = true
        for _, s in pairs(X.sprites) do
            local t = tex(s.file)
            if t and not texReady(t) then all = false end
        end
        if not all then return false end
        _allReady = true
    end
    local now = nowMs()
    DJ.advance(deck, now)
    deck:drawTextureScaled(base, ox, oy, X.w * k, X.h * k, 1, 1, 1, 1)
    for _, n in ipairs(DJ.sprites(deck, now, _list)) do
        local s = X.sprites[n]
        local t = s and tex(s.file)
        if t then deck:drawTextureScaled(t, ox + s.x * k, oy + s.y * k, s.w * k, s.h * k, 1, 1, 1, 1) end
    end
    -- the pointer over a control: the library's hover wash
    local hv = ZeD.T.hover
    if hv and deck.isMouseOver and deck:isMouseOver() then
        local h = DJ.at(deck, deck:getMouseX(), deck:getMouseY())
        if h then deck:drawRect(h.x, h.y, h.w, h.h, hv.a or 0.2, hv.r, hv.g, hv.b) end
    end
    -- the close box, top left over the case (every ZeD pop-out's)
    if ZeD.Atoms and ZeD.Atoms.popCloseDraw then ZeD.Atoms.popCloseDraw(deck, 0, 0) end
    return true
end

local _fo = {}
function DJ.draw(deck)
    if not DJ.showsStrip(deck) then return end
    local T = ZeD.T
    local X = plateData()
    local L = DJ.layout(deck)
    local plateFoot = (L.oy or 0) + X.h * (L.k or 1)
    local st = DJ.focused(deck)
    if st and ZeD.Focus and ZeD.Focus.mark then
        _fo.win, _fo.pad, _fo.focused = deck, true, true
        -- (the mark stops at the plate's foot, clear of the strip; the corners look draws px(3) and a hair outside
        -- its box, the ants px(2), so the box ends that much higher)
        local my = st.y - px(2)
        local mh = math.max(px(4), math.min(st.y + st.h + px(2), plateFoot - px(3) - (T.hair or 1)) - my)
        ZeD.Focus.mark(deck, st.x - px(2), my, st.w + px(4), mh, _fo)
    end
    -- the strip: the control's name, then the pad's prompts
    local y, w, h = plateFoot, deck.width, DJ.stripH()
    local s2, bs = T.surf2, T.borderS
    deck:drawRect(0, y, w, h, 1, s2.r, s2.g, s2.b)
    deck:drawRect(0, y, w, T.hair or 1, bs.a or 1, bs.r, bs.g, bs.b)
    local x = px(10)
    local name = st and DJ.nameOf(deck, st.id) or nil
    if name then
        local f2 = T.fontF2
        local tc = T.textHead or T.text
        local room = math.floor(w / 2)
        local s = ZeD.Atoms.truncateText(name, f2, room)
        deck:drawText(s, x, y + math.floor((h - ZeD.TM:getFontHeight(f2)) / 2), tc.r, tc.g, tc.b, tc.a or 1, f2)
        x = x + ZeD.TM:MeasureStringX(f2, s) + px(16)
    end
    if ZeD.Molecules and ZeD.Molecules.drawGlyphPrompts then
        ZeD.Molecules.drawGlyphPrompts(deck, x, y, h, DJ.prompts(deck))
    end
    -- the mark's top part (the hand, the corners, the ants): the deck's overlay pass, as a HUD panel's
    if ZeD.Focus and ZeD.Focus.drawOverlay then ZeD.Focus.drawOverlay(deck, deck) end
end

-- ---------------------------------------------------------------------------
-- THE MOUSE
-- ---------------------------------------------------------------------------
function DJ.mouseDown(deck, x, y)
    local A = ZeD.Atoms
    if A and A.popCloseDown and A.popCloseDown(deck, x, y) then return true end
    local h = DJ.at(deck, x, y)
    deck._zedDown = h and h.id or nil
    return true
end

function DJ.mouseUp(deck, x, y)
    local A = ZeD.Atoms
    if A and A.popCloseUp then
        local closes, held = A.popCloseUp(deck, x, y)
        if closes then deck:onClick(deck.ok); return true end
        if held then return true end
    end
    local down = deck._zedDown
    deck._zedDown = nil
    local h = DJ.at(deck, x, y)
    if h and h.id == down then DJ.act(deck, h.id, false) end
    return true
end

function DJ.rightMouseUp(deck, x, y)
    local h = DJ.at(deck, x, y)
    if h then DJ.act(deck, h.id, true) end
    return true
end

-- the pad goes back to the character when the deck goes
function DJ.release(deck)
    local pn = deck.playerNum or 0
    local jd = padOf(pn)
    if jd and jd.focus == deck and setJoypadFocus then setJoypadFocus(pn, nil) end
end

-- ---------------------------------------------------------------------------
-- HOOKING THE MOD'S DECK
-- ---------------------------------------------------------------------------
local function wrap()
    local D = DJSoundboardOverlay
    if not D or D._zedDJ then return end
    D._zedDJ = true
    local base = ISPanelJoypad or {}
    local function origOf(name) return rawget(D, name) or base[name] end
    local oUpdate, oRender, oPre = origOf("update"), origOf("render"), origOf("prerender")
    local oGain, oDown = origOf("onGainJoypadFocus"), origOf("onJoypadDown")
    local oUp, oDn, oLeft, oRight = origOf("onJoypadDirUp"), origOf("onJoypadDirDown"), origOf("onJoypadDirLeft"), origOf("onJoypadDirRight")
    local oDestroy, oClose = origOf("destroy"), origOf("close")
    local oMDown, oMUp, oRUp = origOf("onMouseDown"), origOf("onMouseUp"), origOf("onRightMouseUp")
    local oRec = origOf("onRecordedLoop")
    D._zedOrig = { update = oUpdate, render = oRender, prerender = oPre, onGainJoypadFocus = oGain, onJoypadDown = oDown,
        destroy = oDestroy, close = oClose, onMouseDown = oMDown, onMouseUp = oMUp, onRightMouseUp = oRUp,
        onRecordedLoop = oRec }

    function D:update(...)
        if oUpdate then oUpdate(self, ...) end
        if DJ.inZeD() then DJ.tick(self)
        else
            showMods(self, true)
            DJ.onTop(self, false)
            -- (safe mode turned on with the booth up: the mod's deck at its own size, its pictures laid out on it)
            -- (with a large font the mod has made it larger, lsS times: at 860 its Close lay outside the panel and took no
            -- click. QA's hunt c46-B3, Dec 22 2026)
            local k = self.lsS or 1
            local mw, mh = math.floor(860 * k + 0.5), math.floor(DJ.DECK_H * k + 0.5)
            if self._zedInit and (self.width ~= mw or self.height ~= mh) then
                self:setWidth(mw); self:setHeight(mh)
            end
        end
    end
    function D:prerender(...)
        if not DJ.inZeD() then if oPre then return oPre(self, ...) end return end
        showMods(self, false)   -- (before the first update too: the mod's pictures never show over the booth)
        DJ.drawPlate(self)
    end
    function D:render(...)
        if oRender then oRender(self, ...) end
        if DJ.inZeD() then DJ.draw(self) end
    end
    function D:onMouseDown(x, y, ...)
        if not DJ.inZeD() then if oMDown then return oMDown(self, x, y, ...) end return end
        return DJ.mouseDown(self, x, y)
    end
    function D:onMouseUp(x, y, ...)
        if not DJ.inZeD() then if oMUp then return oMUp(self, x, y, ...) end return end
        return DJ.mouseUp(self, x, y)
    end
    function D:onRightMouseUp(x, y, ...)
        if not DJ.inZeD() then if oRUp then return oRUp(self, x, y, ...) end return end
        return DJ.rightMouseUp(self, x, y)
    end
    -- a recorded loop playing back presses its pad: the booth's pad sinks with it
    if oRec then
        function D:onRecordedLoop(num, ...)
            local r = oRec(self, num, ...)
            if DJ.inZeD() and num and not (LS_DJBooth and LS_DJBooth.failstate) then
                local el = bt(self).bBL and bt(self).bBL[num]
                for n = 0, 7 do if el and drumEl(self, n) == el then DJ.sink(self, "drum_" .. n) end end
            end
            return r
        end
    end
    -- (the mod's lit its Close for the pad; ZeD's mark is on the control instead)
    function D:onGainJoypadFocus(jd)
        if not DJ.inZeD() then if oGain then return oGain(self, jd) end return end
        if base.onGainJoypadFocus then base.onGainJoypadFocus(self, jd) end
        if not self._zedFoc then self._zedFoc = DJ.landing(self, DJ.stops(self)) end
    end
    function D:onJoypadDown(button, jd)
        if not DJ.inZeD() then if oDown then return oDown(self, button, jd) end return end
        if button == Joypad.AButton then DJ.press(self, false)
        elseif button == Joypad.XButton then DJ.press(self, true)
        elseif button == Joypad.BButton then self:onClick(self.ok) end
    end
    local function dir(o, dx, dy)
        return function(self, ...)
            if not DJ.inZeD() then if o then return o(self, ...) end return end
            DJ.move(self, dx, dy)
        end
    end
    D.onJoypadDirUp = dir(oUp, 0, -1)
    D.onJoypadDirDown = dir(oDn, 0, 1)
    D.onJoypadDirLeft = dir(oLeft, -1, 0)
    D.onJoypadDirRight = dir(oRight, 1, 0)
    function D:destroy(...)
        if oDestroy then oDestroy(self, ...) end
        DJ.release(self)
    end
    function D:close(...)
        if oClose then oClose(self, ...) end
        DJ.release(self)
    end
end
DJ.wrap = wrap

pcall(wrap)
if Events and Events.OnGameStart then Events.OnGameStart.Add(function() pcall(wrap) end) end

return DJ
