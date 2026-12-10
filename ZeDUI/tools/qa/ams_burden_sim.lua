-- ZeDUI/tools/qa/ams_burden_sim.lua  (Dec 10 2026, 1.1): ModSupport/ArmorMakesSense_Burden.lua, Armor Makes Sense's
-- Burden tab as a fold on ZeD's Equip tab, with no game running. The support file runs against stubs: the mod's
-- tables (a fake BurdenView.build result, LoadModel, Physiology, ClientRuntime, ArmorSet), ZeD's add-on API (the real
-- ZeD_AddonAPI.lua) and recording molecules, so the sim reads the rows the fold would draw.
--   OFF      without the mod in the active list the file stops at its check: no table, no section
--   MISSING  the mod on but its globals gone (or BurdenView.build missing): no fold, no height, no rows, no stops
--   BUILD    the view is asked of the mod as its own tab asks it (analysis, the projection, covered parts; in
--            multiplayer the snapshot request and the server's heat); a throwing build hides the rows, never the tab
--   ROWS     the fake view's verdict, Load as a stat bar, Endurance and its paces, each cost the mod shows with its
--            detail, the heaviest pieces with the mod's summary and tip, the mod's tones as ZeD's classes; the two
--            buttons only when they would do something, dim while busy, the pieces not nearby named in Wear's help
--   DRAW     shut: the head and the load's few words, one stop; open: one stat bar, the facts rows, the buttons;
--            a press on the head opens it, on Take off armor / Wear armor calls the mod's own ArmorSet functions;
--            the pad's stops (head, the rows with the mod's explanation, the buttons), A on Wear puts it on
--   WORDS    the new keys are in UI.json
-- Run from the repo root:  lua51 ZeDUI/tools/qa/ams_burden_sim.lua
-- It prints FAIL lines and a last line "ams_burden_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]ams_burden_sim%.lua$", "")
local FILE = ROOT .. "42/media/lua/client/ZeD/ModSupport/ArmorMakesSense_Burden.lua"
local API_FILE = ROOT .. "42/media/lua/client/ZeD/ZeD_AddonAPI.lua"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end
local function noop() end

