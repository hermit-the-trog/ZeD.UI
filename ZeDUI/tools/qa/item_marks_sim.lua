-- ZeDUI/tools/qa/item_marks_sim.lua  (Dec 11 2026; 1.2, the extras list's #4: your own mark, New on things never carried)
-- With no game running, the real ItemMarks.lua on stand-in items and a stand-in character:
--   KEY     a kind: a tape by its recording, a map by its map, a titled book or flier by its title, the rest by type
--   MINE    Mark puts the flag on every one of that kind; marking many at once, Unmark when every one has it;
--           kept in the character's mod data and sent on (transmitModData) once per change
--   NEW     off: nothing reads New; on: a first reading of the inventory and the bags in it, then only what was
--           never carried reads New; a container change reads again, at most once a second
--   KEPT    an answer kept half a second, dropped at once by a change of mark; split screen's players apart
--   CARD    the card's chip registered (flag icon, after the three) with its gen; the right-click row Mark / Unmark
--   WIRED   the rows keep room for the marks and draw them after the name; the grid down the cell's right side;
--           the setting made and on ZeD setup; the English lines there
-- Run from the repo root:  lua51 ZeDUI/tools/qa/item_marks_sim.lua
-- It prints FAIL lines and a last line "item_marks_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]item_marks_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local CDIR = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function readAll(p)
    local f = io.open(p, "rb")
    if not f then return "" end
    local s = f:read("*a"); f:close(); return s
end
local function has(s, needle) return string.find(s, needle, 1, true) ~= nil end

function require() end
instanceof = function(o, cls) return type(o) == "table" and o._is ~= nil and o._is[cls] == true end
local NOW = 1000
getTimestampMs = function() return NOW end
local NEW_ON = false
local marksReg, gens, ticks, fills, menus = {}, {}, {}, {}, {}
ZeD = { T = { px = function(n) return n end, accent = {}, textDim = {} },
        tr = function(k) return k end,
        Settings = { newMarksOn = function() return NEW_ON end },
        ItemCard = { addMark = function(id, def) marksReg[id] = def; return true end,
                     addGen = function(id, fn) gens[id] = fn; return true end } }
Events = { OnFillInventoryObjectContextMenu = { Add = function(f) fills[#fills + 1] = f end },
           OnContainerUpdate = { Add = function(f) ticks.cu = f end },
           OnTick = { Add = function(f) ticks.tick = f end },
           OnCreatePlayer = { Add = function(f) ticks.cp = f end } }

local function list(t)
    return { size = function() return #t end, get = function(_, i) return t[i + 1] end }
end
local function item(t)
    local o = { _is = t.is or {}, _md = t.md }
    o.getFullType = function() return t.type end
    o.getDisplayName = function() return t.name or t.type end
    o.isRecordedMedia = function() return t.media ~= nil end
    o.getMediaData = function() return { getId = function() return t.media end } end
    o.IsMap = function() return t.map ~= nil end
    o.getMapID = function() return t.map end
    o.IsLiterature = function() return t.md ~= nil end
    o.hasModData = function() return t.md ~= nil end
    o.getModData = function() return t.md end
    if t.inside then
        o._is.InventoryContainer = true
        o.getInventory = function() return { getItems = function() return list(t.inside) end } end
    end
    return o
end
local sent = 0
local function player(inv)
    local md = {}
    return { getModData = function() return md end, transmitModData = function() sent = sent + 1 end,
             isDead = function() return false end, _md = md,
             getInventory = function() return { getItems = function() return list(inv) end } end }
end
local PLAYERS = {}
getSpecificPlayer = function(n) return PLAYERS[n] end
getNumActivePlayers = function() return #PLAYERS + 1 end

ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
assert(loadfile(CDIR .. "ItemMarks.lua"))()
local K = ZeD.ItemMarks

-- KEY
check("KEY a hammer: its type", K.key(item({ type = "Base.Hammer" })) == "Base.Hammer")
check("KEY a tape: its recording", K.key(item({ type = "Base.VHS", media = "abc" })) == "m:abc")
check("KEY a map: its map", K.key(item({ type = "Base.Map", map = "LouisvilleMap1" })) == "p:LouisvilleMap1")
check("KEY a book: its title", K.key(item({ type = "Base.Book", md = { literatureTitle = "Moby" } })) == "t:Moby")
check("KEY a flier: its print title", K.key(item({ type = "Base.Flier", md = { printMedia = { title = "Sale" } } })) == "t:Sale")
check("KEY an untitled book: its type", K.key(item({ type = "Base.Book", md = {} })) == "Base.Book")

-- MINE
local hammer, hammer2, saw = item({ type = "Base.Hammer" }), item({ type = "Base.Hammer" }), item({ type = "Base.Saw" })
local bag = item({ type = "Base.Bag", inside = { saw } })
local p = player({ hammer, bag })
PLAYERS[0] = p
check("MINE nothing marked yet", not K.state(p, hammer).mine and not K.state(p, hammer).new)
K.toggle(p, { hammer })
check("MINE the hammer marked", K.state(p, hammer).mine == true)
check("MINE every hammer: another one too", K.state(p, hammer2).mine == true)
check("MINE the saw not", not K.state(p, saw).mine)
check("MINE kept in the character's mod data", p._md.ZeDMine and p._md.ZeDMine["Base.Hammer"] == true)
check("MINE sent on once", sent == 1, sent)
K.toggle(p, { hammer, saw })
check("MINE many: the unmarked ones marked", K.state(p, saw).mine == true and K.state(p, hammer).mine == true)
check("MINE all marked: the row reads Unmark", K.allMine(p, { hammer, saw }))
K.toggle(p, { hammer, saw })
check("MINE all marked, toggled: every mark off", not K.state(p, saw).mine and not K.state(p, hammer).mine)
check("MINE off leaves no key behind", p._md.ZeDMine["Base.Hammer"] == nil)

-- NEW
local axe = item({ type = "Base.Axe" })
check("NEW off: nothing new", not K.state(p, axe).new)
check("NEW off: no reading on a container change", (function() ticks.cu(); ticks.tick(); return p._md.ZeDHad == nil end)())
NEW_ON = true
NOW = NOW + 600
check("NEW on, before the first reading: nothing new yet", not K.state(p, axe).new)
NOW = NOW + 1
ticks.tick()
check("NEW first reading: the record made", type(p._md.ZeDHad) == "table" and p._md.ZeDHad["Base.Hammer"] == true)
check("NEW first reading: a bag's contents too", p._md.ZeDHad["Base.Saw"] == true)
check("NEW never carried: the axe reads New", K.state(p, axe).new == true)
check("NEW carried: the hammer does not", not K.state(p, hammer).new)
-- the axe picked up
local inv2 = { hammer, bag, axe }
p.getInventory = function() return { getItems = function() return list(inv2) end } end
ticks.cu()
NOW = NOW + 100
ticks.tick()
check("NEW at most once a second: not read yet", not p._md.ZeDHad["Base.Axe"])
NOW = NOW + 1000
ticks.tick()
check("NEW after a second: the axe recorded", p._md.ZeDHad["Base.Axe"] == true)
check("NEW the axe no longer reads New", not K.state(p, axe).new)
local s0 = sent
ticks.cu(); NOW = NOW + 1100; ticks.tick()
check("NEW nothing new carried: nothing sent", sent == s0, sent - s0)
-- (QA, Dec 11 2026: twigs picked up through the game's transfer action stayed New; no OnContainerUpdate came)
local twigs = item({ type = "Base.Twigs" })
inv2[#inv2 + 1] = twigs
NOW = NOW + 1100
ticks.tick()
check("NEW a pickup with no container event: recorded by the next second", p._md.ZeDHad["Base.Twigs"] == true)
check("NEW the twigs no longer read New", (function() NOW = NOW + 600; return not K.state(p, twigs).new end)())
local s1 = sent
NOW = NOW + 1100; ticks.tick()
check("NEW nothing changed: no reading, nothing sent", sent == s1, sent - s1)

-- KEPT
local pick = item({ type = "Base.PickAxe" })
local first = K.state(p, pick)
p._md.ZeDHad["Base.PickAxe"] = true
check("KEPT the answer kept a moment", K.state(p, pick) == first and first.new == true)
NOW = NOW + 600
check("KEPT then read again", not K.state(p, pick).new)
K.toggle(p, { pick })
check("KEPT a change of mark shows at once", K.state(p, pick).mine == true)
local p2 = player({})
check("KEPT split screen: player 2 has his own marks", not K.state(p2, pick).mine)
check("KEPT split screen: player 1's stay", K.state(p, pick).mine == true)

-- CARD
local d = marksReg.zedmark
check("CARD the chip registered with the flag", d and d.icon == "flag" and d.label == "UI_ZeD_Mark_Chip")
check("CARD after Favorite, No craft and Dispose (order)", d and (d.order or 0) >= 100)
local st = d and d.state(pick, 0)
check("CARD the chip lit on a marked kind, its help line", st and st.on == true and st.hint == "UI_ZeD_Mark_Hint")
local r0 = K.rev
d.activate({ playerNum = 0, item = pick }, {}, false)
check("CARD a press takes the mark off", not K.state(p, pick).mine and K.rev > r0)
check("CARD the gen moves with a change", gens.zedmark and gens.zedmark() == K.rev)
ISInventoryPane = { getActualItems = function(raw) return raw end }
local added = {}
local ctx = { addOption = function(_, text, a, fn) local o = { text = text, fn = fn }; added[#added + 1] = o; return o end }
fills[1](0, ctx, { pick, hammer })
check("CARD right-click: Mark, with the flag", added[1] and added[1].text == "UI_ZeD_Mark_Add" and added[1].zedPx == "flag")
added[1].fn()
check("CARD right-click on many: both marked", K.state(p, pick).mine and K.state(p, hammer).mine)
added = {}
fills[1](0, ctx, { pick, hammer })
check("CARD right-click on marked ones: Unmark", added[1] and added[1].text == "UI_ZeD_Mark_Remove")

-- WIRED
local ir = readAll(CDIR .. "InventoryRenderer.lua")
check("WIRED rows keep room for the marks", has(ir, "local imW = ZeD.ItemMarks.rowW(ims)") and has(ir, "avail = avail - imW"))
check("WIRED rows draw them after the name", has(ir, "ZeD.ItemMarks.drawRow(self, ims, xOff + afterName, y, rowH, focusTxt)"))
check("WIRED the grid draws them on the right", has(ir, "ZeD.ItemMarks.drawGrid(self, ms, x + w,") and has(ir, "GV, cw)") and has(ir, "GV, sq)"))
local se = readAll(CDIR .. "Settings.lua")
check("WIRED the setting, off by default", has(se, 'addComboBox("newMarks"') and has(se, "ZeD.Settings.newMarksOn"))
local og = readAll(CDIR .. "ZeD_MainMenuOptionGroups.lua")
check("WIRED on ZeD setup", has(og, '{ "newMarks", "onoff" }'))
local en = readAll(ROOT .. "42/media/lua/shared/Translate/EN/UI.json")
for _, k in ipairs({ "UI_ZeD_Mark_Add", "UI_ZeD_Mark_Remove", "UI_ZeD_Mark_Chip", "UI_ZeD_Mark_Hint", "UI_ZeD_Mark_New",
                     "UI_ZeD_Settings_NewMarks", "UI_ZeD_Settings_NewMarksTip" }) do
    check("WIRED the English line " .. k, has(en, '"' .. k .. '"'))
end

print(string.format("item_marks_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
