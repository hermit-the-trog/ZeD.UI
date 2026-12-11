-- ZeDUI/tools/qa/read_tick_mod_sim.lua  (Dec 11 2026, 1.2): a mod's own read tick on ZeD's read marks
-- Working Knowledge (3717099183) wraps the game's ISInventoryPane:isLiteratureRead so its skill documents show read
-- for good once read (the game's tick goes by a cooldown). ZeD's read marks worked the status out from the game's
-- records alone, so a read document showed Unread in ZeD's lists. This sim loads the real ReadMarks.lua with
-- stand-ins and checks R.compute:
--   GAME   with the game's own function (its file) nothing changes, and the function is never run
--   MOD    a mod's wrap that says read makes an Unread document Read; one it says nothing of stays as ZeD had it
--   KEEP   a status ZeD already has as read is ZeD's (its own lines); a notebook and a non-book are untouched
--   ERROR  a wrap that throws leaves ZeD's status
-- Run from the repo root:  lua51 ZeDUI/tools/qa/read_tick_mod_sim.lua
-- It prints FAIL lines and a last line "read_tick_mod_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]read_tick_mod_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function done()
    print("read_tick_mod_sim: " .. checks .. " checks, " .. failed .. " failed")
    os.exit(failed == 0 and 0 or 1)
end

-- the game's pieces
require = function() end
ZeD = { trDefaults = function() end, tr = function(k) return k end }
function getText(k) return k end
function getTimestampMs() return 0 end
local files = {}
function getFilenameOfClosure(fn) return files[fn] end
local runs = 0
local function gameTick(self, p, item) runs = runs + 1; return false end
files[gameTick] = "media/lua/client/ISUI/ISInventoryPane.lua"
ISInventoryPane = { isLiteratureRead = gameTick }

local fn, err = loadfile(ROOT .. "42/media/lua/client/ZeD/ReadMarks.lua")
check("ReadMarks.lua loads", fn, err)
if not fn then done() end
fn()
local R = ZeD.ReadMarks

local player = { getAlreadyReadPages = function() return 0 end, getPerkLevel = function() return 0 end,
                 isLiteratureRead = function() return false end, hasReadMap = function() return false end,
                 getModData = function() return {} end }
-- a document with pages (unread by the game's records), a map, a notebook
local function book(kind, pages, write)
    return { IsLiterature = function() return true end, getNumberOfPages = function() return pages end,
             canBeWrite = function() return write == true end, getFullType = function() return "WK." .. kind end,
             getType = function() return kind end, hasModData = function() return false end }
end
local doc, other, note = book("SkillDoc", 4), book("Novel", 4), book("Notebook", 0, true)
local mapItem = { IsMap = function() return true end, IsLiterature = function() return false end }

-- GAME
local s = R.compute(player, doc)
check("GAME: an unread document is Unread", s and s.st == "u", s and s.st)
check("GAME: the game's own tick is not run", runs == 0, runs)

-- MOD
local function wkTick(self, p, item)
    if item:getType() == "SkillDoc" then return true end
    return gameTick(self, p, item)
end
files[wkTick] = "C:/steamcmd/steamapps/workshop/content/108600/3717099183/mods/WorkingKnowledge/42/media/lua/client/WK_ContextMenu.lua"
ISInventoryPane.isLiteratureRead = wkTick
s = R.compute(player, doc)
check("MOD: the document the mod has read is Read", s and s.st == "r", s and s.st)
s = R.compute(player, other)
check("MOD: a book it says nothing of stays Unread", s and s.st == "u", s and s.st)

-- KEEP
local seenMap = { IsMap = function() return true end }
player.hasReadMap = function() return true end
s = R.compute(player, mapItem)
check("KEEP: a read map is ZeD's Read", s and s.st == "r" and s.lines[1] == "Tooltip_literature_HasBeenRead", s and s.st)
check("KEEP: a notebook has no mark", R.compute(player, note) == nil)
check("KEEP: a thing that is no book has none", R.compute(player, { IsLiterature = function() return false end }) == nil)

-- ERROR
local function badTick() error("boom") end
files[badTick] = "C:/mods/Broken/media/lua/client/x.lua"
ISInventoryPane.isLiteratureRead = badTick
s = R.compute(player, doc)
check("ERROR: a wrap that throws leaves Unread", s and s.st == "u", s and s.st)

done()
