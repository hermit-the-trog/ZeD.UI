-- ZeD-UI/42/media/lua/client/ZeD/SafeMode.lua
-- ============================================================================
-- SAFE MODE — client; the mod's escape hatch. If ZeD ever breaks, a bad day
-- is a setting flip rather than a hotfix: ZeD steps aside, the game's own
-- interface comes back, and a player is never left with no inventory.
-- One thing to know: anything new that takes over a piece of the game's
-- interface needs a way back through here (ZeD.Safe.register, or asking
-- ZeD.Safe.on() each time; both below).
--
-- ZeD steps aside:
--   * while the "Safe mode" option is On (Options > ZeD setup > Troubleshooting), until it
--     is turned Off again;
--   * for the rest of the session once the watchdog trips: a ZeD window that
--     fails to open, or one place failing on frame after frame for two seconds
--     (at least 15 frames, never a break longer than a quarter second; the
--     same for failures spread over three places or more, as when a place's
--     name keeps changing). A burst of a few frames never trips it; a failure
--     every frame does, even below 30 fps. A note says so through the game's
--     own dialog, the error goes to console.txt, and the next game start says
--     it once more (Zomboid/Lua/ZeD_safe_trip.txt).
--
--   ZeD.Safe.on()              true while safe mode holds (the option, or a trip)
--   ZeD.Safe.on(name)          true while safe mode holds or the player gave that screen back
--                              to the game in ZeD setup's ZeD screens (one of the hooks below:
--                              belt, charinfo, console, dashboard, moodles, watch, wheels, windows)
--   ZeD.Safe.setPieceOption(name, option)   the ZeD setup switch for a screen, under Safe mode
--                              and read the same way (item 1 Off: ZeD's; item 2 On: the game's own)
--   ZeD.Safe.fault(key, err)   a failure at key that happens every frame
--                              (ZeD.logOnce and ZeD.Safe.guard call it)
--   ZeD.Safe.trip(where, err)  step aside now, for this session
--   ZeD.Safe.reset()           take a trip back by hand (the option going Off clears one too)
--   ZeD.Safe.reread()          read the option now rather than within half a second
--   ZeD.Safe.register(name, { enter = fn, leave = fn, screen = name })
--       a piece of ZeD that parks something of vanilla's (hides its pages,
--       replaces its methods, moves its clock) says how to hand it back
--       (leave) and how to take it over again (enter). Both may run twice.
--       screen (optional): the ZeD setup switch the hook follows when it is
--       not its own name (the column's window buttons follow the belt's).
--   ZeD.Safe.guard(panel, fn, label)
--       runs a per-frame draw hook under pcall: on a failure the stencils it
--       set are cleared, the failure counts as a fault and is logged once
-- A piece that only wraps a vanilla function asks ZeD.Safe.on() when it is
-- called and needs no registration.
--
-- When the option's saved value is there (PZAPI/ModOptions.lua): options are
-- registered at file load with their defaults, and ModOptions:load() runs only
-- when vanilla builds its options screen, which MainScreen does in
-- OnMainMenuEnter (the main menu) and again in OnGameStart (the pause menu in
-- game). Vanilla's handlers run before any mod's, so ours re-read the option
-- right after. Before the main menu (file load, OnGameBoot) it reads Off.
-- ============================================================================

require "ZeD/Tokens"
require "ZeD/Tr"

ZeD = ZeD or {}
ZeD.Safe = ZeD.Safe or {}
local S = ZeD.Safe
-- ZeD's own files go through ZeD.Compat's storage helpers (punch 314); Lua Console 93 carries this file without
-- GameCompat, so there the old calls
local function compatReader(name)
    local C = ZeD.Compat
    if C and C.fileReader then return C.fileReader(name) end
    return getFileReader(name, false)
end
local function compatWriter(name)
    local C = ZeD.Compat
    if C and C.fileWriter then return C.fileWriter(name) end
    return getFileWriter(name, true, false)
end

-- vanilla functions a hook replaced, kept so it can hand them back (the belt: ISHotbar)
S._originals = S._originals or {}

local READ_MS   = 500    -- the option is read at most this often
local FRAME_MS  = 10     -- faults at one place closer together than this are one frame
local STREAK_MS = 2000   -- a place failing this long without a break trips the watchdog
local GAP_MS    = 250    -- a pause longer than this breaks a streak
local MIN_HITS  = 15     -- frames a streak must have failed on as well
local ALL_PLACES = 3     -- places the overall streak must take in
local MAX_KEYS  = 200    -- places counted on their own (past that, only the overall streak counts)
local TRIP_FILE = "ZeD_safe_trip.txt"

