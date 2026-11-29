-- ZeDUI/tools/qa/gallery_v2_home_kitchen.lua  (Nov 29 2026, QA; tag ghkitchen): the 1.0 gallery's older capture sets in a real place,
-- not on the Irvington drag strip (the director: real places; "Make the shots interesting"). Runs BEFORE zedqa_prelude.lua
-- in a manifest: sets ZEDQA_HOME_AT, so the prelude moves Angel to the kitchen of the West Point house and its ZEDQA_HOME and car staging use
-- that place. grep "ZEDQA ghkitchen".
ZEDQA_HOME_AT = { x = 12028.5, y = 7081.5, z = 0 }
print("ZEDQA ghkitchen home for this run: the kitchen of the West Point house (12028,7081)")
local k = 0
local function later() k = k + 1; if k < 2 then return end; Events.OnTick.Remove(later); print("ZEDQA ghkitchen DONE") end
Events.OnTick.Add(later)
