-- ZeDUI/tools/qa/gallery_scene_nolook.lua  (Dec 10 2026, QA; tag snl): before gallery_v2_world.lua in
-- gallery_scenes_keep.txt. The tab scenes go to 30 places; gallery_scene_kit.lua looks round each one itself, so the
-- world script's own look round (and the one at every long move) is off for the run.
GAL_NO_LOOK = true
local function done() Events.OnTick.Remove(done); print("ZEDQA snl DONE") end
Events.OnTick.Add(done)
