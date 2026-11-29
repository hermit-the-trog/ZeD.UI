-- ZeDUI/tools/qa/gallery_v2_home_house.lua  (Nov 29 2026, QA; tag ghhouse): the 1.0 gallery's older capture sets in a real place,
-- not on the Irvington drag strip (the director: real places; "Make the shots interesting"). Runs BEFORE zedqa_prelude.lua
-- in a manifest: sets ZEDQA_HOME_AT, so the prelude moves Angel to the living room of the West Point house (12021-12033,7078-7090) and its ZEDQA_HOME and car staging use
-- that place. grep "ZEDQA ghhouse".
ZEDQA_HOME_AT = { x = 12027.5, y = 7080.5, z = 0 }
print("ZEDQA ghhouse home for this run: the living room of the West Point house (12021-12033,7078-7090) (12027,7080)")
local k = 0
local function later() k = k + 1; if k < 2 then return end; Events.OnTick.Remove(later); print("ZEDQA ghhouse DONE") end
Events.OnTick.Add(later)
