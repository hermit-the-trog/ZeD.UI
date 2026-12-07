-- ZeDUI/tools/qa/wt_plain.lua  (Dec 7 2026, QA; tag wtp): the window timings in the plain world, before the
-- hellscape is staged. Needs wt_kit.lua (WT) and wt_drive.ps1 running beside the game (wt_run.ps1 starts it).
if not WT then
    print("ZEDQA wtp FAIL wt_kit.lua did not load")
    local n0 = 0
    local function f()
        n0 = n0 + 1
        if n0 < 5 then return end
        Events.OnRenderTick.Remove(f)
        print("ZEDQA wtp VERDICT FAIL 1")
        print("ZEDQA wtp DONE")
    end
    Events.OnRenderTick.Add(f)
    return
end
WT.run("plain", "wtp", false)
