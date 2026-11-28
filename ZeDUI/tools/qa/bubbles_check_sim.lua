-- ZeDUI/tools/qa/bubbles_check_sim.lua  (Nov 28 2026, Build; Hermit: "a green check, in a smaller bubble")
-- The icon note, ZeD.Bubbles.noteIcon (ZeD_Bubbles.lua), with no game running: the real noteIcon and drawIcon are cut
-- out of the file and run on stubs. It checks:
--   ADD    a check note goes on the player's stack with kind "check", one line, the icon's width
--   AGAIN  the same kind again restarts its time and moves it to the top, no second note
--   CAP    the stack keeps B.NOTE_N notes
--   DRAW   the mark is the balloons' 7 x 7 check, every cell drawn in the colour given; an unknown kind draws nothing
--   WIRE   drawNotes draws an icon note's mark in T.positive; the add-on API lists the point
-- Run from the repo root:  lua51 ZeDUI/tools/qa/bubbles_check_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]bubbles_check_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local f = io.open(ROOT .. "42/media/lua/client/ZeD/ZeD_Bubbles.lua", "rb"); local src = f:read("*a"):gsub("\r\n", "\n"); f:close()
local a = src:find("B.ICON_ROWS = ", 1, true)
local b = src:find("-- the notes to draw for a player now", 1, true)
check("the pieces are found", a and b)
if not (a and b) then print("bubbles_check_sim: " .. checks .. " checks, " .. failed .. " failed"); os.exit(1) end
local NOW = 1000
function getTimestampMs() return NOW end
local cells = {}
local function rectA(cv, x, y, w, h, c, al) cells[#cells + 1] = { x, y, w, h, c } end
local B = { _notes = {}, NOTE_N = 3 }
assert(loadstring("local B, rectA = ...\n" .. src:sub(a, b - 1)))(B, rectA)

-- ADD
local n = B.noteIcon(0, "check")
check("ADD: a note comes back", n ~= nil)
check("ADD: on player 0's stack with kind check", B._notes[0] and B._notes[0][1] == n and n.kind == "check" and n.icon == "check")
check("ADD: one empty line, the icon's width", #n.lines == 1 and n.lines[1] == "" and n.tw == B.ICON_W)
check("ADD: an unknown kind adds nothing", B.noteIcon(0, "star") == nil and #B._notes[0] == 1)
-- AGAIN
B._notes[0][2] = { text = "x", ms = NOW }
NOW = 2000
local n2 = B.noteIcon(0, "check")
check("AGAIN: the same note, its time restarted", n2 == n and n.ms == 2000)
check("AGAIN: moved to the top, no second check", #B._notes[0] == 2 and B._notes[0][2] == n)
-- CAP
for i = 1, 4 do B._notes[1] = B._notes[1] or {}; table.insert(B._notes[1], { text = "t" .. i, ms = 0 }) end
B.noteIcon(1, "check")
check("CAP: the stack keeps NOTE_N", #B._notes[1] == B.NOTE_N and B._notes[1][#B._notes[1]].kind == "check")
-- DRAW
local GREEN = { r = 0, g = 1, b = 0 }
cells = {}
B.drawIcon(nil, "check", 10, 20, GREEN, 1)
local want = 0
for _, row in ipairs(B.ICON_ROWS.check) do for i = 1, #row do if row:sub(i, i) == "#" then want = want + 1 end end end
local allGreen, inBox = true, true
for _, c in ipairs(cells) do
    if c[5] ~= GREEN then allGreen = false end
    if c[1] < 10 or c[1] > 16 or c[2] < 20 or c[2] > 26 then inBox = false end
end
check("DRAW: every cell of the check drawn", #cells == want and want > 0, #cells .. "/" .. want)
check("DRAW: in the colour given, inside 7 x 7", allGreen and inBox)
cells = {}
B.drawIcon(nil, "star", 0, 0, GREEN, 1)
check("DRAW: an unknown kind draws nothing", #cells == 0)
-- WIRE
check("WIRE: drawNotes draws an icon note in T.positive", src:find("B.drawIcon(cv, n.icon, tx, n.y + math.floor((n.h - B.ICON_H) / 2), T.positive, a)", 1, true) ~= nil)
local api = io.open(ROOT .. "42/media/lua/client/ZeD/ZeD_AddonAPI.lua", "rb"):read("*a")
check("WIRE: the add-on API lists noteIcon", api:find("ZeD.Bubbles.noteIcon", 1, true) ~= nil)

print("bubbles_check_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
