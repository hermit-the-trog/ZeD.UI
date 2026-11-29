-- ZeDUI/tools/qa/gallery_v2_safe.lua  (Nov 29 2026, QA; tag sfe): keeps Angel alive in the 1.0 gallery's new world.
-- The director, Nov 29: "You died". The older QA capture sets (gallery_b11_t1c/t1g, gallery_b13_farm) run after
-- zedqa_prelude.lua, which moves the character to the Irvington drag strip (925,13040). In the old ZeD-QA save that
-- ground had long been cleared; the new world (Saves/Sandbox/ZeD-Shots-Gallery) still has its zombies there, and
-- zedqa_moodles.lua turns god mode off for a moment so the moodles can come on: Angel was bitten and bled out.
-- This script takes away every zombie within 40 squares of him now, then every half second any zombie that comes
-- within 20 squares (none of these sets places zombies of its own), so no zombie reaches him while god mode is off.
-- The run's world goes back to its fresh copy after (galw_body.ps1 Fresh). Prints "ZEDQA sfe" lines and DONE.
local function say(s) print("ZEDQA sfe " .. tostring(s)) end
local function sweep(r)
    local p = getPlayer()
    if not p then return 0 end
    local n = 0
    pcall(function()
        local l = getCell():getZombieList()
        local gone = {}
        for i = 0, l:size() - 1 do
            local z = l:get(i)
            if math.abs(z:getX() - p:getX()) < r and math.abs(z:getY() - p:getY()) < r then gone[#gone + 1] = z end
        end
        for _, z in ipairs(gone) do
            pcall(function() z:removeFromWorld() end)
            pcall(function() z:removeFromSquare() end)
            n = n + 1
        end
    end)
    return n
end
local first = sweep(40)
pcall(function() getPlayer():setGodMod(true) end)
say("zombies within 40 squares taken away: " .. first .. "; god mode on")
local t, total = 0, 0
local function keep()
    t = t + 1
    if t % 30 ~= 0 then return end
    local n = sweep(20)
    if n > 0 then total = total + n; say("zombies that came within 20 squares taken away: " .. n .. " (" .. total .. " so far)") end
end
Events.OnTick.Add(keep)
local k = 0
local function later() k = k + 1; if k < 2 then return end; Events.OnTick.Remove(later); say("DONE") end
Events.OnTick.Add(later)
