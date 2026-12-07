-- ZeDUI/tools/qa/wt_worst.lua  (Dec 7 2026, QA; tag wtw): the window timings in the worst world, after the
-- hellscape's three steps (hell_s1-3). The last part: it tells the driver to stop when it ends.
if not WT then
    print("ZEDQA wtw FAIL wt_kit.lua did not load")
    local n0 = 0
    local function f()
        n0 = n0 + 1
        if n0 < 5 then return end
        Events.OnRenderTick.Remove(f)
        print("ZEDQA wtw VERDICT FAIL 1")
        print("ZEDQA wtw DONE")
    end
    Events.OnRenderTick.Add(f)
    return
end
WT.run("worst", "wtw", true)
