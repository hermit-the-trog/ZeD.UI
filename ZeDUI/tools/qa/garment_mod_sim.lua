-- ZeDUI/tools/qa/garment_mod_sim.lua  (1.2, Dec 10 2026): clothing's Inspect with a mod's own window on it (Interactive
-- Tailoring), no game running. The real Overrides/Garment.lua.
--   NONE    the game's function: ZeD's card is asked first
--   BEFORE  a mod loaded before ZeD keeps its window; ZeD's card is not asked
--   AFTER   a mod loaded after ZeD keeps its window too
-- Run from the repo root:  lua51 ZeDUI/tools/qa/garment_mod_sim.lua
local checks, failed = 0, 0
local function ok(c, name, d)
    checks = checks + 1
    if not c then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
local say = print
print = function() end
function require() end
local said
local function load(fn, mods)
    said = {}
    ISInventoryPaneContextMenu = { onInspectClothingUI = fn }
    ISGarmentUI, JoypadState = {}, { players = {} }
    ZeD = { Safe = { on = function() return false end }, windowsFor = function() said[#said + 1] = "card"; return false end,
        StepAside = { ownerOfFn = function(f) return mods[f] and { id = "m" } or nil end } }
    ZeD_CharacterWindow = { getWindow = function() end }
    assert(loadfile("42/media/lua/client/ZeD/Overrides/Garment.lua"))()
end
local me = { getPlayerNum = function() return 0 end }
local function game() said[#said + 1] = "game" end
local function theirs() said[#said + 1] = "theirs" end
load(game, {})
ISInventoryPaneContextMenu.onInspectClothingUI(me, {})
ok(table.concat(said, ",") == "card,game", "NONE: ZeD's card first", table.concat(said, ","))
load(theirs, { [theirs] = true })
ISInventoryPaneContextMenu.onInspectClothingUI(me, {})
ok(table.concat(said, ",") == "theirs", "BEFORE: the mod's window, the card not asked", table.concat(said, ","))
load(game, { [theirs] = true })
ISInventoryPaneContextMenu.onInspectClothingUI = theirs
ISInventoryPaneContextMenu.onInspectClothingUI(me, {})
ok(table.concat(said, ",") == "theirs", "AFTER: the mod's window", table.concat(said, ","))
say("garment_mod_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
