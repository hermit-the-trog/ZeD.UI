-- ZeDUI/tools/qa/zedqa_modprobe.lua  (Nov 28 2026, QA; tag mprobe): MAIN MENU ONLY. Does the game know the mods copied into
-- Zomboid\mods for a -nosteam run? For each id in ZEDQA_PROBE_IDS (below), getModInfoByID's answer, its folder and its
-- requirements; then every mod folder the game lists (getModDirectories). Read-only: nothing is turned on or off.
-- Written for the evening of Nov 28 2026: copied mods (Authentic Z, Containers! with damnlib, KillCount, Map Legend UI,
-- Bandits, More Traits) were in the save's mod list but the game loaded ZeD_UI alone. grep "ZEDQA mprobe".
local IDS = { "ZeD_UI", "ZeDLoadouts", "Dishes", "SPNCC", "damnlib", "Authentic Z - Current", "isoContainers", "KillCount",
              "MapLegendUI", "Bandits2", "ToadTraits", "1299328280/ToadTraits", "\\ToadTraits", "\\KillCount" }
local function say(s) print("ZEDQA mprobe " .. tostring(s)) end
local t = 0
local function onFE()
    t = t + 1
    if t ~= 90 then return end
    Events.OnFETick.Remove(onFE)
    for _, id in ipairs(IDS) do
        local mi = nil
        pcall(function() mi = getModInfoByID(id) end)
        local dir, req, avail = nil, nil, nil
        if mi then
            pcall(function() dir = mi:getDir() end)
            pcall(function() local r = mi:getRequire(); req = r and tostring(r) end)
            pcall(function() avail = mi:isAvailable() end)
        end
        say(string.format("%-24s known %s  dir %s  requires %s  available %s", id, tostring(mi ~= nil), tostring(dir), tostring(req), tostring(avail)))
    end
    local n, list = 0, {}
    pcall(function()
        local d = getModDirectories()
        n = d:size()
        for i = 0, n - 1 do list[#list + 1] = tostring(d:get(i)):match("[^/\\]+$") end
    end)
    say("the game lists " .. n .. " mod folders: " .. table.concat(list, ", "))
    local on = {}
    pcall(function() local a = getActivatedMods(); for i = 0, a:size() - 1 do on[#on + 1] = tostring(a:get(i)) end end)
    say("on at the main menu (default.txt): " .. table.concat(on, ", "))
    say("DONE")
end
Events.OnFETick.Add(onFE)
