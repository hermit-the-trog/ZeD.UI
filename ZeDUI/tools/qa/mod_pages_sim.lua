-- ZeDUI/tools/qa/mod_pages_sim.lua  (Dec 7 2026, Build): Options > Mods as one page per mod (punch 303, layout 2,
-- fitting on), with no game running. Runs ZeD's own code cut from the files against a stand-in for the game's
-- PZAPI.ModOptions (its Data, each mod's options with .element, and load(), read from the game's ModOptions.lua):
--   * splitMods: the Mods group's rows cut at each mod's heading (its name as the game prints it), ZeD's own
--     section left out (it has its own page), a mod with nothing to set left out, ZeD's extra pages kept, rows
--     ZeD added (zedOwn) left out, each mod's settings counted; 2 to 4 choice drop-downs drawn as radio buttons
--     (5 or more stay drop-downs, a style already set is kept); no heading matched: nil (Mods stays one page)
--   * pages(): Mods a heading (no rows, its mods counted) with each mod under it; no mods: Mods as before
--   * LB / RB pass over the heading both ways, wrapping round
--   * a mod's Defaults: each option's value noted before the game's file goes in (once, a later option at the next
--     load), every kind put back (tick, ticks, choice, slider, words, colour), keys and turned-off options left
--     alone, Defaults dim when nothing is off its default; the page list's changed dot
-- Run from the repo root:  lua51 ZeDUI/tools/qa/mod_pages_sim.lua

local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local function cut(src, head)
    local a = assert(src:find(head, 1, true), head)
    local _, b = src:find("\nend\n", a, true)
    return src:sub(a, b)
end
local function between(src, a0, b0)
    local a = assert(src:find(a0, 1, true), a0)
    local b = assert(src:find(b0, a, true), b0)
    return src:sub(a, b - 1)
end
local ROOT = "42/media/lua/client/ZeD/"

local pass, fail = 0, 0
local function ok(c, name) if c then pass = pass + 1 else fail = fail + 1; io.write("FAIL " .. name .. "\n") end end

-- ---------------------------------------------------------------------------
-- THE GAME AROUND THE PIECE
-- ---------------------------------------------------------------------------
function getText(k) return "T:" .. tostring(k) end

local LOADS = 0
local FILE = {}   -- what ModOptions.ini holds: [opt] = value
PZAPI = { ModOptions = { Data = {} } }
function PZAPI.ModOptions:load()
    LOADS = LOADS + 1
    for opt, v in pairs(FILE) do
        if opt.type == "combobox" then opt.selected = v
        elseif opt.type == "multipletickbox" then for i, b in ipairs(v) do opt.values[i].value = b end
        elseif opt.type == "colorpicker" then opt.color = v
        else opt.value = v end
    end
end

