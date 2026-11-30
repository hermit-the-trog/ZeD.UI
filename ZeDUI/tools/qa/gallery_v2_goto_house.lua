-- ZeDUI/tools/qa/gallery_v2_goto_house.lua  (Nov 29 2026, QA; tag gogh): mid-run, Jon to the living room of the West Point
-- house (12021-12033,7078-7090), so the indoor half of gallery_b19_a.lua (laundry, ovens, radios, TV) finds its room there,
-- not in the drag strip grandstand. Needs gallery_v2_world.lua (GAL_GO) earlier in the run; then waits for the place to
-- load and for the look round (GAL_VANTAGE: the rooftops and every room near, two turns in each) to finish, at most 2 min.
if not GAL_GO then print("ZEDQA gogh ERR no GAL_GO (gallery_v2_world.lua did not run)"); print("ZEDQA gogh DONE"); return end
GAL_GO(12027, 7080, "SE", "the living room of the West Point house")
local k = 0
local function later()
    k = k + 1
    if k < 300 then return end
    if k < 7200 and GAL_VANTAGE_BUSY and GAL_VANTAGE_BUSY() then return end
    Events.OnTick.Remove(later)
    print("ZEDQA gogh DONE")
end
Events.OnTick.Add(later)
