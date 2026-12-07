-- ZeDUI/tools/qa/mac/feel_logger.lua  (Dec 7 2026, QA on the Mac laptop; tag feel)
-- A timer for the by-eye checks (a player said opening, closing and moving ZeD's windows feels slow): while a person
-- (or a computer-use session) presses keys and drags windows for ZEDQA_FEEL_SECS seconds (default 150), it notes
--   * every key press (OnKeyPressed) and every left press / release (Mouse, polled every game frame)
--   * every change ZeD's windows SHOW (checked on each interface draw, OnPostUIDraw, so a change counts only once it
--     is on screen): Character / World window shown or hidden, moved, drawer width, tab
--   * game frame times (OnRenderTick) and interface draws (OnPostUIDraw) per second
-- and prints, per input: how long until the first change on screen ("response ms"), how long until the windows stood
-- still ("settled ms"), and the slowest game frame in that span. While a window is dragged it also prints how far the
-- window trails the pointer (the spread of pointer minus window position, in pixels). grep "ZEDQA feel".
local TAG = "feel"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local SECS = ZEDQA_FEEL_SECS or 150
local now = getTimestampMs
local t0 = now()
local CW, WW = ZeD_CharacterWindow, ZeD_WorldWindow
local function win(m) local w; pcall(function() w = m and m.getWindow and m.getWindow(0) end); return w end
local function state()
    local s = {}
    for _, e in ipairs({ { "char", CW }, { "world", WW } }) do
        local w = win(e[2])
        local vis = (w and w:isVisible()) and true or false
        local tab = w and (w._activeTab or w.activeTab or w._tab) or ""
        -- (Dec 7, the roll-up checks) also the size and the halves: inventory rolled, drawer rolled, whole window shaded
        local h = w and w._halves
        local roll = h and ((h.inv.rolled and "I" or "i") .. (h.drawer.rolled and "D" or "d")) or "--"
        s[#s + 1] = string.format("%s:%s:%d:%d:%dx%d:%d:%s:%s%s", e[1], tostring(vis), w and math.floor(w:getX()) or -1,
            w and math.floor(w:getY()) or -1, w and math.floor(w:getWidth()) or 0, w and math.floor(w:getHeight()) or 0,
            w and math.floor(w._drawerEffW or 0) or 0, tostring(tab), roll, (w and w.windowShaded) and "S" or "")
    end
    return table.concat(s, "|")
end
local last = state()
local pending = {}        -- inputs waiting for their first change on screen
local open = nil          -- the input whose changes are still settling
local lastChange = 0
local frames, worstAll, uiDraws = {}, 0, 0
local lastFrame = now()
local down = false
local onUI
local drag = nil          -- { minOff, maxOff, n } while the left button is held and a window moves
local function input(what)
    local t = now()
    pending[#pending + 1] = { what = what, t = t, worst = 0 }
    say(string.format("in %7d %s", t - t0, what))
end
local function onKey(key)
    -- (a mouse button can come in as a key code past the keyboard's 256: getKeyName throws on it)
    local ok, name = pcall(function() return Keyboard.getKeyName(key) end)
    input("key " .. tostring(ok and name or key))
end
local function onRender()
    local t = now()
    local d = t - lastFrame
    lastFrame = t
    frames[#frames + 1] = d
    if d > worstAll then worstAll = d end
    for _, p in ipairs(pending) do if d > p.worst then p.worst = d end end
    if open and d > open.worst then open.worst = d end
    local isDown = Mouse.isLeftDown()
    if isDown and not down then input(string.format("press %d,%d", getMouseX(), getMouseY())) end
    if not isDown and down then
        input(string.format("release %d,%d", getMouseX(), getMouseY()))
        if drag and drag.n > 3 then
            say(string.format("drag    %d frames moved, window trails the pointer by %d to %d px (spread %d)",
                drag.n, drag.minOff, drag.maxOff, drag.maxOff - drag.minOff))
        end
        drag = nil
    end
    down = isDown
    if t - t0 > SECS * 1000 then
        Events.OnRenderTick.Remove(onRender); Events.OnPostUIDraw.Remove(onUI); Events.OnKeyPressed.Remove(onKey)
        table.sort(frames)
        local n = #frames
        say(string.format("frames %d over %d s: median %d ms, p95 %d ms, worst %d ms; interface draws %d (%.1f a second)",
            n, SECS, frames[math.max(1, math.floor(n * 0.5))], frames[math.max(1, math.floor(n * 0.95))], worstAll,
            uiDraws, uiDraws / SECS))
        say("DONE")
    end
end
onUI = function()
    uiDraws = uiDraws + 1
    local t = now()
    local s = state()
    if s ~= last then
        -- a window moved with the button held: how far it trails the pointer
        if down then
            local cw = win(CW)
            if cw then
                local off = getMouseX() - math.floor(cw:getX())
                drag = drag or { minOff = off, maxOff = off, n = 0 }
                drag.n = drag.n + 1
                if off < drag.minOff then drag.minOff = off end
                if off > drag.maxOff then drag.maxOff = off end
            end
        end
        for _, p in ipairs(pending) do
            say(string.format("seen    %s: first change on screen after %d ms (slowest frame meanwhile %d ms)", p.what, t - p.t, p.worst))
            open = { what = p.what, t = p.t, worst = p.worst }
        end
        pending = {}
        last = s
        lastChange = t
    elseif open and t - lastChange > 250 then
        say(string.format("settled %s: windows still %d ms after the input (slowest frame %d ms) [%s]",
            open.what, lastChange - open.t, open.worst, s))
        open = nil
    end
end
Events.OnKeyPressed.Add(onKey)
Events.OnRenderTick.Add(onRender)
Events.OnPostUIDraw.Add(onUI)
say("on for " .. SECS .. " s: " .. state())
