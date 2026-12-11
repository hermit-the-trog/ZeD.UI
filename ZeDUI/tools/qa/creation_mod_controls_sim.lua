-- ZeDUI/tools/qa/creation_mod_controls_sim.lua  (1.2, Dec 11 2026): other mods' own controls on the game's
-- creation screen as rows of ZeD's looks page (ZeD_MainMenuModLooks.lua, ZeD_MainMenuLooks.lua's rowsNow), no game
-- running. A stand-in for VSGirlBodyAdultsToys' bust buttons (a label and a box of three buttons on the body panel).
-- Run from the repo root:  lua51 ZeDUI/tools/qa/creation_mod_controls_sim.lua
local ROOT = "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function ok(c, name, d)
    checks = checks + 1
    if not c then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
local realPrint, PRINTED = print, {}
print = function(...) PRINTED[#PRINTED + 1] = tostring((...)) end
local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end

local CLOCK = 0
local MODFN = {}
require = function() end
getTimestampMs = function() return CLOCK end
ZeD = { StepAside = { ownerOfFn = function(fn) return MODFN[fn] and { id = "VariableSkinNSFW_P" } or nil end } }
assert(loadfile(ROOT .. "ZeD_MainMenuModLooks.lua"))()
local ML = ZeD.ModLooks

local function el(Type, y, extra)
    local e = extra or {}
    e.Type, e.y, e.vis, e.childrenInOrder = Type, y, true, e.childrenInOrder or {}
    e.getY = function(s) return s.y end
    e.isVisible = function(s) return s.vis end
    return e
end
local pressed = {}
local function modBtn(t) local f = function() pressed[#pressed + 1] = t end; MODFN[f] = true; return el("ISButton", 0, { title = t, onclick = f }) end
local vanillaCombo = el("ISComboBox", 40, { onChange = function() end })
local skinLabel = el("ISLabel", 40, { name = "Skin color:" })
local bustLabel = el("ISLabel", 120, { name = "Bust" })
local box = el("ISPanel", 120, { childrenInOrder = { modBtn("S"), modBtn("M"), modBtn("L") } })
local panel = el("ISPanel", 0, { childrenInOrder = { skinLabel, vanillaCombo, bustLabel, box } })
local v = { characterPanel = panel }
local function rowsNow()
    local rows = { { kind = "header" }, { kind = "combo", control = vanillaCombo } }
    local bodyEnd = #rows
    rows[#rows + 1] = { kind = "header" }
    ML.insert(v, rows, bodyEnd)
    return rows
end

local rows = rowsNow()
ok(#rows == 6, "three mod buttons added, the game's combo not twice", #rows)
ok(rows[3].kind == "button" and rows[3].control.title == "S" and rows[3].label == "Bust", "the first: its label from the panel", rows[3].label)
ok(rows[4].label == "" and rows[5].label == "" and rows[5].control.title == "L", "the others: no label, in order")
ok(rows[6].kind == "header", "after the body rows, before the next head")
rows[4].control.onclick(rows[4].control.target, rows[4].control)
ok(pressed[1] == "M", "a row runs the mod's own handler")

-- hidden on the game's screen (the mod shows them to women only): not listed
box.vis = false
CLOCK = CLOCK + 1000
ok(#rowsNow() == 3, "the mod's box hidden: no rows")
box.vis = true
ok(#rowsNow() == 3, "shown again: back within a second, not every frame (read once a second)")
CLOCK = CLOCK + 1000
ok(#rowsNow() == 6, "... back after the next read")

-- a control already one of ZeD's rows (a support file's) is not listed twice
local r2 = { { kind = "button", control = box.childrenInOrder[1] } }
ML.insert(v, r2, 1)
ok(#r2 == 3, "already a row: not twice", #r2)

-- a panel a support file lists its own way (Spongie's): left out
local spn = el("ISPanel", 200, { childrenInOrder = { modBtn("Muscle") } })
panel.childrenInOrder[#panel.childrenInOrder + 1] = spn
v.characterCustomisationPanel = spn
CLOCK = CLOCK + 1000
ok(#rowsNow() == 6, "Spongie's panel: left to its own support", #rowsNow())

-- the game's own named control, its handler wrapped by a mod: not a mod's control
local skinBtn = modBtn("Skin"); skinBtn.y = 40
panel.childrenInOrder[#panel.childrenInOrder + 1] = skinBtn
v.skinColorButton = skinBtn
CLOCK = CLOCK + 1000
ok(#rowsNow() == 6, "the game's skin button with a wrapped handler: not listed", #rowsNow())

-- none: nothing
v = { characterPanel = el("ISPanel", 0, { childrenInOrder = { skinLabel, vanillaCombo } }) }
CLOCK = CLOCK + 1000
ok(#rowsNow() == 3, "no mod controls: the rows as they were")

-- the wiring
local lk = slurp(ROOT .. "ZeD_MainMenuLooks.lua")
ok(lk:find("ZeD.ModLooks.insert(v, rows, bodyEnd)", 1, true) and lk:find('require "ZeD/ZeD_MainMenuModLooks"', 1, true),
   "the looks page adds them after the body rows")

print = realPrint
print(string.format("creation_mod_controls_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
