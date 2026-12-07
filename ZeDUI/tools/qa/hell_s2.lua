-- ZeDUI/tools/qa/hell_s2.lua  (Dec 7 2026, QA; tag hs2): the hellscape stress pass, step 2 (heavier). Stages it on top of
-- the steps before and measures inside it; everything is in hell_kit.lua (run it first). grep "ZEDQA hs2".
if not HELL then
    print("ZEDQA hs2 FAIL hell_kit.lua is not loaded (or refused this save)")
    print("ZEDQA hs2 VERDICT FAIL 1")
    print("ZEDQA hs2 DONE")
    return
end
HELL.run(2, "hs2")
