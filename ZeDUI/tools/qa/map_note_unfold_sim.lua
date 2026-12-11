-- ZeDUI/tools/qa/map_note_unfold_sim.lua  (Dec 10 2026; the Maps tab's note box over Unfold and Fold)
-- The REAL openPopout, closePopout and the note box's making, cut out of MapsTab.lua, on stubs of the window.
--   UNFOLD  the words typed in the drawer's note box are in the unfolded map's box (the tool in hand stays, as it was)
--   FOLD    the words typed on the unfolded map come back to the drawer, with or without a box there already
--   PAPER   a paper map's box starts at the default word and leaves the world map's words alone
-- Run from the repo root:  lua51 ZeDUI/tools/qa/map_note_unfold_sim.lua
-- It prints FAIL lines and a last line "map_note_unfold_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]map_note_unfold_sim%.lua$", "")

local checks, failed = 0, 0
local function check(name, got, want)
    checks = checks + 1
    if got ~= want then
        failed = failed + 1
        print("FAIL " .. name .. " (" .. tostring(got) .. ", not " .. tostring(want) .. ")")
    end
end

-- anything asked of a stub panel is there and does nothing
local function panel()
    return setmetatable({}, { __index = function(_, k)
        if string.sub(k, 1, 1) == "_" then return nil end
        return function() return 100 end
    end })
end
local function box(text)
    local b = panel()
    b.words = text
    b.getText = function(self) return self.words end
    b.setText = function(self, t) self.words = t end
    return b
end
ISTextEntryBox = { new = function(_, text) return box(text) end }
ZeD_Window = { new = function() return panel() end }
ZeD_Panel = { new = function() return panel() end }
ISPanel = {}
function getCore() return panel() end
function getText(k) return k end
ZeD = { T = { px = function(n) return n end }, tr = function(k) return k end, MapsTab = { _openPops = {} }, uiSound = function() end,
        MapNotes = { NOTE_MAX_CHARS = 45 } }

local f = io.open(ROOT .. "42/media/lua/client/ZeD/MapsTab.lua", "rb")
local src = f and string.gsub(f:read("*a"), "\r\n", "\n") or ""
if f then f:close() end
local function cut(from, to)
    local a = string.find(src, from, 1, true)
    local b = a and string.find(src, to, a, true)
    check("in MapsTab.lua: " .. from, a ~= nil and b ~= nil, true)
    return string.sub(src, a, b + #to - 1)
end
local chunk = "local Ext = { mapGone = function() end }\nlocal MAP_TEXT_INPUT_H = 24\n"
    .. cut("function ZeD.MapsTab.openPopout(win, paperItem)", "\nend\n")
    .. cut("function ZeD.MapsTab.closePopout(win, keepWorld)", "\nend\n")
    .. "function BOX(win, panel)\nlocal T = ZeD.T\n" .. cut("    if not win._mapTextEntry then\n        ", "\n    end\n") .. "end\n"
assert(loadstring(chunk, "=MapsTab.lua (cut)"))()
local M, content = ZeD.MapsTab, panel()
local DEF = "UI_ZeD_Map_NoteDefault"
local function words(win) BOX(win, content); return win._mapTextEntry:getText() end
local player = { playSoundLocal = function() end }

local w = { _playerObj = player }
check("the first box starts at the default word", words(w), DEF)
w._mapTextEntry:setText("Base here")
w._mapActiveTool = "text"
M.openPopout(w)
check("UNFOLD: the typed words", words(w), "Base here")
check("UNFOLD: the note is still in hand", w._mapActiveTool, "text")
w._mapTextEntry:setText("Bad roads")
M.closePopout(w)
check("FOLD: the words typed on the big map", words(w), "Bad roads")
M.openPopout(w)
check("UNFOLD again", words(w), "Bad roads")
M.closePopout(w)

-- a note's words being changed: the click puts the box's words on that note, so they must be its own
w._mapTextEntry:setText("Water tower")
w._mapEdit = { sym = {}, api = {} }
M.openPopout(w)
check("UNFOLD while a note's words are changed", words(w), "Water tower")
check("UNFOLD while a note's words are changed: still that note", w._mapEdit ~= nil, true)
w._mapTextEntry:setText("")
M.closePopout(w)
check("FOLD: an emptied box stays empty", words(w), "")
w._mapTextEntry:setText("Mine")

-- a paper map
local paper = { getName = function() return "Muldraugh map" end }
M.openPopout(w, paper)
check("PAPER: its box starts at the default word", words(w), DEF)
w._mapTextEntry:setText("on the paper")
M.closePopout(w)
check("PAPER: the world map's words are kept", words(w), "Mine")

-- unfolded by the Map key, the drawer never drawn: no box to park, and none to come back to
local k = { _playerObj = player }
M.openPopout(k)
check("KEY: the default word", words(k), DEF)
k._mapTextEntry:setText("Spawn")
M.closePopout(k)
check("KEY: the drawer's first box takes the words", words(k), "Spawn")

print("map_note_unfold_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
