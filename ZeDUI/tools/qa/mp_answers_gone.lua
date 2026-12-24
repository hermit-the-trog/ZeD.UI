-- ZeDUI/tools/qa/mp_answers_gone.lua  (Dec 23 2026, QA; tag mp_ansgo): on the admin's game, while bob closes his (mp_answers_quit.lua, the line
-- before). It checks that he has left the server and then waits 80 seconds, so his program is gone before the next B line:
-- mp_run.ps1 looks then whether his game runs, and starts it only when it does not. Was it still closing, the B scripts
-- after this one would be sent to a game on its way out and fail without having looked at anything. After rt_kit.lua.
-- That the game really was closed and started again stands in the report: "bob's game starts" is there twice.
if not RT then error("mp_answers_gone: rt_kit.lua first") end
local Q = RT.make("mp_ansgo")
Q.maySkip = {}
Q.waitFor(5, 1800, function() return getPlayerFromUsername("bob") == nil end, function(ok)
    Q.check(ok, "set-up: bob has left the server", ok and "he is not on this game's map" or "he is still here")
end)
Q.waitMs(80000)
Q.mark()
Q.start()
