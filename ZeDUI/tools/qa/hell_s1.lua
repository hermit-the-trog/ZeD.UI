-- ZeDUI/tools/qa/hell_s1.lua  (Dec 7 2026, QA; tag hs1): the hellscape stress pass, step 1 (heavy). Stages it on top of
-- the steps before and measures inside it; everything is in hell_kit.lua (run it first). grep "ZEDQA hs1".
if not HELL then
    print("ZEDQA hs1 FAIL hell_kit.lua is not loaded (or refused this save)")
    print("ZEDQA hs1 VERDICT FAIL 1")
    print("ZEDQA hs1 DONE")
    return
end
HELL.run(1, "hs1")
