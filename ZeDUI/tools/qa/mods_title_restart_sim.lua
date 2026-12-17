-- ZeDUI/tools/qa/mods_title_restart_sim.lua  (Dec 17 2026, Build): a mod that ships the game's title painting
-- (media/ui/Title.png, a menu background mod such as L4D2 Zombie Siege background) turned on or off asks for a restart
-- on the Mods screen, not a reload (QA, Dec 14: the picture stayed after the reload). ZeD_MainMenuMods.lua.
--   lua ZeDUI/tools/qa/mods_title_restart_sim.lua   (from the repo root)
local pass, fail = 0, 0
local function ok(c, what) if c then pass = pass + 1 else fail = fail + 1; print("FAIL " .. what) end end

local src = assert(io.open("42/media/lua/client/ZeD/ZeD_MainMenuMods.lua", "rb")):read("*a"):gsub("\r\n", "\n")
local a = src:find("local shipsTitle = {}", 1, true)
local b = src:find("\nend\n", a, true)
assert(a and b, "titleMod not found")
local asked = 0
local FILES = { l4d2 = { "media/ui/Title.png", "media/ui/Title2.png", "media/ui/Title_lightning.png" }, other = { "media/ui/Icon.png" } }
listFilesInModDirectory = function(id, dir)
    asked = asked + 1
    local t = FILES[id]
    if not t then return nil end
    return { size = function() return #t end, get = function(_, j) return t[j + 1] end }
end
local titleMod = assert(loadstring(src:sub(a, b + 4) .. "\nreturn titleMod"))()
ok(titleMod("l4d2") == true, "a mod with media/ui/Title.png is a title mod")
ok(titleMod("other") == false, "a mod without it is not")
ok(titleMod("none") == false, "a mod with no media/ui folder is not")
local n = asked
titleMod("l4d2")
ok(asked == n, "asked once per mod")

-- pendingNow: such a mod changed says restart, with Quit to restart (the second return)
local p = src:sub((src:find("function ZeD_MMMods:pendingNow()", 1, true)))
p = p:sub(1, p:find("\nend\n", 1, true))
ok(p:find("titleMod(d.modId)", 1, true) ~= nil, "pendingNow asks each changed mod")
ok(p:find('return ZeD.tr("UI_ZeD_Mods_PendingTitle", text), true', 1, true) ~= nil, "a title mod changed: the restart line, and Quit to restart")
local en = assert(io.open("42/media/lua/shared/Translate/EN/UI.json", "rb")):read("*a")
ok(en:find('"UI_ZeD_Mods_PendingTitle"', 1, true) ~= nil, "the line is in English")

print(("mods_title_restart_sim: %d checks, %d failed"):format(pass + fail, fail))
if fail > 0 then os.exit(1) end
