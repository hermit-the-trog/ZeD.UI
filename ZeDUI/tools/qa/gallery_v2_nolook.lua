-- ZeDUI/tools/qa/gallery_v2_nolook.lua  (Nov 29 2026, QA; tag nlk): for a test only, before gallery_v2_world.lua: the rooftop
-- look stays off (GAL_NO_LOOK), so a test sees the new world's black as it is. grep "ZEDQA nlk".
GAL_NO_LOOK = true
print("ZEDQA nlk the rooftop look is off for this run")
local k = 0
local function later() k = k + 1; if k < 2 then return end; Events.OnTick.Remove(later); print("ZEDQA nlk DONE") end
Events.OnTick.Add(later)
