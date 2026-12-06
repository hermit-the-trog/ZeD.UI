-- ZeDUI/tools/qa/p296_watch.lua  (Dec 6 2026, QA; punch 296, a click in the game world rolls the windows): a watcher
-- for checks by hand with the real mouse. Logs, in ms from the case's mark: each press the game hands to the world
-- (OnMouseDown / OnRightMouseDown fire only for a press no window took) and each change of the two windows' halves
-- ("i/I" inventory side rolled, "d/D" drawer side rolled, "r/R" the whole window rolled; capitals = rolled).
--   ZQ296.reset(pinned)  pins (true) or unpins (false) both halves of both windows, unrolls them, clears the log
--   ZQ296.dump()         the log as lines (say each one in the calling chunk: the bridge tags say by its go)
-- Run once through the bridge (Clk-Lua (Get-Content p296_watch.lua -Raw)); grep "ZEDQA clk".
ZQ296 = ZQ296 or {}
local Z = ZQ296
local H = ZeD.Halves
local function st(w)
    local s = w and w._halves
    if not s then return "?" end
    return (s.inv.rolled and "I" or "i") .. (s.drawer.rolled and "D" or "d") .. (w._rolled and "R" or "r")
end
local function wins() return ZeD_CharacterWindow.getWindow(), ZeD_WorldWindow.getWindow() end
local function now() return getTimestampMs() - (Z.mark or 0) end
function Z.reset(pinned)
    for _, w in ipairs({ wins() }) do
        H.setPin(w, "inv", pinned); H.setPin(w, "drawer", pinned); H.showAll(w)
    end
    Z.log = {}; Z.mark = getTimestampMs(); Z.last = nil
end
function Z.dump()
    local out = {}
    for _, l in ipairs(Z.log or {}) do out[#out + 1] = l end
    local c, w = wins()
    out[#out + 1] = ("now " .. now() .. " ms: char " .. st(c) .. " world " .. st(w) .. ", pins char " .. tostring(H.isPinned(c, "inv")) .. "/" .. tostring(H.isPinned(c, "drawer")) .. " world " .. tostring(H.isPinned(w, "inv")) .. "/" .. tostring(H.isPinned(w, "drawer")))
    return out
end
if not Z.on then
    Z.on = true
    Events.OnMouseDown.Add(function() if Z.log then Z.log[#Z.log + 1] = now() .. " ms: left press on the world" end end)
    Events.OnRightMouseDown.Add(function() if Z.log then Z.log[#Z.log + 1] = now() .. " ms: right press on the world" end end)
    Events.OnTick.Add(function()
        if not Z.log then return end
        local c, w = wins()
        local k = "char " .. st(c) .. " world " .. st(w)
        if k ~= Z.last then Z.last = k; Z.log[#Z.log + 1] = now() .. " ms: " .. k end
    end)
end
say("p296 watcher on")
say("END")
