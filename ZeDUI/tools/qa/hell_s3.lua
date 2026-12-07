-- ZeDUI/tools/qa/hell_s3.lua  (Dec 7 2026, QA; tag hs3): the hellscape stress pass, step 3 (worst). Stages it on top of
-- the steps before and measures inside it; everything is in hell_kit.lua (run it first). grep "ZEDQA hs3".
if not HELL then
    print("ZEDQA hs3 FAIL hell_kit.lua is not loaded (or refused this save)")
    print("ZEDQA hs3 VERDICT FAIL 1")
    print("ZEDQA hs3 DONE")
    return
end
HELL.run(3, "hs3")
