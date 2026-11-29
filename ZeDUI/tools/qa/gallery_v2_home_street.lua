-- ZeDUI/tools/qa/gallery_v2_home_street.lua  (Nov 29 2026, QA; tag ghstreet): the 1.0 gallery's older capture sets in a real place,
-- not on the Irvington drag strip (the director: real places; "Make the shots interesting"). Runs BEFORE zedqa_prelude.lua
-- in a manifest: sets ZEDQA_HOME_AT, so the prelude moves Angel to West Point's main street, outside the cafe and its ZEDQA_HOME and car staging use
-- that place. grep "ZEDQA ghstreet".
ZEDQA_HOME_AT = { x = 11966.5, y = 6895.5, z = 0 }
print("ZEDQA ghstreet home for this run: West Point's main street, outside the cafe (11966,6895)")
local k = 0
local function later() k = k + 1; if k < 2 then return end; Events.OnTick.Remove(later); print("ZEDQA ghstreet DONE") end
Events.OnTick.Add(later)