-- (the game's Kahlua tonumber throws on a number with a second argument; plugin_points_sim has the story)
local luaTonumber = tonumber
tonumber = function(...)
    if select("#", ...) >= 2 and type((...)) == "number" then
        error("Kahlua tonumber: a number with a second argument", 2)
    end
    return luaTonumber(...)
end

local function readFile(p)
    local f = io.open(p, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return s
end

-- ZeD's English words (UI.json "key": "value" lines)
local WORDS = {}
for k, v in (readFile(ROOT .. "42/media/lua/shared/Translate/EN/UI.json") or ""):gmatch('"([%w_]+)"%s*:%s*"(.-)"%s*,?%s*\r?\n') do
    WORDS[k] = v
end
local function tr(k, ...)
    local s = WORDS[k] or k
    local args = { ... }
    for i = 1, #args do s = string.gsub(s, "%%" .. i, (string.gsub(tostring(args[i]), "%%", "%%%%"))) end
    return s
end

-- ---------------------------------------------------------------------------
-- THE GAME
-- ---------------------------------------------------------------------------
local MODS = { "ZeD_UI" }
function getActivatedMods() return { size = function() return #MODS end, get = function(_, i) return MODS[i + 1] end } end
local clock = 100000
function getTimestampMs() return clock end
function instanceof() return true end
require = noop
local BOOT = {}
Events = { OnGameBoot = { Add = function(fn) BOOT[#BOOT + 1] = fn end } }

local PLAYER = { worn = 3 }
function PLAYER:getWornItems() local n = self.worn; return { size = function() return n end } end
function PLAYER:getPlayerNum() return 0 end

-- ---------------------------------------------------------------------------
-- ZeD: the real add-on API, recording atoms and molecules
-- ---------------------------------------------------------------------------
local CALLS, HELP, LOGS = {}, {}, {}
local function rec(name, t) t.fn = name; CALLS[#CALLS + 1] = t end
local function calls(name)
    local out = {}
    for _, c in ipairs(CALLS) do if c.fn == name then out[#out + 1] = c end end
    return out
end
local MOUSE = { x = -1, y = -1 }
local FOCUSED = nil   -- the Equip tab's focused stop id

local function newZeD()
    local C = function(n) return { r = n, g = n, b = n, a = 1 } end
    ZeD = {
        T = { px = function(u) return u end, hair = 1, fontF1 = "F1", fontF2 = "F2", fontF3 = "F3", fontF4 = "F4",
              text = C(0.9), textDim = C(0.5), textSec = C(0.7), accent = C(0.3), danger = C(0.1), warning = C(0.2),
              positive = C(0.4), buttonH = 20, rowH = 20 },
        TM = { getFontHeight = function() return 12 end, MeasureStringX = function(_, _, s) return #tostring(s or "") * 6 end },
        tr = tr,
        uiSound = noop,
        logOnce = function(k, v) LOGS[#LOGS + 1] = tostring(k) .. ": " .. tostring(v) end,
        Help = { set = function(_, text) HELP[#HELP + 1] = text end },
        Focus = { mark = function(_, x, y, w, h) rec("mark", { x = x, y = y, w = w, h = h }); return false end },
        Input = { Focus = { liveZone = function() return { zone = "charTabContent" } end } },
    }
    ZeD.Atoms = {
        wrapText = function(s) return { s } end,
        truncateText = function(s) return s end,
        textCase = function(s) return s end,
        mouseIn = function(_, x, y, w, h) return MOUSE.x >= x and MOUSE.x < x + w and MOUSE.y >= y and MOUSE.y < y + h end,
        drawStatusDot = function(_, x, y, c) rec("dot", { x = x, y = y, c = c }) end,
    }
    ZeD.Molecules = {
        drawCategoryRow = function(_, x, y, w, text, count, expanded, o)
            rec("category", { text = text, open = expanded, focus = o and o.focus ~= nil }); return o and o.h or 15 end,
        drawStatBarRow = function(_, x, y, w, value, label, fill, color)
            rec("bar", { value = value, label = label, fill = fill, color = color }); return 20 end,
        drawFactsRow = function(_, x, y, w, label, value, class, isSub)
            rec("facts", { label = label, value = value, class = class, sub = isSub == true }); return 14 end,
        drawFactsRuleThin = function() rec("rule", {}); return 1 end,
        drawFactsTitle = function(_, x, y, w, text) rec("title", { text = text }); return 14 end,
        buttonW = function(text) return #text * 6 + 16 end,
        drawButton = function(_, x, y, w, h, text, variant, pressed, colors, o)
            rec("button", { x = x, y = y, w = w, h = h, text = text, disabled = o and o.disabled, help = o and o.help }) end,
    }
    assert(loadfile(API_FILE))()
    local reg = ZeD.API.registry()
    ZeD.EquipmentTab = {
        _sections = reg,
        addSection = function(id, def) return ZeD.API.add(reg, "equip section", id, def) end,
        focus = function() return FOCUSED end,
        setFocus = function(_, id) FOCUSED = id end,
        followY = noop,
    }
end

local PANEL = {}
function PANEL:drawText(s, x, y) rec("text", { s = s, x = x, y = y }) end
function PANEL:drawRect() end
function PANEL:getMouseX() return MOUSE.x end
function PANEL:getMouseY() return MOUSE.y end

local WIN = { _playerObj = PLAYER, playerNum = 0 }
local VIEW = { x = 0, y = 0, w = 400, h = 2000 }

-- ---------------------------------------------------------------------------
-- THE MOD: a fake BurdenView.build result, and its tables as the support file asks them
-- ---------------------------------------------------------------------------
local BUILT, PROJECTED, SNAPSHOTS, ARMOR_CALLS = {}, 0, 0, {}
local SERVER = nil
local function fakeView()
    return {
        verdict = "Heavy load. Expect to stop and catch your breath.", verdictTone = "warn",
        load = { label = "Load", pips = 3, fill = 0.7, state = "Heavy", value = "12.4 kg", tone = "warn", color = "burden" },
        endurance = { label = "Endurance", state = "Taxed", tone = "warn", paces = {
            { label = "Walking", value = "-20%", tone = "warn" },
            { label = "Running", value = "+45%", tone = "bad" },
            { label = "Fighting", value = "normal", tone = "dim" } } },
        channelOrder = {
            { key = "heat", label = "Heat", state = "Hot", tone = "warn", detail = "Trapping heat. Slow down or shed layers." },
            { key = "melee", label = "Melee", state = "Light", tone = "swing" },
        },
        items = {
            { label = "Plate Carrier", value = "6.0 kg", tone = "warn" },
            { label = "Shin Guard", countText = "x2", value = "2.4 kg", tone = "burden" },
        },
        gearSummary = "+ 3 lighter items, 1.1 kg together",
        tip = "Without the Plate Carrier: moderate load.",
    }
end
local ARMOR = nil
local BUSY = false
local function newMod()
    ArmorMakesSense = {
        Core = {
            BurdenView = {
                build = function(input) BUILT[#BUILT + 1] = input; return fakeView() end,
                info = function(key) return { { kind = "summary", text = "info:" .. key } } end,
            },
            LoadModel = { analyzeWornGear = function(p, o) return { profile = { kind = "profile" }, rows = {} } end },
            ClientRuntime = { ensureState = function() return { kind = "state" } end },
            UI = { _lastOptions = { EnableThermalModel = true, tag = "opts" } },
            ArmorSet = {
                status = function() return ARMOR end,
                isBusy = function() return BUSY end,
                takeOff = function(p, pn, drop, o) ARMOR_CALLS[#ARMOR_CALLS + 1] = { "takeOff", p, pn, drop, o } ; return 1 end,
                putOn = function(p, o) ARMOR_CALLS[#ARMOR_CALLS + 1] = { "putOn", p, o }; return 1 end,
            },
        },
        Models = { Physiology = {
            project = function(p, state, o, profile) PROJECTED = PROJECTED + 1; return { kind = "runtime", profile = profile } end,
            getUiRuntimeSnapshot = function() return SERVER end,
            projectWithServerThermal = function(p, o, profile, server) return { kind = "mp", server = server } end,
        } },
        Utils = { isMultiplayer = function() return false end },
        MP = { SNAPSHOT_UI_REFRESH_SECONDS = 30 },
        MPClientRuntime = { requestSnapshot = function() SNAPSHOTS = SNAPSHOTS + 1 end },
    }
end

local function load()
    BOOT = {}
    newZeD()
    assert(loadfile(FILE))()
    for _, fn in ipairs(BOOT) do fn() end
    return ZeD.ModSupport and ZeD.ModSupport.ArmorMakesSenseBurden
end
local function sec() return ZeD.EquipmentTab._sections.byId.ams_burden end
local function frame()
    CALLS, HELP = {}, {}
    local d = sec()
    d.beginFrame(WIN)
    if d.visible(WIN) then return d.draw(PANEL, WIN, 0, 100, 400, VIEW) end
    return 0
end
local function kinds(rows)
    local out = {}
    for i, r in ipairs(rows) do out[i] = r.kind end
    return table.concat(out, ",")
end

-- ---------------------------------------------------------------------------
section("OFF: without the mod nothing loads")
ArmorMakesSense = nil
local B = load()
check("no mod: no support table", B == nil)
check("no mod: no Equip section", ZeD.EquipmentTab._sections.byId.ams_burden == nil and #ZeD.EquipmentTab._sections.list == 0)

-- ---------------------------------------------------------------------------
section("MISSING: the mod on, its globals gone")
MODS = { "ZeD_UI", "\\ArmorMakesSense" }
ArmorMakesSense = nil
B = load()
check("mod on: the support table made", B ~= nil)
check("mod on: the section registered after boot", sec() ~= nil)
check("no globals: B.on() false", B and B.on() == false)
check("no globals: the section hides", sec() and sec().visible(WIN) == false)
check("no globals: no height", sec() and sec().h(WIN, 400) == 0)
check("no globals: draw draws nothing", sec() and sec().draw(PANEL, WIN, 0, 0, 400, VIEW) == 0)
check("no globals: build gives nil", B.build(PLAYER) == nil)
check("no view: no rows", #B.rows(nil, nil, false) == 0)
check("no globals: armor nil, not busy", B.armor(PLAYER) == nil and B.busy(PLAYER) == false)
ArmorMakesSense = { Core = { BurdenView = {}, LoadModel = {} } }
check("BurdenView.build missing: B.on() false", B.on() == false)
WIN._amsBurden = nil
local el = {}
sec().focusables(WIN, el)
check("no globals: no stops", #el == 0)
check("no globals: no press taken", sec().onClick(WIN, 5, 5) == false)

-- ---------------------------------------------------------------------------
section("BUILD: the view asked as the mod's tab asks it")
newMod()
check("globals there: B.on()", B.on() == true)
local v = B.build(PLAYER)
local input = BUILT[#BUILT]
check("build returned the mod's view", type(v) == "table" and v.verdict ~= nil)
check("build: the analysis passed", input and input.analysis and input.analysis.profile and input.analysis.profile.kind == "profile")
check("build: the solo projection", input and input.runtime and input.runtime.kind == "runtime" and PROJECTED == 1)
check("build: the mod's options", input and input.options and input.options.tag == "opts")
check("build: covered parts handed over", input and type(input.covered) == "function")
check("build: solo, no heat pending", input and input.heatPending == nil)
-- covered parts from the item's script data (a back plate counts on the torso in the mod; the index is the mod's)
local item = { getCoveredParts = function() local t = { 6, 17 }
    return { size = function() return #t end, get = function(_, i) return { index = function() return t[i + 1] end } end } end }
local parts = input.covered({ fullType = "Base.Vest", bodyLocation = "TorsoExtraVest", item = item })
check("covered parts read from the item", parts and parts[1] == 6 and parts[2] == 17, parts and #parts)
check("covered parts: an item with none gives an empty list", #input.covered({ fullType = "Base.X", bodyLocation = "Hat" }) == 0)
ArmorMakesSense.Utils.isMultiplayer = function() return true end
SERVER = nil
B.build(PLAYER)
input = BUILT[#BUILT]
check("multiplayer: the snapshot asked for", SNAPSHOTS == 1)
check("multiplayer: the server's heat projection", input.runtime and input.runtime.kind == "mp")
check("multiplayer: no snapshot yet, heat pending", input.heatPending == true)
SERVER = { heat = 1 }
B.build(PLAYER)
check("multiplayer: a snapshot, nothing pending", BUILT[#BUILT].heatPending == false)
ArmorMakesSense.Utils.isMultiplayer = function() return false end

-- ---------------------------------------------------------------------------
section("ROWS: the fake view as ZeD rows")
ARMOR = { worn = { { label = "Plate Carrier" }, { label = "Shin Guard" } }, ready = {}, missing = {} }
local rows = B.rows(fakeView(), ARMOR, false)
check("rows in order", kinds(rows) == "verdict,bar,fact,sub,sub,sub,fact,note,fact,head,sub,sub,note,note,button", kinds(rows))
check("verdict: the mod's words, warn", rows[1].text == "Heavy load. Expect to stop and catch your breath." and rows[1].class == "warn")
check("load: one stat bar, label and tier, kg, fill", rows[2].label == "Load: Heavy" and rows[2].value == "12.4 kg"
    and rows[2].fill == 0.7 and rows[2].class == "warn" and rows[2].key == "load")
check("endurance: a facts row", rows[3].label == "Endurance" and rows[3].value == "Taxed" and rows[3].key == "endurance")
check("paces under it, the mod's tones as classes", rows[4].label == "Walking" and rows[4].value == "-20%" and rows[4].class == "warn"
    and rows[5].class == "bad" and rows[6].class == "dim")
check("heat: state and detail", rows[7].label == "Heat" and rows[7].value == "Hot" and rows[7].key == "heat"
    and rows[8].text == "Trapping heat. Slow down or shed layers.")
check("melee: a color tone reads plain", rows[9].label == "Melee" and rows[9].class == nil)
check("gear head in ZeD's words", rows[10].text == "Heaviest gear" and rows[10].key == "gear")
check("pieces: name, count, kg", rows[11].label == "Plate Carrier" and rows[11].value == "6.0 kg"
    and rows[12].label == "Shin Guard x2" and rows[12].class == nil)
check("summary and tip as notes", rows[13].text == "+ 3 lighter items, 1.1 kg together"
    and rows[14].text == "Without the Plate Carrier: moderate load.")
check("worn armor: Take off armor only", rows[15].id == "off" and rows[15].label == "Take off armor"
    and rows[15].help == "Takes your armor off into your inventory: Plate Carrier, Shin Guard. Wear armor puts the same pieces back on.",
    rows[15].help)
ARMOR = { worn = {}, ready = { { piece = { label = "Helmet" } } }, missing = { { label = "Gorget" } } }
rows = B.rows(fakeView(), ARMOR, true)
local last = rows[#rows]
check("taken off: Wear armor (1) only", last.id == "wear" and last.label == "Wear armor (1)" and rows[#rows - 1].kind ~= "button")
check("busy: dim", last.disabled == true)
check("not nearby named in the help", last.help and last.help:find("Not nearby: Gorget.", 1, true) ~= nil, last.help)
check("no armor set: no buttons", kinds(B.rows(fakeView(), nil, false)):find("button", 1, true) == nil)
check("a bare view: no rows past what it has", kinds(B.rows({ verdict = "Free" }, nil, false)) == "verdict")
check("summary: tier and weight", B.summary(fakeView()) == "Heavy | 12.4 kg")
check("summary: none without a load", B.summary({}) == nil and B.summary(nil) == nil)

-- ---------------------------------------------------------------------------
section("DRAW: shut, open, presses and the pad")
ARMOR = { worn = { { label = "Plate Carrier" } }, ready = { { piece = { label = "Helmet" } } }, missing = {} }
BUSY = false
WIN._amsBurden = nil
B.openFor[0] = nil
local h = frame()
check("shut: the head draws in ZeD's words", #calls("category") == 1 and calls("category")[1].text == "Burden" and calls("category")[1].open == false)
local saw = false
for _, c in ipairs(calls("text")) do if c.s == "Heavy | 12.4 kg" then saw = true end end
check("shut: the load's words on the head", saw)
check("shut: no rows drawn", #calls("bar") == 0 and #calls("facts") == 0 and #calls("button") == 0)
check("shut: the head's height", h == 20, h)
check("shut: h() matches the draw", sec().h(WIN, 400) == h)
el = {}
sec().focusables(WIN, el)
check("shut: one stop, the head", #el == 1 and el[1].id == "ams:fold" and el[1].onActivate ~= nil)
check("a press on the head opens it", sec().onClick(WIN, 10, 105) == true and B.openFor[0] == true)
local key0 = sec().scrollKey(WIN)
h = frame()
check("open: one stat bar, Load", #calls("bar") == 1 and calls("bar")[1].value == "12.4 kg" and calls("bar")[1].color == ZeD.T.warning)
local facts = calls("facts")
check("open: facts rows (endurance, 3 paces, heat, melee, 2 pieces)", #facts == 8, #facts)
check("open: the verdict's dot in warning", #calls("dot") == 1 and calls("dot")[1].c == ZeD.T.warning)
check("open: the gear head", #calls("title") == 1 and calls("title")[1].text == "Heaviest gear")
local btns = calls("button")
check("open: both buttons", #btns == 2 and btns[1].text == "Wear armor (1)" and btns[2].text == "Take off armor")
check("open: taller than shut", h > 20, h)
check("open: h() matches the draw", sec().h(WIN, 400) == h)
check("open: the stops changed", sec().scrollKey(WIN) ~= key0)
el = {}
sec().focusables(WIN, el)
local ids = {}
for _, e in ipairs(el) do ids[#ids + 1] = e.id end
check("open: stops are the head, the explained rows, the buttons",
    table.concat(ids, ",") == "ams:fold,ams:row:load,ams:row:endurance,ams:row:heat,ams:row:melee,ams:row:gear,ams:wear,ams:off",
    table.concat(ids, ","))
check("row stops: A does nothing", el[2].onActivate == nil)
-- the pad on a row: its mark and the mod's explanation in the help line
FOCUSED = "ams:row:heat"
frame()
local helped = false
for _, t in ipairs(HELP) do if t == "info:heat" then helped = true end end
check("pad on Heat: the mark and the mod's words", #calls("mark") == 1 and helped)
FOCUSED = nil
-- a press on Take off armor
local off = btns[2]
check("a press on Take off armor taken", sec().onClick(WIN, off.x + 2, off.y + 2) == true)
local ac = ARMOR_CALLS[#ARMOR_CALLS]
check("Take off armor: the mod's takeOff(player, 0, false, options)", ac and ac[1] == "takeOff" and ac[2] == PLAYER and ac[3] == 0
    and ac[4] == false and ac[5] and ac[5].tag == "opts")
check("after a press the view is asked again at once", (function() local n = #BUILT; frame(); return #BUILT == n + 1 end)())
-- A on Wear armor
for _, e in ipairs(el) do if e.id == "ams:wear" then e.onActivate() end end
check("A on Wear armor: the mod's putOn(player, options)", ARMOR_CALLS[#ARMOR_CALLS][1] == "putOn" and ARMOR_CALLS[#ARMOR_CALLS][2] == PLAYER)
-- busy: the buttons are dim and a press does nothing
BUSY = true
WIN._amsBurden.force = true
frame()
btns = calls("button")
local n = #ARMOR_CALLS
check("busy: both dim", btns[1].disabled == true and btns[2].disabled == true)
check("busy: the press is kept, nothing queued", sec().onClick(WIN, btns[1].x + 2, btns[1].y + 2) == true and #ARMOR_CALLS == n)
BUSY = false
-- the clock: not asked again within a second, asked when the worn count moves
local nb = #BUILT
clock = clock + 100
frame()
check("within a second: not asked again", #BUILT == nb)
clock = clock + 1000
frame()
check("a second later: asked again", #BUILT == nb + 1)
PLAYER.worn = 4
frame()
check("the worn count moved: asked at once", #BUILT == nb + 2)
-- a throwing build: the rows go, the head stays, logged once
ArmorMakesSense.Core.BurdenView.build = function() error("boom") end
WIN._amsBurden.force = true
h = frame()
check("throwing build: only the head", #calls("category") == 1 and #calls("bar") == 0 and #calls("button") == 0)
check("throwing build: logged", #LOGS >= 1)
-- a press on the head shuts it
check("a press on the head shuts it", sec().onClick(WIN, 10, 105) == true and B.openFor[0] == false)

-- ---------------------------------------------------------------------------
section("WORDS")
for _, k in ipairs({ "UI_ZeD_AMS_Burden", "UI_ZeD_AMS_Gear", "UI_ZeD_AMS_Missing", "UI_ZeD_AMS_TakeOff",
                     "UI_ZeD_AMS_TakeOffHelp", "UI_ZeD_AMS_Wear", "UI_ZeD_AMS_WearHelp" }) do
    check(k .. " in UI.json", WORDS[k] ~= nil)
end

print("ams_burden_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
