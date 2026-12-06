-- ZeD-UI/42/media/lua/client/ZeD/ZeD_Refresh.lua
-- ============================================================================
-- ZeD.Refresh: how often ZeD reads the game again (punch 292, performance mode)
-- ============================================================================
-- Hermit, Dec 5 2026: "Figure out the best way to save real FPS for slower computers or people that
-- just don't want the UI to slow down their gameplay." ZeD's windows read the game on a clock (every
-- 250 ms, 500 ms and so on), never on every frame drawn. Performance mode (ZeD setup, Settings.lua
-- ZeD.Settings.perfLevel) stretches those clocks: Off keeps them, On doubles them, Strong makes them
-- four times as long. Hover, clicks, drag and drop, the controller's highlight, timed actions and their
-- bars, map pan and zoom and the dashboard's needles are not on these clocks and stay live.
--
--   R.factor()   1, 2 or 4 (Off, On, Strong); the setting is read once a tick
--   R.ms(base)   a period in ms, stretched by the factor
--   R.due(owner, key, baseMs, force)   the tabs' refresh clock (was dueMs, copied in four tabs)
--   R.plain()    true in On and Strong: the extra drawing that costs frames is left out
--   R.gen        goes up by one when the level changes, so a cache keyed on it is dropped

ZeD = ZeD or {}
ZeD.Refresh = ZeD.Refresh or {}
local R = ZeD.Refresh

R.gen = R.gen or 0

local FACTORS = { 1, 2, 4 }
local _level, _stamp = 1, nil

-- The level, 1 (Off), 2 (On) or 3 (Strong), read from the setting once a tick: ZeD._nowMs is set once a
-- tick (SafeMode.lua sync), so every read in one tick costs a compare.
local function level()
    local now = ZeD._nowMs
    if now ~= nil and now == _stamp then return _level end
    _stamp = now
    local lv = 1
    local S = ZeD.Settings
    if S and S.perfLevel then
        local ok, v = pcall(S.perfLevel)
        if ok and (v == 2 or v == 3) then lv = v end
    end
    if lv ~= _level then
        _level = lv
        R.gen = R.gen + 1
    end
    return _level
end
R.level = level

--- 1, 2 or 4: how many times longer ZeD waits between reads of the game.
function R.factor()
    return FACTORS[level()] or 1
end

--- A period in ms, stretched by performance mode.
function R.ms(base)
    return base * (FACTORS[level()] or 1)
end

--- True in On and Strong: plain drawing (no stripes or washes, the belt strap flat, the 3D figure still).
function R.plain()
    return level() >= 2
end

-- The tabs' data refreshes run on the clock, not on frames drawn: 15 frames is 250 ms at 60 FPS but
-- runs 2.4-4 times as often at 144-240 Hz. True once the period (baseMs, stretched by performance
-- mode) has passed since owner[key] (or on the first call, or forced: the cache was dropped). The runs
-- keep a beat of the period; a forced run, or one after a gap (the tab not drawn), starts the period
-- again. A window's first run starts at its own phase (owner._zedPhase, shared by the tabs of one
-- window), so windows opened together don't refresh on the same frame. Only differences of the clock
-- are taken (no modulo: it is past 2^31).
function R.due(owner, key, baseMs, force)
    local periodMs = baseMs * (FACTORS[level()] or 1)
    local now = getTimestampMs()
    local last = owner[key]
    if not force and last and now >= last and now - last < periodMs then return false end
    if last == nil then
        local ph = owner._zedPhase
        if not ph then
            ZeD._throttleN = (ZeD._throttleN or 0) + 1
            local g = ZeD._throttleN * 0.6180339887
            ph = g - math.floor(g)
            owner._zedPhase = ph
        end
        owner[key] = now - math.floor(ph * periodMs)
    elseif force or now < last or now - last >= periodMs * 2 then
        owner[key] = now               -- (forced, or after a gap: the period starts again)
    else
        owner[key] = last + periodMs   -- (on the beat: a late frame doesn't stretch the next period)
    end
    return true
end

return R
