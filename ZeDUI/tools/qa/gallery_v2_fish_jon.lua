-- ZeDUI/tools/qa/gallery_v2_fish_jon.lua  (Nov 30 2026, QA; tag fjn): before gallery_cinema_laura2.lua in the 1.0 gallery's
-- fishing run (gallery_v2_fish.txt): Jon Zomboid kept as he is (no Laura look or name) and the fishing shot only, at a
-- West Point shore first. grep "ZEDQA fjn".
CLAU2_JON = true
CLAU2_ONLY = "fishing"
print("ZEDQA fjn Jon kept, the fishing shot only")
-- (Nov 30 2026: DONE printed as the file loads came before the runner listened, and the run stopped here; a few ticks on)
local k = 0
local function later() k = k + 1; if k < 10 then return end; Events.OnTick.Remove(later); print("ZEDQA fjn DONE") end
Events.OnTick.Add(later)
