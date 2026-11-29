-- ZeDUI/tools/qa/sw_fixguard.lua  (Nov 29 2026, QA; tag swfg): Build's repairs guard (fix/pause-mods-tick, ZeD.getFixes in
-- Atoms.lua), checked the direct way. In the top-1,000 sweep the game's FixingManager.getFixes threw a Java
-- NullPointerException ("Fixing.getRequiredItem() is null") from ZeD's item card in two batches, and the mod behind it was
-- not found. Here a fixing script with no Require is parsed into the game (a stand-in for that mod), then:
--   1. the game's own FixingManager.getFixes on an item throws (the stand-in reproduces the sweep's error), or the
--      check says it could not be reproduced;
--   2. ZeD.getFixes on the same item returns without an error.
-- Read-only for the save: the parsed script lives in memory for this run only. grep "ZEDQA swfg".
local tag = "swfg"
local function say(s) print("ZEDQA " .. tag .. " " .. tostring(s)) end
local S = { t = 0, fails = 0, passes = 0 }
local function check(ok, what, detail)
    if ok then S.passes = S.passes + 1; say("PASS " .. what .. (detail and (" | " .. tostring(detail)) or ""))
    else S.fails = S.fails + 1; say("FAIL " .. what .. (detail and (" | " .. tostring(detail)) or "")) end
    return ok
end
local function finish()
    say("end: " .. S.passes .. " pass, " .. S.fails .. " fail")
    say(S.fails == 0 and ("VERDICT PASS " .. S.passes) or ("VERDICT FAIL " .. S.fails))
    say("DONE")
end
local function onTick()
    S.t = S.t + 1
    if S.t ~= 60 then return end
    Events.OnTick.Remove(onTick)
    check(ZeD ~= nil and type(ZeD.getFixes) == "function", "ZeD.getFixes is there (the branch's guard)", tostring(ZeD and ZeD.getFixes))
    local item = nil
    pcall(function() item = instanceItem("Base.Hammer") end)
    if not check(item ~= nil, "a hammer to ask about") then finish(); return end
    -- the game's own lookup before the stand-in: it should not throw
    local ok0, e0 = pcall(function() return FixingManager.getFixes(item) end)
    say("NOTE the game's getFixes before the stand-in: " .. (ok0 and "no error" or tostring(e0)))
    -- the stand-in: a fixing script with no Require
    -- (ScriptManager.ParseScript(ScriptLoadMode, String) in 42.22: javap)
    local text = "module Base { fixing ZeDQA_NoRequire { Fixer = Hammer, ConditionModifier = 1.0, } }"
    local parsed, perr = pcall(function()
        local mode = ScriptLoadMode and ScriptLoadMode.Init
        if mode == nil then error("ScriptLoadMode is not open to Lua") end
        getScriptManager():ParseScript(mode, text)
    end)
    say("NOTE the stand-in parsed: " .. tostring(parsed) .. (parsed and "" or (" " .. tostring(perr))))
    local ok1, e1 = pcall(function() return FixingManager.getFixes(item) end)
    local repro = not ok1
    say("NOTE the game's getFixes after the stand-in: " .. (ok1 and "no error" or tostring(e1)))
    if repro then check(true, "the stand-in reproduces the sweep's error in the game's own getFixes", tostring(e1):sub(1, 160))
    else say("NOTE the stand-in did not make the game's getFixes throw: the guard is only checked to run") end
    local ok2, e2 = pcall(function() return ZeD.getFixes(item) end)
    check(ok2, "ZeD.getFixes on the same hammer returns without an error" .. (repro and " (with the game's own call throwing)" or ""), ok2 and nil or tostring(e2))
    finish()
end
say("start")
Events.OnTick.Add(onTick)
