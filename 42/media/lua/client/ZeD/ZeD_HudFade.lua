-- ZeD-UI/42/media/lua/client/ZeD/ZeD_HudFade.lua
-- ============================================================================
-- THE HUD FADES WHEN LEFT ALONE. Client; a small module with no UI of its own.
--
-- Left alone for the time ZeD setup's "Fade when left alone" sets (10 seconds
-- by default, the director, Dec 3 2026), the watch, the belt, the moodles, the
-- hints, the action bar and the dashboard fade out over a second: just the
-- game. A use brings them back over a second: a moodle coming on or changing,
-- a right-click menu, the pointer resting where the belt sits, a controller's
-- belt and wheels. An open inventory holds them up (the director, Dec 4 2026).
--
-- The one thing to know: nothing is hidden and no draw returns early. Each
-- piece's prerender runs as before, with a stand-in for its Java element that
-- scales every draw's alpha (HF.run). So the layout, the parking of the game's
-- speed controls, the odometer and the moodle notices keep running at alpha 0.
-- The alpha is a pure function of the clock, so it is the same whatever the
-- frame rate, and every reader in a frame agrees.
--
-- See-through (punch 326, Hermit, Dec 22 2026: "adding opacity to the HUD
-- elements, toolbar, Moodles, all of that stuff"): the same path holds every
-- piece at the strength ZeD setup's HUD group sets, 100 to 40. The fade starts
-- from there. A see-through HUD still takes clicks: only the fade lets go.
-- ============================================================================

require "ZeD/ZeD_MouseTick"

ZeD = ZeD or {}
-- Reload-safe: loading this file twice reuses the table instead of wiping it.
ZeD.HudFade = ZeD.HudFade or {}
local HF = ZeD.HudFade

HF.FADE_MS = 1000   -- how long a fade out or in takes
HF.REST_MS = 500    -- how long the pointer rests where the belt sits before the HUD comes back
HF.REST_PX = 4      -- a pointer that stays within this many pixels is resting (a move past it starts the rest again)
HF.MENU_MS = 1500   -- a menu counts when the right button went down this recently (a held hotbar key's slot list does not)
if HF.PAD_MENU == nil then HF.PAD_MENU = true end   -- the pad's X menu wakes the HUD as a right-click does

HF._st = HF._st or {}            -- per player number 0 to 3: { a0, t0, last, inv, menu, menuAt, why, whyAt }
HF._ptr = HF._ptr or { armed = false }   -- the first player's pointer: x, y, armed, target, since
HF._holds = HF._holds or {}      -- HF.hold's ids that are on
HF._wrapped = HF._wrapped or {}  -- "Class.method" -> the wrapper HF.wrapAll put there (so it never wraps twice)
HF._origs = HF._origs or {}      -- "Class.method" -> the method it wraps

-- ----------------------------------------------------------------------------
-- Small helpers
-- ----------------------------------------------------------------------------
local function clock() return getTimestampMs() end

local function pnOf(pn)
    if type(pn) ~= "number" or pn < 0 or pn > 3 then return 0 end
    return pn
end

-- o:name(...) through pcall, for a Lua element or a Java object alike (the game's Java side can throw; pcall turns
-- a crash into a nil we can test)
local function callRaw(o, name, ...) return o[name](o, ...) end
local function call(o, name, ...)
    if o == nil then return nil end
    local ok, v = pcall(callRaw, o, name, ...)
    if ok then return v end
    return nil
end

-- a frame's error printed once per message, not once a frame (not ZeD.logOnce: that one counts toward safe mode's
-- watchdog, and a fade that fails must not hand the screens back to vanilla)
local logSeen, logCount = {}, 0
local function logOnce(where, err)
    local k = tostring(where) .. "|" .. tostring(err)
    if logSeen[k] or logCount >= 50 then return end
    logSeen[k] = true
    logCount = logCount + 1
    print("[ZeD] HudFade " .. tostring(where) .. ": " .. tostring(err))
end

-- ----------------------------------------------------------------------------
-- The timer and the alpha
-- ----------------------------------------------------------------------------
-- A player's state, made on first use with the HUD shown. (Never from 0: the game's clock is in epoch milliseconds.)
local function stOf(pn, now)
    local st = HF._st[pn]
    if st == nil then
        st = { a0 = 1, t0 = now, last = now, inv = false, menu = false }
        HF._st[pn] = st
    end
    return st
