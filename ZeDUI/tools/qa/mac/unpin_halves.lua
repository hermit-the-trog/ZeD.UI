-- ZeDUI/tools/qa/mac/unpin_halves.lua  (Dec 7 2026, QA on the Mac laptop; tag unp)
-- Unpins all four halves of the Character and World windows (inventory and tab sides), as a player who never pinned
-- them has it, so the roll-up checks see ZeD's own timers: 2 s after the pointer leaves, or at once on a click in the
-- game world. The prelude pins the windows for the suites; this undoes that for the rest of the run only (the staged
-- copy). grep "ZEDQA unp".
ZEDQA_FEEL_SECS = 240   -- (the timer after this runs 240 s for these checks)
local H = ZeD and ZeD.Halves
local n = 0
for _, m in ipairs({ ZeD_CharacterWindow, ZeD_WorldWindow }) do
    local w = m and m.getWindow and m.getWindow(0)
    if w and H then
        w.pinned = false
        for _, half in ipairs({ "inv", "drawer" }) do
            if pcall(H.setPin, w, half, false) then n = n + 1 end
        end
    end
end
pcall(function() getPlayer():getModData().ZeD_WinPinned = { charInv = false, charTabs = false, worldInv = false, worldTabs = false } end)
print("ZEDQA unp unpinned " .. n .. " halves; pinned now: char " .. tostring(H and H.isPinned(ZeD_CharacterWindow.getWindow(0), "inv")) .. "/" .. tostring(H and H.isPinned(ZeD_CharacterWindow.getWindow(0), "drawer")))
local k = 0
local function later() k = k + 1; if k < 20 then return end; Events.OnTick.Remove(later); print("ZEDQA unp DONE") end
Events.OnTick.Add(later)
