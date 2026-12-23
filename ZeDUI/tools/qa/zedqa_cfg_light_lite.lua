-- ZeDUI/tools/qa/zedqa_cfg_light_lite.lua  (Nov 20 2026, QA; tag cfx): Light theme and the Lite style for the rest of the run, set on ZeD's own options (the
-- values only, then ZeD.Settings.reapplyFromOptions and a layout reset), so the options window agrees with what is on
-- screen. The runner puts ModOptions.ini back after the run. For the deep runs (release_test_<name>.txt). grep "ZEDQA cfx".
local zo = nil
pcall(function() zo = PZAPI.ModOptions:getOptions("ZeD_UI") end)
-- Is what was asked for what the game shows now? (Dec 22 2026, the bug hunt p2-B7: a look that did not take left the
-- whole deep run in the wrong one, and the run said so with a WARN at most)
local function taken(id, v)
    local St = ZeD.Settings
    if id == "textSize" then return ZeD.currentSize == St.sizeKeys[v] end
    if id == "baseTheme" then return ZeD.currentBase == St.baseKeys[v] end
    if id == "lookStyle" then return (St.lite() and true or false) == (v == 2) end
    return false
end
local set, asked = {}, {}
for pair in string.gmatch("baseTheme=2 lookStyle=2", "[^ ]+") do
    local id, v = pair:match("^(.-)=(.+)$")
    local o = zo and zo.dict and zo.dict[id]
    local ok = o ~= nil and pcall(function() o:setValue(tonumber(v)) end)
    set[#set + 1] = id .. "=" .. v .. (ok and "" or " FAILED")
    asked[#asked + 1] = { id, tonumber(v) }
end
pcall(ZeD.Settings.reapplyFromOptions)
local n = 0
local function f()
    n = n + 1
    if n == 20 then pcall(ZeD_Window.resetLayout) end
    if n < 40 then return end
    Events.OnTick.Remove(f)
    local bad = table.concat(set, ", "):find("FAILED", 1, true) ~= nil
    for _, a in ipairs(asked) do
        local ok, on = pcall(taken, a[1], a[2])
        if not (ok and on) then bad = true end
    end
    print("ZEDQA cfx " .. (bad and "FAIL" or "PASS") .. " set " .. table.concat(set, ", ") .. " | now " .. tostring(ZeD.currentBase) .. " " .. tostring(ZeD.currentSize) .. " lite " .. tostring(ZeD.Settings.lite()))
    if bad then print("ZEDQA cfx VERDICT FAIL 1") end
    print("ZEDQA cfx DONE")
end
Events.OnTick.Add(f)