end

-- The alpha at the clock's now, d the delay in ms (0: Off). Rising from a0 since a wake at t0; falling once left
-- alone for d since the last use; the lower of the two.
local function alphaAt(st, now, d)
    local a = st.a0 + (now - st.t0) / HF.FADE_MS
    if a > 1 then a = 1 end
    if d > 0 then
        local down = 1 - (now - st.last - d) / HF.FADE_MS
        if down < a then a = down end
    end
    if a < 0 then a = 0 end
    return a
end

-- The setting's delay in ms; 0 (Off) when the setting is missing or reads wrong.
local function readDelay()
    local S = ZeD.Settings
    if type(S) ~= "table" then return 0 end
    local f = S.hudFadeSeconds
    if type(f) ~= "function" then return 0 end
    local ok, v = pcall(f)
    if not ok or type(v) ~= "number" or v <= 0 then return 0 end
    return v * 1000
end
-- the delay the tick read this frame (before the first tick: read now)
local function curDelay()
    local d = HF._delay
    if d == nil then return readDelay() end
    return d
end

-- See-through for the HUD: how strong a piece that is all there is drawn, 0.4 to 1; 1 when the setting is missing or
-- reads wrong. Read once a frame, as the delay is.
local function readCap()
    local S = ZeD.Settings
    if type(S) ~= "table" or type(S.hudSee) ~= "function" then return 1 end
    local ok, v = pcall(S.hudSee)
    if not ok or type(v) ~= "number" or v >= 100 then return 1 end
    if v < 40 then v = 40 end
    return v / 100
end
local function curCap()
    local c = HF._cap
    if c == nil then return readCap() end
    return c
end

-- A wake: once it has begun to fade, the fade in starts from the alpha there is now, so a wake mid-fade never jumps.
-- A fade in already under way goes on as it is (a hold wakes every frame: starting it again each frame would add up
-- the rounding).
local function wakeSt(st, now, d, why)
    if d > 0 then
        local rise = st.a0 + (now - st.t0) / HF.FADE_MS
        local down = 1 - (now - st.last - d) / HF.FADE_MS
        if down < rise then
            if down < 0 then down = 0 elseif down > 1 then down = 1 end
            st.a0, st.t0 = down, now
        end
    else
        st.a0, st.t0 = 1, now
    end
    st.last = now
    st.why, st.whyAt = why or "wake", now
end

--- Bring player pn's HUD back (why: a word for QA, read back with HF.why).
function HF.wake(pn, why)
    pn = pnOf(pn)
    local now = clock()
    wakeSt(stOf(pn, now), now, curDelay(), why)
end

--- Player pn's HUD alpha now, 0 to 1: the fade's (1 while it is Off) times See-through's.
function HF.alpha(pn)
    local d, c = curDelay(), curCap()
    if d <= 0 then return c end
    local now = clock()
    return alphaAt(stOf(pnOf(pn), now), now, d) * c
end

--- True while player pn's HUD takes clicks and hovers: Off, or at least half shown. Both ways: fading out it lets go
--- at half, and a wake from faded takes clicks only once it is back up to half (half a second), so a click meant for
--- the world never lands on a piece that is still all but invisible. (The rest where the belt sits does not ask this.)
--- See-through does not count: a HUD the player set to 40 takes clicks as a solid one does.
function HF.live(pn)
    local d = curDelay()
    if d <= 0 then return true end
    local now = clock()
    return alphaAt(stOf(pnOf(pn), now), now, d) >= 0.5
end

--- QA and the gallery: while any hold is on, every player's HUD is woken every frame.
function HF.hold(id, on)
    if on then HF._holds[id or "?"] = true else HF._holds[id or "?"] = nil end
end

--- QA: player pn's HUD as if it had been left alone ms ago.
function HF.debugIdle(pn, ms)
    pn = pnOf(pn)
    local now = clock()
    local st = stOf(pn, now)
    st.a0, st.t0, st.last = 1, now - (ms or 0), now - (ms or 0)
    st.menu = false
end