-- controls, as the game's page makes them
local CHANGED = {}
local function tickCtl(n, sel)
    local c = { selected = {}, changeOptionMethod = function(_, i, v) CHANGED[#CHANGED + 1] = "tick" .. i end }
    for i = 1, n do c.selected[i] = sel and sel[i] or false end
    return c
end
local function comboCtl(n, sel)
    local c = { options = {}, selected = sel or 1, onChange = function() CHANGED[#CHANGED + 1] = "combo" end }
    for i = 1, n do c.options[i] = "item" .. i end
    return c
end
local function sliderCtl(v)
    local c = { currentValue = v }
    function c:getCurrentValue() return self.currentValue end
    function c:setCurrentValue(x) self.currentValue = x; CHANGED[#CHANGED + 1] = "slider" end
    return c
end
local function textCtl(t)
    local c = { text = t, onTextChange = function() CHANGED[#CHANGED + 1] = "text" end }
    function c:getText() return self.text end
    function c:setText(x) self.text = x end
    return c
end

-- ---------------------------------------------------------------------------
-- ZeD AROUND THE PIECE
-- ---------------------------------------------------------------------------
ZeD = { tr = function(k) return k end }
MM = { optionGroups = {} }
local G = MM.optionGroups
local GSRC = slurp(ROOT .. "ZeD_MainMenuOptionGroups.lua")
assert(loadstring("local G = MM.optionGroups\n" .. between(GSRC, "G.FIT_MIN, G.FIT_MAX", "\nfunction G.findRows") .. "\n"))()
ok(type(G.splitMods) == "function" and G.FIT_MIN == 2 and G.FIT_MAX == 4, "0: splitMods cut from the groups file")
ok(GSRC:find("zedExtraPage = true", 1, true) ~= nil, "0: an extra page's heading is marked zedExtraPage")
function G.text(t) return t end
G.GROUPS = { { id = "zed", title = "ZeD", setup = true }, { id = "display", title = "Display" }, { id = "mods", title = "Mods" } }

local SRC = slurp(ROOT .. "ZeD_MainMenuOptions.lua")
ZeD_MMOptions = {}
local GC
local MOOPT = { gameOptions = { changed = false, onChange = function(_, o) CHANGED[#CHANGED + 1] = "color:" .. tostring(o) end } }
local env = [[
local function mo() return MOOPT end
local function setCombo(c, i) if c.disabled then return end c.selected = i; if c.onChange then c.onChange() end end
local function setTick(c, i, v) c.selected[i] = v; if c.changeOptionMethod then c.changeOptionMethod(nil, i, v) end end
]]
local body = cut(SRC, "function ZeD_MMOptions:pages()") .. cut(SRC, "function ZeD_MMOptions:modPages()")
    .. cut(SRC, "function ZeD_MMOptions:joyBumper(dir)")
    .. between(SRC, "local function noteOne(opt)", "-- THE STRIP ---")
local chunk = assert(loadstring("local MOOPT = ...\n" .. env .. body))
chunk(MOOPT)
function ZeD_MMOptions:groupCache() return GC end
function ZeD_MMOptions:rowsFor(p)   -- (rowsFor's own first lines, as the file has them)
    if p.heading then return {} end
    if p.sub then return p.mod.rows end
    return GC.rows[p.raw] or {}
end
ok(SRC:find("if page.heading then return {} end", 1, true) ~= nil and SRC:find("if page.sub then self:groupCache(); return page.mod.rows end", 1, true) ~= nil,
    "0: rowsFor: a heading has no rows, a mod's page its own")

-- the mods, as their files make them
local function mod(id, name, opts) local o = { modOptionsID = id, name = name, data = opts }; PZAPI.ModOptions.Data[#PZAPI.ModOptions.Data + 1] = o; return o end
local zedTick = { type = "tickbox", value = true, element = tickCtl(1, { true }) }
local aTick = { type = "tickbox", value = false, element = tickCtl(1) }
local aCombo3 = { type = "combobox", selected = 2, element = comboCtl(3, 2) }
local aCombo6 = { type = "combobox", selected = 1, element = comboCtl(6, 1) }
local aSlider = { type = "slider", value = 5, element = sliderCtl(5) }
local bMulti = { type = "multipletickbox", values = { { value = true }, { value = false } }, element = tickCtl(2, { true, false }) }
local bText = { type = "textentry", value = "hello", element = textCtl("hello") }
local bColor = { type = "colorpicker", color = { r = 1, g = 0, b = 0, a = 1 }, element = { backgroundColor = { r = 1, g = 0, b = 0, a = 1 } } }
local bKey = { type = "keybind", key = 20, defaultkey = 20, element = { keyCode = 20 } }
local bOff = { type = "combobox", selected = 1, element = comboCtl(2, 1) }
bOff.element.disabled = true
mod("ZeD_UI", "UI_ZeD_ModName", { zedTick })
mod("ModA", "UI_ModA", { aTick, aCombo3, aCombo6, aSlider })
mod("ModEmpty", "UI_Empty", { { type = "title", name = "x" } })
mod("ModB", "UI_ModB", { bMulti, bText, bColor, bKey, bOff })

-- the Mods group's rows, as ZeD reads the game's page
local function row(kind, ctl, extra) local r = { kind = kind, control = ctl }; for k, v in pairs(extra or {}) do r[k] = v end; return r end
local RZ = { row("header", nil, { text = "T:UI_ZeD_ModName" }), row("tick", zedTick.element) }
local RA = { row("header", nil, { text = "T:UI_ModA" }), row("tick", aTick.element), row("combo", aCombo3.element), row("combo", aCombo6.element),
             row("slider", aSlider.element), row("note", nil, { text = "a note" }), row("tick", nil, { zedOwn = true }) }
local RE = { row("header", nil, { text = "T:UI_Empty" }), row("desc", nil, { text = "only words" }) }
local RB = { row("header", nil, { text = "T:UI_ModB" }), row("multi", bMulti.element), row("text", bText.element), row("color", bColor.element, { opt = "colorOpt" }),
             row("key", bKey.element), row("combo", bOff.element) }
local RX = { row("header", nil, { text = "Extra page", zedExtraPage = true }), row("tick", tickCtl(1)) }
local all = {}
for _, t in ipairs({ { row("note", nil, { text = "before any mod" }) }, RZ, RA, RE, RB, RX }) do for _, r in ipairs(t) do all[#all + 1] = r end end

-- ---------------------------------------------------------------------------
-- 1. splitMods
-- ---------------------------------------------------------------------------
local mods = G.splitMods(all)
ok(mods and #mods == 3, "1: three pages: ModA, ModB, the extra page (ZeD's own and the empty mod left out)")
ok(mods and mods[1].name == "T:UI_ModA" and mods[1].id == "ModA" and mods[2].id == "ModB" and mods[3].name == "Extra page", "1: in the game's order, named as printed")
ok(mods and mods[1].count == 4 and mods[2].count == 5 and mods[3].count == 1, "1: settings counted (notes, words and ZeD's own rows not)")
ok(mods and #mods[1].rows == 5, "1: ModA's rows: its four settings and its note, not ZeD's added row")
ok(mods and #mods[1].opts == 4 and mods[1].opts[1].o == aTick, "1: each row tied to its game option")
ok(RA[3].zedStyle == "radio" and RA[3].zedFit == true, "1: a 3-choice drop-down drawn as radio buttons")
ok(RA[4].zedStyle == nil, "1: a 6-choice drop-down stays a drop-down")
ok(RB[6].zedStyle == "radio", "1: a 2-choice drop-down drawn as radio buttons")
local pre = row("combo", comboCtl(3), { zedStyle = "swatch" })
G.splitMods({ RA[1], pre })
ok(pre.zedStyle == "swatch" and not pre.zedFit, "1: a style already set is kept")
ok(G.splitMods({ row("header", nil, { text = "Not a mod" }), row("tick", tickCtl(1)) }) == nil, "1: no heading matched: nil (Mods stays one page)")
local twice = G.splitMods({ row("header", nil, { text = "T:UI_ModA" }), row("tick", tickCtl(1)), row("header", nil, { text = "T:UI_ModA" }), row("tick", tickCtl(1)) })
ok(twice and #twice == 1 and #twice[1].rows == 3, "1: a heading's words met again inside a mod are its rows, not a new mod")

-- ---------------------------------------------------------------------------
-- 2. pages()
-- ---------------------------------------------------------------------------
local W = setmetatable({ pageIdx = 1, find = { getInternalText = function() return "" end, setText = function() end } }, { __index = ZeD_MMOptions })
MM.clickSound = function() end
GC = { rows = { mods = all } }
local P = W:pages()
ok(#P == 2 + 1 + 3, "2: ZeD, Display, the Mods heading and three mods")
ok(P[3].heading and P[3].raw == "mods" and P[3].count == 3 and #W:rowsFor(P[3]) == 0, "2: Mods is a heading: its mods counted, no rows")
ok(P[4].sub and P[4].title == "T:UI_ModA" and P[4].count == 4 and W:rowsFor(P[4]) == mods[1].rows or (P[4].sub and #W:rowsFor(P[4]) == 5), "2: a mod's page: its name, count and rows")
ok(P[4].raw ~= P[5].raw and P[4].raw:sub(1, 4) == "mod:", "2: each mod's page its own id")
ok(P[1].setup and not P[1].heading, "2: ZeD setup as before")
GC = { rows = { mods = { row("header", nil, { text = "Nobody" }) } } }
P = W:pages()
ok(#P == 3 and not P[3].heading and P[3].raw == "mods", "2: no mod with settings: Mods one page, as before")
GC = { rows = { mods = all } }
ok(W:pages() and GC.modsSplit ~= nil, "2: the split kept with the group cache")

-- ---------------------------------------------------------------------------
-- 3. LB / RB
-- ---------------------------------------------------------------------------
W.pageIdx = 2; W:joyBumper(1)
ok(W.pageIdx == 4, "3: RB from Display passes over Mods to the first mod")
W:joyBumper(-1)
ok(W.pageIdx == 2, "3: LB from the first mod passes over Mods back to Display")
W.pageIdx = 6; W:joyBumper(1)
ok(W.pageIdx == 1, "3: RB from the last mod wraps to ZeD setup")
W:joyBumper(-1)
ok(W.pageIdx == 6, "3: LB from ZeD setup wraps to the last mod")

-- ---------------------------------------------------------------------------
-- 4. a mod's Defaults
-- ---------------------------------------------------------------------------
ok(type(ZeD_MMOptions.noteModDefaults) == "function" and PZAPI.ModOptions._zedDefWrap, "4: the game's load wrapped once")
ZeD_MMOptions.noteModDefaults()
FILE = { [aTick] = true, [aCombo3] = 3, [aSlider] = 9, [bText] = "saved", [bColor] = { r = 0, g = 1, b = 0, a = 1 }, [bMulti] = { false, true } }
PZAPI.ModOptions:load()
ok(LOADS == 1, "4: the game's load still runs, once")
ok(aTick.zedDef == false and aCombo3.zedDef == 2 and aSlider.zedDef == 5 and bText.zedDef == "hello", "4: defaults noted before the file's values went in")
ok(bColor.zedDef.r == 1 and bColor.zedDef.g == 0 and bMulti.zedDef[1] == true and bMulti.zedDef[2] == false, "4: a colour and ticks copied, not shared")
ok(aTick.value == true and aCombo3.selected == 3, "4: the file's values in place after")
PZAPI.ModOptions:load()
ok(aTick.zedDef == false and aCombo3.zedDef == 2, "4: a second load leaves the noted defaults alone")
local late = { type = "tickbox", value = true, element = tickCtl(1, { false }) }
PZAPI.ModOptions.Data[2].data[#PZAPI.ModOptions.Data[2].data + 1] = late
FILE[late] = false
PZAPI.ModOptions:load()
ok(late.zedDef == true, "4: an option added later is noted at the next load, before its file value")

-- the page's controls as the game made them from the file
aTick.element.selected[1] = true; aCombo3.element.selected = 3; aSlider.element.currentValue = 9
bText.element.text = "saved"; bColor.element.backgroundColor = { r = 0, g = 1, b = 0, a = 1 }
bMulti.element.selected = { false, true }; bOff.element.selected = 2; bKey.element.keyCode = 30
local mA, mB = mods[1], mods[2]
ok(W:modOffDefault(mA) and W:modOffDefault(mB), "4: both mods off their defaults")
CHANGED = {}
W:modDefaults(mA)
ok(aTick.element.selected[1] == false and aCombo3.element.selected == 2 and aSlider.element.currentValue == 5, "4: ModA's tick, choice and slider back")
ok(#CHANGED == 3, "4: each put back through the game's own change call (so Apply sees it)")
ok(aCombo6.element.selected == 1, "4: a setting already at its default untouched")
ok(not W:modOffDefault(mA), "4: ModA at its defaults: its Defaults dims")
ok(W:modOffDefault(mB), "4: ModB's Defaults still live (each mod its own)")
CHANGED = {}
W:modDefaults(mB)
ok(bText.element.text == "hello" and bMulti.element.selected[1] == true and bMulti.element.selected[2] == false, "4: ModB's words and ticks back")
ok(bColor.element.backgroundColor.g == 0 and bColor.element.backgroundColor.r == 1, "4: ModB's colour back")
local sawColor, sawText = false, false
for _, c in ipairs(CHANGED) do if c:find("^color:") then sawColor = true end if c == "text" then sawText = true end end
ok(sawText and sawColor, "4: the words' and the colour's change calls made")
ok(bKey.element.keyCode == 30, "4: a key left alone")
ok(bOff.element.selected == 2, "4: an option the mod turned off left alone")
ok(not W:modOffDefault(mB), "4: ModB at its defaults (a key and a turned-off option don't count)")

-- the changed dot
W.isChanged = function(_, r) return r == RA[2] end
ok(W:modChanged(mA) and not W:modChanged(mB), "4: the page list's dot on the mod with a change only")

-- ---------------------------------------------------------------------------
-- 5. the wiring in the file
-- ---------------------------------------------------------------------------
ok(SRC:find("pg and pg.sub and", 1, true) ~= nil and SRC:find("self:modDefaults(m)", 1, true) ~= nil, "5: a mod's page has its Defaults in the band")
ok(SRC:find("p.heading then", 1, true) ~= nil and SRC:find("self:modChanged(p.mod)", 1, true) ~= nil, "5: the page list draws the heading and each mod's dot")
ok(SRC:find("pages[self.pageIdx].heading and pages[self.pageIdx + 1]", 1, true) ~= nil, "5: the window never rests on the heading")

io.write(string.format("mod_pages: %d checks passed, %d failed\n", pass, fail))
