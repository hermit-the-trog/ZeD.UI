-- ZeDUI/tools/qa/gallery_v2_home_shore.lua  (Nov 30 2026, QA; tag ghshore): the 1.0 gallery's fishing run starts at the
-- shore zedqa_fishing_tab_live.lua fishes from (13913,4555, open water to the east), not the Irvington drag strip.
-- Runs BEFORE zedqa_prelude.lua: sets ZEDQA_HOME_AT, so the prelude and every script's way home use the shore.
-- grep "ZEDQA ghshore".
ZEDQA_HOME_AT = { x = 13913.5, y = 4555.5, z = 0 }
print("ZEDQA ghshore home for this run: the shore at 13913,4555")
local k = 0
local function later() k = k + 1; if k < 2 then return end; Events.OnTick.Remove(later); print("ZEDQA ghshore DONE") end
Events.OnTick.Add(later)