--- QA: the last thing that woke player pn's HUD, and when (nil before any).
function HF.why(pn)
    local st = HF._st[pnOf(pn)]
    if st == nil then return nil, nil end
    return st.why, st.whyAt
end

-- ----------------------------------------------------------------------------
-- The pieces
-- ----------------------------------------------------------------------------
-- (every read is guarded with type(x) == "function" or "table", never a truth test: a QA sim may stand any of
-- these in with a callable table)
local function beltOf(pn)
    local B = ZeD.Belt
    if type(B) ~= "table" or type(B._huds) ~= "table" then return nil end
    local h = B._huds[pn]
    if type(h) ~= "table" then return nil end
    return h
end
local function dashOf(pn)
    local D = ZeD.Dashboard
    if type(D) ~= "table" or type(D.getInstance) ~= "function" then return nil end
    local ok, d = pcall(D.getInstance, pn)
    if ok and type(d) == "table" then return d end
    return nil
end
local function watchOf()
    local W = ZeD.Watch
    if type(W) ~= "table" or type(W.getInstance) ~= "function" then return nil end
    local ok, w = pcall(W.getInstance)
    if ok and type(w) == "table" then return w end
    return nil
end
local function moodlesOf(pn)
    local M = ZeD.Moodles
    if type(M) ~= "table" or type(M._layers) ~= "table" then return nil end
    local L = M._layers[pn]
    if type(L) ~= "table" then return nil end
    return L
end
local function fieldOf(mod, name)
    if type(mod) ~= "table" then return nil end
    local v = rawget(mod, name)
    if type(v) ~= "table" then return nil end
    return v
end

local function put(out, n, el)
    if el == nil then return n end
    out[n + 1] = el
    return n + 1
end
-- The pieces player pn's fade stops taking the pointer, into out[1..n]; returns n. The belt and the dash first.
local function tracked(pn, out)
    local n = put(out, 0, beltOf(pn))
    n = put(out, n, dashOf(pn))
    n = put(out, n, moodlesOf(pn))
    if pn == 0 then
        n = put(out, n, watchOf())
        n = put(out, n, fieldOf(ZeD.ErrorBox, "_note"))
        n = put(out, n, fieldOf(ZeD.ErrorBox, "_marker"))
        n = put(out, n, fieldOf(ZeD.MessagesWindow, "dashNote"))
        n = put(out, n, fieldOf(ZeD.SplitSpeed, "_instance"))
    end
    for i = n + 1, #out do out[i] = nil end
    return n
end
local TR = {}   -- tracked()'s list, used again each time (no table a frame)

local function shown(el) return call(el, "getIsVisible") == true end
local function over(el) return call(el, "isMouseOver") == true end

local function playerOf(pn)
    if type(getSpecificPlayer) ~= "function" then return nil end
    local ok, p = pcall(getSpecificPlayer, pn)
    if not ok or p == nil then return nil end
    if call(p, "isDead") == true then return nil end
    return p
end

-- ----------------------------------------------------------------------------
-- The holds: each wakes the player every frame while it lasts
-- ----------------------------------------------------------------------------
local function anyHold()
    for _, on in pairs(HF._holds) do
        if on then return true end
    end
    return false
end

-- A window counts while it is shown and not rolled up (the director, Dec 4 2026: a rolled-up window counts as closed).
local function windowUp(w)
    if type(w) ~= "table" then return false end
    return shown(w) and not w.windowShaded
end
local function pageUp(pg)
    if pg == nil then return false end
    return call(pg, "getIsVisible") == true and not pg.isCollapsed
end
local function getterOf(cls)
    if type(cls) ~= "table" or type(cls.getWindow) ~= "function" then return nil end
    return cls.getWindow
