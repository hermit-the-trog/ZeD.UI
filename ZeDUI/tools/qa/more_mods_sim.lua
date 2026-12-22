-- ZeDUI/tools/qa/more_mods_sim.lua  (1.2, Dec 10 2026): pieces of other mods that have a place in ZeD, no game running.
--   PLAYERS  True Music's and True Moozic's boomboxes, walkmans, CD players and hi-fi open the mods' own window where
--            the mod loads before ZeD (Overrides/RadioWindow.lua); any other set is ZeD's, and so is theirs once their
--            own wrapper is on top and passed it on
--            (and 3D Working TVs & Radios' sets in the room the game's window, where its buttons are)
--   A-LIFE   Project A-Life's map marks are drawn on ZeD's map (ModSupport/ProjectALifeNPCs.lua)
-- Run from the repo root:  lua51 ZeDUI/tools/qa/more_mods_sim.lua
local ROOT = "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function ok(c, name, d)
    checks = checks + 1
    if not c then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local function jlist(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end
instanceof = function(v, c) return type(v) == "table" and v.class == c end

-- PLAYERS
local function item(ty) return { class = "Radio", getFullType = function() return ty end } end
local function world(sprite, id, lying)
    return { class = "IsoWaveSignal", getModData = function() return { RadioItemID = id } end,
        getSprite = function() return sprite and { getName = function() return sprite end } end,
        getSquare = function() return { getWorldObjects = function()
            local l = {}
            for _, ty in ipairs(lying or {}) do l[#l + 1] = { getItem = function() return item(ty) end } end
            return jlist(l)
        end } end }
end
local function part(ty) return { class = "VehiclePart", getInventoryItem = function() return ty and item(ty) end } end
local function routes(owner)
    local S = slurp(ROOT .. "Overrides/RadioWindow.lua")
    local a = assert(S:find("local function modsOwn(", 1, true), "modsOwn")
    local b = select(2, S:find("\nend\n", assert(S:find("local function hookActivate()", 1, true)), true))
    local went
    getPlayer = function() return "p" end
    ZeD = { Safe = { on = function() return false end }, WorldRoutes = { radio = function() went = "zed"; return true end },
            StepAside = { ownerOfFn = function() return owner end } }
    ISRadioWindow = { activate = function() went = "mod" end }
    assert(loadstring(S:sub(a, b) .. "\nhookActivate()"))()
    return function(d, p) went = nil; ISRadioWindow.activate(p or "p", d); return went end
end
local go = routes({ id = "x" })
ok(go(item("Base.CDplayer")) == "zed", "without them every set is ZeD's")
TCMusic = { ItemMusicPlayer = { ["T.Boombox"] = "s" }, WalkmanPlayer = { ["T.Walkman"] = "s" }, WorldMusicPlayer = { ["T.Boombox"] = "s", s_62 = "s_62" } }
ok(go(item("T.Boombox")) == "mod" and go(item("T.Walkman")) == "mod", "a boombox and a walkman open the mod's window")
ok(go(world("s_62")) == "mod" and go(world("vanilla", 5, { "T.Boombox" })) == "mod", "and one standing in the room")
ok(go(world("vanilla")) == "zed" and go(world("vanilla", 5, { "Base.RadioRed" })) == "zed" and go(item("Base.RadioRed")) == "zed", "any other set is ZeD's")
ok(go(world("vanilla", 5, { "T.Walkman" })) == "zed", "a walkman on the floor too")
ok(go(item("T.Boombox"), "other") == "zed", "and another player's")
HiFiDevices, CustomCDMusic = { ["T.HiFi"] = true }, { CustomDevices = { ["T.CD"] = true } }
ok(go(item("T.CD")) == "mod" and go(part("T.HiFi")) == "mod" and go(world(nil, 5, { "T.HiFi" })) == "mod", "a CD player, a hi-fi in a car and on the floor")
ok(go(part("Base.HamRadio1")) == "zed" and go(part(nil)) == "zed", "any other car radio is ZeD's")
go = routes(nil)
ok(go(item("T.Boombox")) == "zed", "with the mod's wrapper on top, what it passes on is ZeD's")
TCMusic, HiFiDevices, CustomCDMusic = nil, nil, nil
ViewpointTV_Client = {}
ok(go(world("tv")) == "mod", "3D Working TVs: a set in the room opens the game's window, with the mod's buttons")
ok(go(item("Base.RadioRed")) == "zed" and go(part("Base.HamRadio1")) == "zed", "and a radio in hand or in a car ZeD's")
ViewpointTV_Client = nil

-- A-LIFE
local added
local function alife(active)
    added = nil
    getActivatedMods = function() return jlist(active) end
    require = function() end
    ZeD = { MapsTab = { addExtension = function(id, x) added = x end }, MapsTabExt = { pointer = function() return 7, 9 end },
            GameMap = { up = function() return false end } }
    assert(loadfile(ROOT .. "ModSupport/ProjectALifeNPCs.lua"))()
end
alife({ "ZeD_UI" })
ok(added == nil, "without A-Life: nothing")
alife({ "\\ProjectALifeNPCs" })
local got
ProjectALife = { MapLabels = { draw = function(t, api, w, h) got = { t:getMouseX(), t:getMouseY(), api, w, h, t.mark } end } }
local mp = { mapAPI = "api", mark = "map", getWidth = function() return 300 end, getHeight = function() return 200 end }
added.drawMap(mp)
ok(got and got[1] == 7 and got[2] == 9 and got[3] == "api" and got[4] == 300 and got[5] == 200 and got[6] == "map", "its marks are drawn on ZeD's map, at its pointer")
local n, realPrint = 0, print
print = function() n = n + 1 end
ProjectALife.MapLabels.draw = function() error("no") end
for _ = 1, 5 do added.drawMap(mp) end
print = realPrint
ok(n == 1, "an error of its own is said once", n)
-- its right-click (Dec 22 2026)
local menuUp, asked = false, nil
function getPlayerContextMenu(pn) return { getIsVisible = function() return menuUp end } end
ok(added.groundMenu(mp, nil, 5, 6) == false, "an older version: no menu of its own")
ProjectALife.MapLabels.rightClick = function(m, x, y, up) asked = { m.mark, x, y, up }; return x > 0 end
ok(added.groundMenu(mp, nil, 5, 6) == true and asked[1] == "map" and asked[2] == 5 and asked[3] == 6 and asked[4] == false, "a right-click on the map: its rows")
menuUp = true
ok(added.groundMenu(mp, nil, 5, 6) == true and asked[4] == true, "with another mod's menu up: its rows join it")
ok(added.groundMenu(mp, nil, 0, 6) == false, "nothing of its own there: no menu")
ok(added.groundMenu({ mapAPI = "api" }, nil, 5, 6) == false, "a map its marks were never drawn on: nothing")

print("more_mods_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
