-- ZeDUI/tools/qa/list_cols_298_sim.lua
-- (punch 298, the director, Dec 6 2026) "Pick the column choices ... just check boxes in that menu. The three options
-- are category, condition, and weight, and the collapse in that order if it doesn't fit, the same way it does now."
--   SETTING  Settings.lua's real block: three options, all shown by default; setListCol flips one and saves
--   FIT      the list's real column block (InventoryRenderer.lua): all ticked folds by width exactly as before; an
--            unticked column takes no room and never shows; its room goes to the others (Status shows where Category
--            stood); a ticked one still folds when narrow
--   SORT     a sort on an unticked Weight sorts as Name; the controller's L3 steps past an unticked Weight
--   WHEEL    the Z wheel's List columns: three slices that flip, "In use" on the shown ones, the top slice's line
--   WIRE     the window menu's submenu on the Character and World windows, ZeD setup's row of check boxes (Defaults
--            ticks them all again), the words in all 28 languages, nothing drawn for an unticked Weight
-- Runs the real blocks, cut from the source, against stubs. Run from the repo root: lua51 ZeDUI/tools/qa/list_cols_298_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]list_cols_298_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function read(p)
    local f = io.open(p, "rb"); if not f then return "" end
    local s = f:read("*a"); f:close()
    return (s:gsub("\r\n", "\n"))