end
-- Player pn's inventory is open: ZeD's Character or World window for a player who has them, else the game's own
-- inventory or loot page.
local function inventoryUp(pn)
    local zedWins = type(ZeD.windowsFor) == "function" and ZeD.windowsFor(pn) == true
    if zedWins and type(ZeD.Safe) == "table" and type(ZeD.Safe.on) == "function" and ZeD.Safe.on("windows") == true then
        zedWins = false
    end
    if zedWins then
        local g = getterOf(ZeD_CharacterWindow)
        if g then
            local ok, w = pcall(g, pn)
            if ok and windowUp(w) then return true end
        end
        g = getterOf(ZeD_WorldWindow)
        if g then
            local ok, w = pcall(g, pn)
            if ok and windowUp(w) then return true end
        end
        return false
    end
    if type(getPlayerInventory) == "function" then
        local ok, pg = pcall(getPlayerInventory, pn)
        if ok and pageUp(pg) then return true end
    end
    if type(getPlayerLoot) == "function" then
        local ok, pg = pcall(getPlayerLoot, pn)
        if ok and pageUp(pg) then return true end
    end
    return false
end

local function padMode(pn)
    local I = ZeD.Input
    local Dt = type(I) == "table" and I.Detector or nil
    if type(Dt) ~= "table" or type(Dt.getMode) ~= "function" then return false end
    local ok, m = pcall(Dt.getMode, pn)
    return ok and m == "gamepad"
end

-- why player pn's HUD is held up this frame, or nil
local function holdWhy(pn, st, now)
    if anyHold() then return "hold" end
    -- a ZeD wheel open (D.open: the D-pad wheels, Select and the quick chords)
    local DW = ZeD.DpadWheels
    if type(DW) == "table" and type(DW.state) == "table" and DW.state[pn] ~= nil then return "wheel" end
    local belt = beltOf(pn)
    if belt then
        if rawget(belt, "_gp") ~= nil then return "belt" end   -- the belt in pad mode (B.focus)
        local o = rawget(belt, "_out")
        if type(o) == "table" and o.active then return "drag" end   -- an item dragged off the belt
    end
    local dash = dashOf(pn)
    if dash then
        local I = ZeD.Input
        local F = type(I) == "table" and I.Focus or nil
        if type(F) == "table" and type(F.getFocusedWindow) == "function" then
            local ok, w = pcall(F.getFocusedWindow, pn)
            if ok and w == dash then return "dash" end
        end
    end
    if pn == 0 then
        local w = watchOf()
        if w and call(w, "padOn") == true then return "watch" end
    end
    -- the game's own wheels (players 2 to 4, and the first player on a pad)
    if (pn > 0 or padMode(pn)) and type(getPlayerRadialMenu) == "function" then
        local ok, rm = pcall(getPlayerRadialMenu, pn)
        if ok and call(rm, "isReallyVisible") == true then return "radial" end
    end
    -- a counted menu, until it closes (a short grace for the frame it opens on)
    if st.menu then
        local ctx = nil
        if type(getPlayerContextMenu) == "function" then
            local ok, c = pcall(getPlayerContextMenu, pn)
            if ok then ctx = c end
        end
        if call(ctx, "isAnyVisible") == true then return "menu" end
        if now - (st.menuAt or 0) > 250 then st.menu = false else return "menu" end
    end
    -- an open inventory (the director, Dec 4 2026: a hold, so the time starts when it closes)
    st.inv = inventoryUp(pn)
    if st.inv then return "inventory" end
    return nil
end

