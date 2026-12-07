-- ZeDUI/tools/qa/wt_first.lua  (Dec 7 2026, QA; tag wfo): sets wt_prof.lua to time only the right-click menu, three
-- times with ZeD and three on the game's own windows, the Context menu setting on the List (the QA setting). Run in a
-- fresh game each time (wt_first_only.txt) so the first try is the session's first menu. (DONE a few frames after
-- the load, as the runner reads it.)
WT_PROF_OPTS = { pick = { zed = { "walk_menu" }, game = { "walk_menu" } }, reps = 3, style = 2 }
local n0 = 0
local function f()
    n0 = n0 + 1
    if n0 < 5 then return end
    Events.OnRenderTick.Remove(f)
    print("ZEDQA wfo PASS wt_prof set to the right-click menu, 3 tries each")
    print("ZEDQA wfo DONE")
end
Events.OnRenderTick.Add(f)