end
local function cut(src, from, to, plain)
    local a = string.find(src, from, 1, true)
    if not a then return nil end
    local b = string.find(src, to, a + #from, true)
    if not b then return nil end
    return string.sub(src, a, b - 1)
end
local function has(s, sub) return s ~= nil and string.find(s, sub, 1, true) ~= nil end

-- ===========================================================================
-- SETTING
-- ===========================================================================
local SETTINGS = read(Z .. "Settings.lua")
local blk = cut(SETTINGS, "-- ----- THE LIST'S COLUMNS", "-- ----- THE KEYS OF THE OPTION NAMES")
check("SETTING: the block is there", blk ~= nil)
local saved = 0
local made = {}
local function combo(id)
    local o = { id = id, items = {}, value = nil }
    function o:addItem(name, def) self.items[#self.items + 1] = name; if def then self.value = #self.items end end
    function o:setValue(v) self.value = v end
    function o:getValue() return self.value end
    made[#made + 1] = o
    return o
end
local SZ = { Settings = {}, tr = function(k) return k end }
local env = setmetatable({
    ZeD = SZ,
    opts = { addComboBox = function(_, id) return combo(id) end },
    getText = function(k) return k end,
    liveIdx = function(o) return o:getValue() end,
    saveModOptions = function() saved = saved + 1 end,
}, { __index = _G })
local f = blk and loadstring(blk, "@Settings.lua(listCols)")
if f then setfenv(f, env); local ok, e = pcall(f); check("SETTING: the block runs", ok, e) end
local S = SZ.Settings
check("SETTING: three options, in order", #made == 3 and made[1].id == "listColCat" and made[2].id == "listColCond" and made[3].id == "listColWt")
check("SETTING: each Off, then On (the default)", made[1].items[1] == "UI_Off" and made[1].items[2] == "UI_On" and made[1].value == 2)
check("SETTING: all three shown by default", S.listCol and S.listCol("cat") and S.listCol("cond") and S.listCol("wt"))
S.setListCol("wt", false)
check("SETTING: Weight off: the option off, saved at once", made[3].value == 1 and not S.listCol("wt") and saved == 1)
S.setListCol("wt", true)
check("SETTING: Weight back on", S.listCol("wt") and saved == 2)
check("SETTING: an unknown key reads shown and sets nothing", S.listCol("nope") == true and (S.setListCol("nope", false) or saved == 2))
check("SETTING: the labels are the list's own headings", S.listColLabels[1] == "UI_ZeD_Inv_ColCat" and S.listColLabels[2] == "UI_ZeD_Inv_ColCond" and S.listColLabels[3] == "UI_ZeD_Inv_ColWt")

-- ===========================================================================
-- FIT (the real block of renderItemList, run on its own)
-- ===========================================================================
local IR = read(Z .. "InventoryRenderer.lua")
local helpers = (cut(IR, "local function wtShare(cw, set)", "-- (Nov 16 2026, Multi-Slot 0.2") or "")
local fitFn = cut(IR, "local function fitColumns(room, catW, condW, condName)", "ZeD.InventoryRenderer._fitColumns = fitColumns") or ""
local colBlk = cut(IR, "    if ZeD.Settings and ZeD.Settings.listCol then\n        self._catOff", "\n    -- Column X positions")
check("FIT: the column block is there", colBlk ~= nil)
local fitSrc = helpers .. "\n" .. fitFn .. "\nreturn function(self, ZeD, T, colWData, colW, nameX, padX, scrollW, MIN_NAME, catColW, condColW, wtColW)\n" ..
    "    local showCond, showCat = true, true\n" .. (colBlk or "") ..
    "\n    return showCat, showCond, catColW, condColW, wtColW\nend\n"
local mk, err = loadstring(fitSrc, "@InventoryRenderer.lua(columns)")
check("FIT: the block compiles", mk ~= nil, err)
local layout = mk and mk()
local ON = { cat = true, cond = true, wt = true }
local ZE = { Settings = { listCol = function(k) return ON[k] end }, InventoryRenderer = { COND_NAME_U = 140 } }
local TT = { px = function(n) return n end }
-- the usual widths at 1x: Category 90, Status 90, Weight 46 (bracket 46, unit 34)
local CW = { cat = 90, cond = 90, wt = 46, wtB = 46, wtU = 34, wtC = 46 }
local function run(colW)
    local self = {}
    local sc, so, cw, dw, ww = layout(self, ZE, TT, CW, colW, 30, 6, 10, 100, CW.cat, CW.cond, CW.wt)
    return { cat = sc, cond = so, catW = cw, condW = dw, wtW = ww, self = self }
end
if layout then
    -- all ticked: as before (the usual 372 list: Category, no Status; a wide one both; a narrow one neither)
    local r = run(372)
    check("FIT: all ticked, 372 wide: Category and Weight, no Status (as before)", r.cat and not r.cond and r.wtW > 0)
    r = run(560)
    check("FIT: all ticked, 560 wide: all three", r.cat and r.cond and r.wtW > 0)
    r = run(220)
    check("FIT: all ticked, 220 wide: Weight only (Status first, then Category fold)", not r.cat and not r.cond and r.wtW > 0)
    -- Category off: Status gets its room
    ON.cat = false
    r = run(372)
    check("FIT: Category off, 372 wide: Status shows where Category stood", not r.cat and r.cond and r.catW == 0 and r.wtW > 0)
    r = run(260)
    check("FIT: Category off, 260 wide: Status still folds when narrow", not r.cat and not r.cond)
    -- the director's example: only the item and its condition
    ON.wt = false
    r = run(372)
    check("FIT: Category and Weight off: the name and Status only", not r.cat and r.cond and r.wtW == 0)
    check("FIT: ... the panel knows Weight is off (the sort reads it)", r.self._wtOff == true and r.self._catOff == true and r.self._condOff == false)
    -- Status off: never shown, even wide
    ON.cat, ON.wt, ON.cond = true, true, false
    r = run(900)
    check("FIT: Status off, 900 wide: Category and Weight, never Status", r.cat and not r.cond and r.condW == 0 and r.wtW > 0)
    -- Weight off, the others on
    ON.cond, ON.wt = true, false
    r = run(560)
    check("FIT: Weight off, 560 wide: Category and Status, no Weight", r.cat and r.cond and r.wtW == 0)
    -- nothing ticked: the name alone
    ON.cat, ON.cond, ON.wt = false, false, false
    r = run(372)
    check("FIT: nothing ticked: the name alone", not r.cat and not r.cond and r.catW == 0 and r.condW == 0 and r.wtW == 0)
    ON.cat, ON.cond, ON.wt = true, true, true
end

-- ===========================================================================
-- SORT
-- ===========================================================================
local sortSrc = cut(IR, "function ZeD.InventoryRenderer.listSort(panel, col, showCond)", "\n-- (Grid width")
local grid = false
-- (no global containerKeyOf: in the game it is a local declared below listSort, so listSort must reach it through
-- the module's field; QA found the global call throwing, Dec 6 2026)
local senv = setmetatable({ ZeD = { InventoryRenderer = { isGridKey = function() return grid end,
    _containerKeyOf = function() return "k" end } }, getSpecificPlayer = function() return {} end }, { __index = _G })
local sf = sortSrc and loadstring(sortSrc)
if sf then setfenv(sf, senv); pcall(sf) end
local LS = senv.ZeD.InventoryRenderer.listSort
check("SORT: listSort is there", type(LS) == "function")
if LS then
    check("SORT: Weight shown: a Weight sort stays", LS({ _wtOff = false }, "wt", true) == "wt")
    check("SORT: Weight off: a Weight sort sorts as Name", LS({ _wtOff = true }, "wt", true) == "name")
    check("SORT: ... but the grid keeps it (it has every key)", (function() grid = true; local v = LS({ _wtOff = true }, "wt", true); grid = false; return v end)() == "wt")
    check("SORT: Status hidden: as Name (as before)", LS({}, "cond", false) == "name")
    check("SORT: Category stays with its column off (its headings say it)", LS({ _catOff = true }, "cat", true) == "cat")
end
-- L3: the real padSort with its padList
local padSrc = cut(IR, "local function padList(win)", "\n-- R3: the container on show")
local pz = { Settings = { listCol = function(k) return ON[k] end }, InventoryRenderer = {}, uiSound = function() end, Input = {} }
local penv = setmetatable({ ZeD = pz, SORT_COLS = { "name", "cat", "cond", "wt" } }, { __index = _G })
local pf = padSrc and loadstring("local SORT_COLS = SORT_COLS\n" .. padSrc)
if pf then setfenv(pf, penv); pcall(pf) end
local PS = pz.InventoryRenderer.padSort
check("SORT: padSort is there", type(PS) == "function")
if PS then
    local cnt = { _sortCol = "cond", _sortAsc = false, _showCond = true }
    local win = { _mainContent = cnt }
    ON.wt = false
    PS(win)
    check("SORT: L3 past Status with Weight off: round to Name", cnt._sortCol == "name", cnt._sortCol)
    cnt._sortCol, cnt._sortAsc, cnt._showCond = "cat", false, false
    PS(win)
    check("SORT: L3 past Category with Status hidden and Weight off: round to Name", cnt._sortCol == "name", cnt._sortCol)
    ON.wt = true
    cnt._sortCol, cnt._sortAsc, cnt._showCond = "cond", false, true
    PS(win)
    check("SORT: all shown: Status then Weight (as before)", cnt._sortCol == "wt", cnt._sortCol)
end

-- ===========================================================================
-- WHEEL
-- ===========================================================================
local DW = read(Z .. "ZeD_DpadWheels.lua")
local wsrc = cut(DW, "function Z.listColsWheel()", "-- the label of a combo's choice")
local wz = {}
local flips = {}
local wenv = setmetatable({ Z = wz, tr = function(k) return k end,
    inUse = function(on) return on and "UI_ZeD_Wheel_InUse" or nil end,
    ZeD = { Settings = { listColKeys = { "cat", "cond", "wt" }, listColLabels = { "C", "S", "W" },
        listCol = function(k) return ON[k] end, setListCol = function(k, v) ON[k] = v; flips[#flips + 1] = k end } } }, { __index = _G })
local wf = wsrc and loadstring(wsrc)
if wf then setfenv(wf, wenv); pcall(wf) end
check("WHEEL: the slices are there", type(wz.listColsWheel) == "function" and type(wz.listColsDetail) == "function")
if wz.listColsWheel then
    local out = wz.listColsWheel()
    check("WHEEL: three slices, Category, Status, Weight", #out == 3 and out[1].name == "C" and out[2].name == "S" and out[3].name == "W")
    check("WHEEL: all shown: each says In use", out[1].detail and out[2].detail and out[3].detail)
    out[1].run()
    check("WHEEL: Category's slice turns it off", ON.cat == false and flips[1] == "cat")
    out = wz.listColsWheel()
    check("WHEEL: ... and no longer says In use", out[1].detail == nil)
    check("WHEEL: the top slice's line names the shown ones", wz.listColsDetail() == "S, W", wz.listColsDetail())
    out[1].run()
    check("WHEEL: pressed again: back on", ON.cat == true)
end
check("WHEEL: the slice is on the Z wheel, after UI scale", has(DW, '{ name = tr("UI_ZeD_Settings_ListCols"), icon = "view_list"') and has(DW, "sub = Z.listColsWheel"))

-- ===========================================================================
-- WIRE
-- ===========================================================================
local WM = read(Z .. "ZeD_WindowMenu.lua")
check("WIRE: the window menu's List columns, on the Character and World windows only", has(WM, "if pair and S.listColKeys and S.setListCol then"))
check("WIRE: ... a check on each shown column, a press flips it", has(WM, "function() S.setListCol(k, not S.listCol(k)) end,") and has(WM, "function() return S.listCol(k) end)"))
local OG = read(Z .. "ZeD_MainMenuOptionGroups.lua")
check("WIRE: ZeD setup's Windows: one row of check boxes", has(OG, '{ "listColCat", nil, merge = "listCols" }') and has(OG, "listCols = { name = \"UI_ZeD_Settings_ListCols\""))
check("WIRE: ... Defaults ticks them all again (on = true)", has(OG, "on = true,") and has(OG, "local def = d.on and 2 or 1"))
check("WIRE: ... the other two are never under Other", has(OG, '"listColCond", "listColWt" }'))
check("WIRE: nothing drawn for an unticked Weight (rows, stack heads, heading, divider)",
    has(IR, "if wtColW > 0 then   -- (punch 298: unticked, no Weight heading)") and select(2, string.gsub(IR, "if wtColW > 0 then hZ%(\"div:wt\"", "")) == 2
    and has(IR, "        if wtColW > 0 then\n            A.drawTextRight(self, weightText(item, stackInfo"))
check("WIRE: an open stack's rows keep their condition in the Category spot only while Status is ticked",
    has(IR, "elseif not moving and isChild and not showCond and not self._condOff then"))
-- the words, in every language
local LANGS = { "AR", "CA", "CH", "CN", "CS", "DA", "DE", "EN", "ES", "ES_CL", "ES_MX", "FI", "FR", "HU", "ID", "IT", "JP", "KO",
    "NL", "NO", "PL", "PT", "PTBR", "RO", "RU", "TH", "TR", "UA" }
local missing = {}
for _, l in ipairs(LANGS) do
    local j = read(ROOT .. "42/media/lua/shared/Translate/" .. l .. "/UI.json")
    if not (has(j, '"UI_ZeD_Settings_ListCols"') and has(j, '"UI_ZeD_Settings_ListColsTip"')) then missing[#missing + 1] = l end
end
check("WIRE: the name and help in all 28 languages", #missing == 0, table.concat(missing, " "))

print("list_cols_298_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