-- kept on the module so a reload of this file keeps the hooks and a trip
local st = S._state or { option = false, tripped = false, applied = false, nextRead = 0, noted = false }
S._state = st
local hooks = S._hooks or {}
local order = S._order or {}
S._hooks, S._order = hooks, order

-- the watchdog's streaks: one per place, and one overall (forward-declared so
-- reset and the game start can clear them)
local streaks, nKeys, allStreak
local function clearStreaks()
    streaks, nKeys = {}, 0
    allStreak = { start = 0, hits = 0, places = {}, n = 0 }
end
clearStreaks()
local traced, nTraced = {}, 0

-- ----------------------------------------------------------------------------
-- The option
-- ----------------------------------------------------------------------------
local function readOption()
    local o = ZeD.Settings and ZeD.Settings.safeModeOption
    if not o then return false end
    local ok, v = pcall(o.getValue, o)
    return ok and v == 2
end

-- ZeD screens: each of ZeD's screens with a hand-back can be given back to the game on its own — the mod
-- steps aside piece by piece instead of shipping as separate modules. The switch is read like the safe mode
-- option, at most every half second per screen.
local pieceOptions = S._pieceOptions or {}
S._pieceOptions = pieceOptions
local pieceRead = {}   -- name -> { off = bool, next = ms }
--- Settings.lua hands each screen's ZeD setup switch over here as it makes it.
function S.setPieceOption(name, option) pieceOptions[name] = option end
-- true while that screen's switch gives it back to the game
function S.pieceOff(name)
    -- (Settings.lua makes the switches; whichever file loads first, its table is found here too)
    local o = pieceOptions[name] or (ZeD.Settings and ZeD.Settings.screenOptions and ZeD.Settings.screenOptions[name])
    if not o then return false end
    local now = ZeD._nowMs or getTimestampMs()   -- (the tick's clock read, set in sync; QA's speed audit, Nov 20 2026)
    local r = pieceRead[name]
    if not r then r = { off = false, next = 0 }; pieceRead[name] = r end
    if now >= r.next then
        r.next = now + READ_MS
        local ok, v = pcall(o.getValue, o)
        r.off = ok and v == 2   -- (On: the game's own, as for Safe mode itself)
    end
    return r.off
end

--- True while safe mode holds (the option is On, or the watchdog tripped); with a name, also while
--- that screen is given back on its own. Cheap enough to ask every frame: the option is read at most
--- every half second.
function S.on(name)
    -- (the tick's clock read, set once a tick in sync below: this read the game's clock on
    -- every call, 25 to 40 times a frame on the HUD alone. QA's speed audit, Nov 20 2026)
    local now = ZeD._nowMs or getTimestampMs()
    if now >= st.nextRead then
        st.nextRead = now + READ_MS
        local v = readOption()
        if st.option and not v then st.tripped = false end   -- the option turned Off: a trip goes with it
        st.option = v
    end
    if st.tripped or st.option then return true end
    if name then return S.pieceOff(name) end
    return false
end

-- ----------------------------------------------------------------------------
-- The hooks: leave on the way into safe mode, enter on the way out
-- ----------------------------------------------------------------------------
local function runHook(name, fn, what)
    local ok, err = pcall(fn)
    if not ok then print("[ZeD] Safe mode: " .. tostring(name) .. " could not " .. what .. ": " .. tostring(err)) end
end

-- each hook follows safe mode or its own screen's switch: handed back while either says so
st.by = st.by or {}
local function sync()
    -- the tick's clock read, shared with S.on, S.pieceOff and ZeD.tr's test-language gate (Tr.lua): they
    -- read the game's clock on every call before (QA's speed audit, Nov 20 2026). Set on the hooks this
    -- already runs on (OnTickEvenPaused, OnFETick), so no new event hook.
    ZeD._nowMs = getTimestampMs()
    local all = S.on()
    if all ~= st.applied then
        st.applied = all
        print(all and "[ZeD] Safe mode: on, the game's own interface is back" or "[ZeD] Safe mode: off, ZeD UI is back")
    end
    for i = 1, #order do
        local name = order[i]
        local h = hooks[name]
        local want = all or S.pieceOff(h and h.screen or name)   -- (a hook may follow another screen's switch: def.screen)
        if h and want ~= (st.by[name] or false) then
            st.by[name] = want
            if want then
                if h.leave then runHook(name, h.leave, "hand back") end
            elseif h.enter then
                runHook(name, h.enter, "take over again")
            end
            if not all then
                print("[ZeD] Screens: " .. name .. (want and " handed back to the game" or " is ZeD's again"))
            end
        end
    end
end
--- A piece of ZeD says how to hand back what it took over (def.leave) and take it over again
--- (def.enter). Registering the same name again replaces its pair and keeps its place in the order.
function S.register(name, def)
    if type(name) ~= "string" or type(def) ~= "table" then return end
    if not hooks[name] then order[#order + 1] = name end
    hooks[name] = def
    -- registered while safe mode already holds, or with its screen given back: it hands back at once
    if (st.applied or S.pieceOff(def.screen or name)) and def.leave then
        st.by[name] = true
        runHook(name, def.leave, "hand back")
    end
end

--- Read the option now and bring every hook in line with it, rather than within half a second.
function S.reread()
    st.nextRead = 0
    for _, r in pairs(pieceRead) do r.next = 0 end   -- (a piece's switch too: the next tick reads it, never up to READ_MS on)
    sync()
end

-- ----------------------------------------------------------------------------
-- The note, through the game's own dialog (Overrides/Prompts.lua keeps
-- vanilla's ISModalDialog:new as _zedOrigNew; its hook goes vanilla anyway
-- once safe mode holds)
-- ----------------------------------------------------------------------------
-- a word longer than a line (Chinese and Japanese run without spaces) breaks into pieces, half as
-- long when it starts with a wide character (code 0x2E80 and up). Kahlua strings are Java strings,
-- so byte() reads the whole character's code and # counts characters.
local function pieces(word, width)
    if #word <= width then return { word } end
    local cut = (word:byte(1) or 0) >= 0x2E80 and math.floor(width / 2) or width
    local out = {}
    for i = 1, #word, cut do out[#out + 1] = word:sub(i, i + cut - 1) end
    return out
end

local function wrap(text, width)
    local out = {}
    for para in (text .. "\n"):gmatch("(.-)\n") do
        local line = ""
        for word in para:gmatch("%S+") do
            for _, p in ipairs(pieces(word, width)) do
                if line == "" then line = p
                elseif #line + 1 + #p <= width then line = line .. " " .. p
                else out[#out + 1] = line; line = p end
            end
        end
        out[#out + 1] = line
    end
    return table.concat(out, "\n")
end

local function showNote(text)
    local ok, err = pcall(function()
        local MD = ISModalDialog
        if not MD then return end
        local new = MD._zedOrigNew or MD.new
        local body = wrap(text, 64)
        local w, h = 420, 180
        if MD.CalcSize then w, h = MD.CalcSize(w, h, body) end
        local x = math.max(1, math.floor((getCore():getScreenWidth() - w) / 2))
        local y = math.max(1, math.floor((getCore():getScreenHeight() - h) / 2))
        local pn = getSpecificPlayer(0) and 0 or nil
        local modal = new(MD, x, y, w, h, body, false, nil, nil, pn)
        modal:initialise()
        modal:addToUIManager()
        if modal.setAlwaysOnTop then modal:setAlwaysOnTop(true) end
        if pn and JoypadState and JoypadState.players and JoypadState.players[1] then setJoypadFocus(0, modal) end
        S._note = modal
    end)
    if not ok then print("[ZeD] Safe mode: the note could not be shown: " .. tostring(err)) end
end

local function writeTripFile(text)
    local ok, err = pcall(function()
        local f = compatWriter(TRIP_FILE)
        if f then f:write(text); f:close() end
    end)
    if not ok then print("[ZeD] Safe mode: " .. TRIP_FILE .. " could not be written: " .. tostring(err)) end
end

-- ----------------------------------------------------------------------------
-- The watchdog
-- ----------------------------------------------------------------------------
--- Step aside now, for the rest of the session: the error to console.txt and the trip file, every
--- hook handed back, and the note shown once. where names the place, err is the error.
function S.trip(where, err)
    if st.tripped then return end
    st.tripped = true
    where = tostring(where or "unknown")
    print("[ZeD] Safe mode: ZeD-GUI stepped aside (" .. where .. "): " .. tostring(err or "no error message"))
    local errLine = (tostring(err or "")):gsub("[\r\n]+", " ")
    writeTripFile(where .. "\r\n" .. errLine .. "\r\n")
    sync()
    if not st.noted then
        st.noted = true
        showNote(ZeD.tr("UI_ZeD_Safe_SteppedAside") .. "\n\n" .. ZeD.tr("UI_ZeD_Safe_TrippedBody", where))
    end
end

--- Take a trip back by hand: the hooks take over again, unless the option is On or a screen's own
--- switch keeps it with the game.
function S.reset()
    st.tripped = false
    st.noted = false
    clearStreaks()
    sync()
end

-- One frame's fault into a streak. A pause longer than GAP_MS starts it over.
-- True when it has now run STREAK_MS or more over at least MIN_HITS frames.
local function stepStreak(s, now)
    if not s.last or now - s.last > GAP_MS then
        s.start, s.hits = now, 0
        if s.places then s.places, s.n = {}, 0 end
    end
    s.last = now
    s.hits = s.hits + 1
    return s.hits >= MIN_HITS and now - s.start >= STREAK_MS
end

-- Room for one more place: drop the ones whose streak has already broken
-- (they would start over anyway). False when every place is still failing.
local function pruneStreaks(now)
    for k, s in pairs(streaks) do
        if not s.last or now - s.last > GAP_MS then
            streaks[k] = nil
            nKeys = nKeys - 1
        end
    end
    return nKeys < MAX_KEYS
end

-- The overall streak: any place counts, once a frame; it trips only once it
-- has taken in ALL_PLACES places or more
local function stepOverall(k, now)
    local a = allStreak
    if a.last and now - a.last < FRAME_MS then
        -- a second place in the same frame: noted, not counted again
        if a.n < ALL_PLACES and not a.places[k] then a.places[k] = true; a.n = a.n + 1 end
        return false
    end
    local hit = stepStreak(a, now)
    if a.n < ALL_PLACES and not a.places[k] then a.places[k] = true; a.n = a.n + 1 end
    return hit and a.n >= ALL_PLACES
end

--- One failure at a place (key) for the watchdog to count. ZeD.logOnce calls it on every failing
--- frame, before its own one-time log.
function S.fault(key, err)
    if st.tripped then return end
    -- in game only: the main menu has none of vanilla's in-game interface to hand back
    if not getSpecificPlayer(0) then return end
    local now = getTimestampMs()
    local k = tostring(key)
    local r = streaks[k]
    if not r and (nKeys < MAX_KEYS or pruneStreaks(now)) then
        r = { start = now, hits = 0 }
        streaks[k] = r
        nKeys = nKeys + 1
    end
    -- the same place again within the frame counts once
    if r and r.last and now - r.last < FRAME_MS then return end
    if r and stepStreak(r, now) then S.trip(k, err); return end
    if stepOverall(k, now) then S.trip("errors in several places", err) end
end

--- A per-frame draw hook, fn(panel), under pcall. A failure clears the stencils
--- it had set (ZeD_Panel and ZeD_Window count theirs in _zedStencilN; one left
--- set clips everything drawn after it), counts as a fault and logs once, with
--- the Lua stack the first time for each label. Returns true when it ran.
function S.guard(panel, fn, label)
    local n0 = panel._zedStencilN or 0
    local ok, err, trace = pcall(fn, panel)   -- (on a failure Kahlua's pcall also hands back the Lua stack)
    if ok then return true end
    local n = panel._zedStencilN or 0
    while n > n0 do
        pcall(panel.clearStencilRect, panel)
        local m = panel._zedStencilN or 0
        if m >= n then break end
        n = m
    end
    label = label or panel._zedLabel or panel.Type or "panel"
    ZeD.logOnce(label, err)
    if trace and trace ~= "" and not traced[label] and nTraced < 100 then
        traced[label] = true
        nTraced = nTraced + 1
        print("[ZeD] " .. tostring(label) .. " (Lua stack): " .. tostring(trace))
    end
    return false
end

-- ----------------------------------------------------------------------------
-- The next game start after a trip says so once (the file is emptied, not
-- deleted: an empty one counts as none)
-- ----------------------------------------------------------------------------
local function lastTimeNote()
    local where
    pcall(function()
        local r = compatReader(TRIP_FILE)
        if r then
            where = r:readLine()
            r:close()
        end
    end)
    if not where or where == "" then return end
    writeTripFile("")
    -- safe mode is on: ZeD is not on again, so the note would not be true
    if S.on() then return end
    local ev = Events.OnTickEvenPaused or Events.OnTick
    local wait = 0
    local function later()
        wait = wait + 1
        if wait < 60 then return end
        ev.Remove(later)
        showNote(ZeD.tr("UI_ZeD_Safe_LastTime", where))
    end
    ev.Add(later)
end

-- ----------------------------------------------------------------------------
-- Driving it: the hooks follow the option every tick (paused too), on the
-- front end as well, the option itself read at most every half second; the
-- main menu and a game start read it at once, right after vanilla has loaded
-- the saved options
-- ----------------------------------------------------------------------------
if Events then
    if Events.OnTickEvenPaused then Events.OnTickEvenPaused.Add(sync)
    elseif Events.OnTick then Events.OnTick.Add(sync) end
    if Events.OnFETick then Events.OnFETick.Add(sync) end
    if Events.OnMainMenuEnter then Events.OnMainMenuEnter.Add(S.reread) end
    if Events.OnGameStart then
        Events.OnGameStart.Add(function()
            clearStreaks()
            S.reread()
            lastTimeNote()
        end)
    end
end

return S
