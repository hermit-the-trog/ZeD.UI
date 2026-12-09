-- ZeDUI/tools/qa/hell_nearby.lua  (Dec 8 2026, QA; tag hnb): punch 305 in the hellscape. Run after hell_kit.lua and
-- its steps (hell_nearby.txt, through hell_run.ps1 on the throwaway save): in the worst world staged, the World window's
-- Nearby loot as Columns, then as One list (the round box shown: every crate, corpse and pile in reach as one list),
-- each measured the same way:
--   still  both windows on Loot, the character standing (60 frames to settle, 300 recorded)
--   walk   the character moved to a new spot every 1.5 s, 20 moves (each move: a new reach, the one list refilled)
-- "FRAME|nb|<mode>-<scene>|frames=N|avgMs=X|p95=Y|worst=Z|errs=E"; a picture per mode. The option is put back after.
-- grep "ZEDQA hnb".
local function say(s) print("ZEDQA hnb " .. tostring(s)) end
local K = HELL
local fails = 0
local function check(ok, what, why) if ok then say("PASS " .. what) else fails = fails + 1; say("FAIL " .. what .. (why and (": " .. tostring(why)) or "")) end; return ok end
if not K then
    say("FAIL hell_kit.lua is not loaded (or refused this save)")
    say("VERDICT FAIL 1")
    say("DONE")
    return
end
local R = K.R
local OPT = ZeD.Settings.nearbyLootOption
local OPT0 = 1
pcall(function() OPT0 = OPT:getValue() end)
local P, pi, wait = {}, 1, 0
local frames = {}
local function ww() return K.WW() end
local function setMode(v)
    pcall(function() OPT:setValue(v) end)
    pcall(function() ww()._containerTimer = 30 end)
end
local function scene(mode, name)
    local e0 = 0
    P[#P + 1] = { frames = 60 }
    P[#P + 1] = function() e0 = K.errs(); R.reset(); R.on = true; return true end
    P[#P + 1] = { frames = 300 }
    P[#P + 1] = function()
        R.on = false
        local line, avg = R.line(0, mode .. "-" .. name, K.errs() - e0)
        if line then say(line:gsub("|s0|", "|nb|")); frames[mode .. "-" .. name] = avg else check(false, mode .. " " .. name .. " recorded frames", "none") end
        return true
    end
end
local function walk(mode)
    local W = { n = 0, at = 0 }
    local e0 = 0
    P[#P + 1] = function() e0 = K.errs(); R.reset(); R.on = true; W.at = getTimestampMs(); return true end
    P[#P + 1] = function()
        if getTimestampMs() - W.at < 1500 then return false end
        W.at = getTimestampMs()
        W.n = W.n + 1
        if W.n > 20 then return true end
        local sq = K.ringSq(2, 14, true)
        if sq then K.moveTo(sq:getX() + 0.5, sq:getY() + 0.5) end
        return false
    end
    P[#P + 1] = function()
        R.on = false
        local line, avg = R.line(0, mode .. "-walk", K.errs() - e0)
        if line then say(line:gsub("|s0|", "|nb|")); frames[mode .. "-walk"] = avg else check(false, mode .. " walk recorded frames", "none") end
        K.moveTo(K.hx + 0.5, K.hy + 0.5)
        return true
    end
end
for _, m in ipairs({ { 1, "columns" }, { 2, "onelist" } }) do
    P[#P + 1] = function() setMode(m[1]); K.openPair(); return K.onTabs("loot", "loot") end
    P[#P + 1] = { frames = 40 }
    P[#P + 1] = function()
        local w = ww()
        if m[1] == 2 then
            if w._activeContainer ~= 0 then pcall(function() ZeD_WorldWindow._showAlone(w, w._mainContent, 0) end) end
            local pr = w._zedNearby
            local n = 0
            pcall(function() n = pr._view:size() end)
            say("one list: " .. tostring(pr and #pr._srcs) .. " places, " .. n .. " things")
            check(w._containers[0] ~= nil and w._activeContainer == 0, "the one list is shown in the hellscape")
        else
            check(w._containers[0] == nil, "Columns: no round box")
            say("columns: " .. #(w._containers or {}) .. " containers in reach, shown " .. tostring(w._activeContainer))
        end
        return true
    end
    P[#P + 1] = { frames = 30 }
    P[#P + 1] = function() say("shot " .. K.shot("nb_" .. m[2])); return true end
    P[#P + 1] = { frames = 60 }
    scene(m[2], "still")
    walk(m[2])
end
P[#P + 1] = function()
    setMode(OPT0)
    local c, o = frames["columns-still"], frames["onelist-still"]
    local cw, ow = frames["columns-walk"], frames["onelist-walk"]
    say(string.format("SHARE|nb|columns still %.1f walk %.1f|onelist still %.1f walk %.1f", c or -1, cw or -1, o or -1, ow or -1))
    say("VERDICT " .. (fails == 0 and "PASS" or "FAIL") .. " " .. (fails == 0 and 1 or fails))
    say("DONE")
    return true
end
local function tick()
    R.tick()
    local ph = P[pi]
    if not ph then Events.OnRenderTick.Remove(tick); return end
    if type(ph) == "table" then
        wait = wait + 1
        if wait >= ph.frames then wait = 0; pi = pi + 1 end
        return
    end
    local ok, done = pcall(ph)
    if not ok then fails = fails + 1; say("FAIL a phase threw: " .. tostring(done)); done = true end
    if done then pi = pi + 1 end
end
Events.OnRenderTick.Add(tick)
say("armed")