-- ----------------------------------------------------------------------------
-- The pointer (the first player's): a rest where the belt sits, a rest or a press on a piece that shows
-- ----------------------------------------------------------------------------
local function dragOn()
    if type(ISMouseDrag) ~= "table" then return false end
    local d = ISMouseDrag.dragging
    return d ~= nil and d ~= false
end
local function buttonDown(b)
    if type(isMouseButtonDown) ~= "function" then return false end
    local ok, v = pcall(isMouseButtonDown, b)
    return ok and v == true
end

-- where the pointer rests: "belt" (the belt, or the driver's dash), "piece" (another piece, only while it shows),
-- or nil
local function pointerTarget()
    local belt = beltOf(0)
    if belt and shown(belt) and (rawget(belt, "_drawn") or rawget(belt, "_keysDrawn")) and over(belt) then return "belt" end
    local dash = dashOf(0)
    if dash and shown(dash) and over(dash) then return "belt" end
    if not HF.live(0) then return nil end   -- faded, only the belt's place counts
    local n = tracked(0, TR)
    for i = 1, n do
        local el = TR[i]
        if el ~= belt and el ~= dash and shown(el) and over(el) then return "piece" end
    end
    return nil
end

-- A move arms the rest; the pointer held still on the target for HF.REST_MS wakes the HUD once. Still is within
-- HF.REST_PX of where it last moved to: every move past that starts the half second again, so a pointer passing over
-- or moving across the belt never counts, however slowly, and a hand's tremble does not undo a rest. One parked on
-- the belt wakes it again only after it moves.
local function pointerTick(now, p)
    local P = HF._ptr
    local mx, my = getMouseX(), getMouseY()
    if P.x == nil then P.x, P.y = mx, my end   -- (the first look: where it is, not a move)
    local dx, dy = mx - P.x, my - P.y
    local r = HF.REST_PX
    if dx > r or dx < -r or dy > r or dy < -r then
        P.x, P.y = mx, my
        P.armed, P.since = true, now
    end
    -- not while aiming (the right button held is the mouse's aim), nor with a button down, but an item drag counts
    local ok = not buttonDown(1) and call(p, "isAiming") ~= true
    if ok and buttonDown(0) and not dragOn() then ok = false end
    local t = nil
    if ok then t = pointerTarget() end
    if t ~= P.target then
        P.target, P.since = t, now
    elseif t ~= nil and P.armed and now - (P.since or now) >= HF.REST_MS then
        HF.wake(0, "rest")
        P.armed = false
    end
end

--- MouseTick's listener: a right press opens the window a menu counts in; a press on a piece that shows is a use.
function HF.press(button, x, y)
    if button == 1 then HF._rAt = clock() end
    if curDelay() <= 0 or not HF.live(0) then return end
    local n = tracked(0, TR)
    for i = 1, n do
        if shown(TR[i]) and over(TR[i]) then HF.wake(0, "click"); return end
    end
end

--- The context-menu hook: a menu that really opened. pn: whose menu; byPad: opened by the pad (X).
--- Returns true when it woke the HUD.
function HF.menuOpened(pn, byPad)
    pn = pnOf(pn)
    local now = clock()
    if byPad then
        if not HF.PAD_MENU then return false end
    elseif pn ~= 0 or HF._rAt == nil or now - HF._rAt > HF.MENU_MS then
        return false
    end
    local st = stOf(pn, now)
    st.menu, st.menuAt = true, now
    HF.wake(pn, "menu")
    return true
end

-- A faded piece gives the pointer back: a press or move where it sits reaches the world. (Java's UIElement takes a
-- press whose Lua handler returns nil while it consumes mouse events, so the flag is switched off as it fades.)
-- Switched only when it changes.
local function setPass(el, live)
    if rawget(el, "_hfPass") == live then return end
    local j = HF.realOf(rawget(el, "javaObject"))
    if j == nil then return end
    local ok = pcall(callRaw, j, "setConsumeMouseEvents", live)
    if ok then el._hfPass = live end
end
local function passFlags()
    for pn = 0, 3 do
        local n = tracked(pn, TR)
        if n > 0 then
            local live = HF.live(pn)
            for i = 1, n do setPass(TR[i], live) end
        end
    end
end

local function paused()
    if type(isGamePaused) ~= "function" then return false end
    local ok, v = pcall(isGamePaused)
    return ok and v == true
end

--- Once a frame (OnPreUIDraw, which runs while the game is paused, as OnTick does not): the pause, the setting, the
--- holds, the pointer and the pointer flags.
function HF.tick()
    local now = clock()
    local d = readDelay()
    -- paused, the count waits (the director, Dec 4 2026): the time left alone moves on with the clock, so the
    -- alpha and the time left stay as they were. (Only the falling side: a wake while paused still fades in.)
    local prev = HF._lastTick
    HF._lastTick = now
    HF._cap = readCap()
    if prev ~= nil and now > prev and paused() then
        local dt = now - prev
        for pn = 0, 3 do
            local st = HF._st[pn]
            if st then st.last = st.last + dt end
        end
    end
    -- the setting changed: every player woken at the alpha the old one gave, so a change never makes the HUD jump
    local was = HF._delay
    if was ~= d then
        HF._delay = d
        if was ~= nil then
            for pn = 0, 3 do
                local st = HF._st[pn]
                if st then wakeSt(st, now, was, "setting") end
            end
        end
    end
    if d > 0 then
        for pn = 0, 3 do
            local p = playerOf(pn)
            if p ~= nil then
                local st = stOf(pn, now)
                local why = holdWhy(pn, st, now)
                if why then wakeSt(st, now, d, why) end
                if pn == 0 then pointerTick(now, p) end
            end
        end
    end
    passFlags()
end

-- ----------------------------------------------------------------------------
-- The stand-in: a table in place of an element's Java object for one draw
-- ----------------------------------------------------------------------------
-- Every HUD draw ends in self.javaObject:Draw...(..., alpha), so a stand-in that scales the alpha fades everything
-- the piece draws without a draw line changing. The alpha is the last argument of these:
local ALPHA_LAST = {
    DrawTexture = true, DrawTextureCol = true, DrawTextureColor = true,
    DrawTextureScaled = true, DrawTextureScaledCol = true, DrawTextureScaledColor = true,
    DrawTextureScaledAspect = true, DrawTextureScaledAspect2 = true, DrawTextureScaledAspect3 = true,
    DrawTextureScaledUniform = true, DrawTextureTiled = true, DrawTextureTiledX = true, DrawTextureTiledY = true,
    DrawTextureTiledYOffset = true, DrawTextureIgnoreOffset = true, DrawSubTextureRGBA = true,
    DrawText = true, DrawTextCentre = true, DrawTextRight = true, DrawTextUntrimmed = true,
    DrawLine = true, DrawPolygon = true,
}
-- ... and the fourth of six of these (item, x, y, alpha, w, h). DrawTextureAngle's last is its angle: it passes as it
-- is, and any other Draw call too, except that nothing at all is drawn at 0.
local ALPHA_FOURTH = { DrawItemIcon = true, DrawScriptItemIcon = true }
local GONE = 0.002   -- at or under this a draw is dropped

local function getField(o, k) return o[k] end

-- (a branch per common argument count, with plain locals: no table a draw)
local function lastAlphaCall(px, real, m)
    return function(_, ...)
        local a = px._a
        if a <= GONE then return end
        local n = select("#", ...)
        if n == 4 then
            local a1, a2, a3, a4 = ...
            if type(a4) == "number" then a4 = a4 * a end
            return m(real, a1, a2, a3, a4)
        elseif n == 6 then
            local a1, a2, a3, a4, a5, a6 = ...
            if type(a6) == "number" then a6 = a6 * a end
            return m(real, a1, a2, a3, a4, a5, a6)
        elseif n == 7 then
            local a1, a2, a3, a4, a5, a6, a7 = ...
            if type(a7) == "number" then a7 = a7 * a end
            return m(real, a1, a2, a3, a4, a5, a6, a7)
        elseif n == 8 then
            local a1, a2, a3, a4, a5, a6, a7, a8 = ...
            if type(a8) == "number" then a8 = a8 * a end
            return m(real, a1, a2, a3, a4, a5, a6, a7, a8)
        elseif n == 9 then
            local a1, a2, a3, a4, a5, a6, a7, a8, a9 = ...
            if type(a9) == "number" then a9 = a9 * a end
            return m(real, a1, a2, a3, a4, a5, a6, a7, a8, a9)
        elseif n == 10 then
            local a1, a2, a3, a4, a5, a6, a7, a8, a9, a10 = ...
            if type(a10) == "number" then a10 = a10 * a end
            return m(real, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
        elseif n == 12 then
            local a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12 = ...
            if type(a12) == "number" then a12 = a12 * a end
            return m(real, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12)
        elseif n == 13 then
            local a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13 = ...
            if type(a13) == "number" then a13 = a13 * a end
            return m(real, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13)
        end
        local t = { ... }
        if n > 0 and type(t[n]) == "number" then t[n] = t[n] * a end
        return m(real, unpack(t, 1, n))
    end
end
local function fourthAlphaCall(px, real, m)
    return function(_, ...)
        local a = px._a
        if a <= GONE then return end
        local n = select("#", ...)
        if n == 6 then
            local a1, a2, a3, a4, a5, a6 = ...
            if type(a4) == "number" then a4 = a4 * a end
            return m(real, a1, a2, a3, a4, a5, a6)
        end
        local t = { ... }
        if n >= 4 and type(t[4]) == "number" then t[4] = t[4] * a end
        return m(real, unpack(t, 1, n))
    end
end
local function dropAtZeroCall(px, real, m)
    return function(_, ...)
        if px._a <= GONE then return end
        return m(real, ...)
    end
end
local function passCall(real, m)
    return function(_, ...) return m(real, ...) end
end

local function newProxy(real)
    local px = { _hfReal = real, _a = 1 }
    local fns = {}
    setmetatable(px, { __index = function(_, k)
        local f = fns[k]
        if f ~= nil then return f end
        local okm, m = pcall(getField, real, k)
        if not okm or m == nil then return nil end
        local tm = type(m)
        if tm == "number" or tm == "string" or tm == "boolean" or (tm == "table" and getmetatable(m) == nil) then
            return m   -- a plain value: read through, not kept
        end
        if ALPHA_LAST[k] then f = lastAlphaCall(px, real, m)
        elseif ALPHA_FOURTH[k] then f = fourthAlphaCall(px, real, m)
        elseif type(k) == "string" and string.sub(k, 1, 4) == "Draw" then f = dropAtZeroCall(px, real, m)
        else f = passCall(real, m) end
        fns[k] = f
        return f
    end })
    return px
end

local function isProxy(j) return type(j) == "table" and rawget(j, "_hfReal") ~= nil end

--- The Java object under any stand-ins of ours (j itself when it is not one).
function HF.realOf(j)
    local n = 0
    while isProxy(j) and n < 8 do
        j = rawget(j, "_hfReal")
        n = n + 1
    end
    return j
end

-- the element's stand-in for this real object, made once (a few kept: the belt's Auto-Hide Hotbar frames draw on two)
local function proxyOf(el, real)
    local list = rawget(el, "_hfPxs")
    if list == nil then
        list = {}
        el._hfPxs = list
    end
    for i = 1, #list do
        local px = list[i]
        if rawget(px, "_hfReal") == real then return px end
    end
    local px = newProxy(real)
    if #list >= 4 then table.remove(list, 1) end
    list[#list + 1] = px
    return px
end

-- every stand-in this element used goes back to 1: none outlives its frame with an alpha below 1
local function resetProxies(el)
    local list = rawget(el, "_hfPxs")
    if list == nil then return end
    for i = 1, #list do list[i]._a = 1 end
end

-- after the draw: the element's own object back, whatever the draw did with it, and the error passed on. (Kahlua's
-- pcall hands back the message and then the stack trace, and its error takes a trace as its second argument, not a
-- level: so error(a, b) keeps the line that failed in the console. Lua 5.1, in the QA sims, has no trace: level 0
-- passes the message on as it is.)
local function finish(el, real, ok, a, b, ...)
    el.javaObject = real
    el._hfOn = nil
    resetProxies(el)
    -- (the belt's own fade, B.fadeTo, keeps the object it swapped out; a frame that threw part way would leave our
    -- stand-in there for its next frame to put back)
    local f = rawget(el, "_fade")
    if type(f) == "table" and f.on and isProxy(f.real) then f.on = false end
    if not ok then
        if b == nil then error(a, 0) end
        error(a, b)
    end
    return a, b, ...
end

--- Run fn(...) with el's Java object stood in for at player pn's alpha. At full alpha, or for an element with no
--- Java object (a QA sim's panel), fn runs as it is. The element is never left holding a stand-in.
function HF.run(el, pn, fn, ...)
    if type(el) ~= "table" or rawget(el, "_hfOn") then return fn(...) end   -- (already stood in: never twice)
    local real = rawget(el, "javaObject")
    if real == nil then return fn(...) end
    local a = HF.alpha(pn)
    if a >= 0.999 then return fn(...) end
    if isProxy(real) then real = HF.realOf(real) end   -- (a stand-in left over: the real one goes back)
    local px = proxyOf(el, real)
    px._a = a
    el.javaObject = px
    el._hfOn, el._hfPn = true, pnOf(pn)
    return finish(el, real, pcall(fn, ...))
end

--- The belt's drawPart, after it put an object in place mid-draw: that object is stood in for too, at the same
--- alpha (Auto-Hide Hotbar's parts drawn on the real element at the belt's home).
function HF.cover(el)
    if type(el) ~= "table" or not rawget(el, "_hfOn") then return end
    local j = rawget(el, "javaObject")
    if j == nil or isProxy(j) then return end
    local px = proxyOf(el, j)
    px._a = HF.alpha(rawget(el, "_hfPn") or 0)
    el.javaObject = px
end

-- ----------------------------------------------------------------------------
-- The wraps: each piece's draw runs through HF.run, so its draw code does not change
-- ----------------------------------------------------------------------------
-- { class, method, player }: player a number for the first player's pieces, nil for the element's own playerNum.
-- The hint strip fades too (the director, Dec 4 2026); it takes no clicks, so it is not a tracked piece.
HF.WRAPS = {
    { "ZeD_BeltHUD", "prerender" },
    { "ZeD_Watch", "prerender", 0 },
    { "ZeD_Dashboard", "prerender" },
    { "ZeD_Dashboard", "render" },
    { "ZeD_MoodleLayer", "prerender" },
    { "ZeD_ErrorNotice", "prerender", 0 },
    { "ZeD_ErrorMarker", "prerender", 0 },
    { "ZeD_DashNote", "prerender", 0 },
    { "ZeD_SplitSpeed", "prerender", 0 },
    { "ZeD_HintStripHUD", "prerender" },
    { "ZeD_HintStripHUD", "render" },
}
-- (the moodle notes draw on their own note layer, the element passed in: on)
HF.WRAPS_ON = {
    { "ZeD_MoodleLayer", "_drawNotesOnce" },
}

local function wrapOne(cname, mname, fixedPn, onArg)
    local cls = _G[cname]
    if type(cls) ~= "table" then return false end
    local cur = rawget(cls, mname)
    if type(cur) ~= "function" then return false end
    local key = cname .. "." .. mname
    if HF._wrapped[key] == cur then return true end   -- ours already (a second wrapAll, or this file loaded again)
    local orig = cur
    local w
    if onArg then
        w = function(self, on, ...) return HF.run(on, self.playerNum or 0, orig, self, on, ...) end
    elseif fixedPn ~= nil then
        w = function(self, ...) return HF.run(self, fixedPn, orig, self, ...) end
    else
        w = function(self, ...) return HF.run(self, self.playerNum or 0, orig, self, ...) end
    end
    cls[mname] = w
    HF._wrapped[key] = w
    HF._origs[key] = orig
    return true
end

--- Wrap every piece's draw that is loaded. Runs at file load and again at OnGameStart, so the files' load order
--- does not matter; it never wraps twice. (A piece's file loaded again with -debug drops its wrap until the next
--- game start.) Returns how many are wrapped.
function HF.wrapAll()
    local n = 0
    for _, w in ipairs(HF.WRAPS) do
        if wrapOne(w[1], w[2], w[3], false) then n = n + 1 end
    end
    for _, w in ipairs(HF.WRAPS_ON) do
        if wrapOne(w[1], w[2], nil, true) then n = n + 1 end
    end
    return n
end

--- A new game: every player starts shown, the pointer forgotten, and the wraps made.
function HF.reset()
    HF._st, HF._ptr, HF._rAt, HF._lastTick, HF._delay, HF._cap = {}, { armed = false }, nil, nil, nil, nil
    HF.wrapAll()
end

-- ----------------------------------------------------------------------------
-- The hooks (once, however often this file loads; each calls through HF, so a reload's functions are the ones run)
-- ----------------------------------------------------------------------------
HF._onPress = HF._onPress or function(button, x, y)
    local ok, err = pcall(HF.press, button, x, y)
    if not ok then logOnce("press", err) end
end
if not HF._hooked then
    HF._hooked = true
    Events.OnPreUIDraw.Add(function()
        local ok, err = pcall(HF.tick)
        if not ok then logOnce("tick", err) end
    end)
    Events.OnGameStart.Add(function() HF.reset() end)
    Events.OnCreatePlayer.Add(function(pn) HF.wake(pn, "player") end)
end
if type(ZeD.MouseTick) == "table" and type(ZeD.MouseTick.listen) == "function" then ZeD.MouseTick.listen(HF._onPress) end

HF.wrapAll()
