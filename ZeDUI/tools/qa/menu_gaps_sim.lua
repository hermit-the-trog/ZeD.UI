-- ZeDUI/tools/qa/menu_gaps_sim.lua  (Dec 23 2026, Build): punch 351 on the main menu's and the pause menu's windows. The
-- functions that draw a list's Find row, its tabs, the settings rows, the color pop-ups and the rest are cut out of
-- ZeD's own files and run over a panel that notes each line and each pressed thing; every pressed thing must stand 6u
-- clear of the nearest line over it and under it, at both text sizes and the usual UI scales.
-- What it can't show: the look itself (collections/gap_watch.lua measures the game).
--   lua ZeDUI/tools/qa/menu_gaps_sim.lua      (from the repo root; Lua 5.1)
-- It prints FAIL lines and a last line "menu_gaps_sim: N checks, M failed", and exits 1 if any failed.
local DIR = "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(what, ok, got)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. what .. (got ~= nil and ("  (" .. tostring(got) .. ")") or "")) end
end
local SRC = {}
local function read(f)
    if not SRC[f] then
        local h = assert(io.open(DIR .. f, "rb"), f)
        SRC[f] = "\n" .. h:read("*a"):gsub("\r\n", "\n"); h:close()
    end
    return SRC[f]
end
-- one function at the left edge (a local one as a plain name of the test's own world)
local function cut(f, head)
    local s = read(f)
    local a = assert(s:find("\n" .. head, 1, true), f .. ": no " .. head)
    local t = s:sub(a + 1, select(2, s:find("\nend\n", a, true)))
    return (t:gsub("^local function ", "function "))
end
-- a line of numbers: "local A, B = 1, 2" as "A, B = 1, 2"
local function nums(f, head)
    local s = read(f)
    local a = assert(s:find("\nlocal " .. head, 1, true), f .. ": no " .. head)
    return (s:sub(a + 7, s:find("\n", a + 1, true)):gsub("%-%-.*", "\n"))
end

local WHO, S = "", 1   -- (the case's name, the UI scale)
local lines, boxes, places
local function noop() end
local function note(x, y, w, h) lines[#lines + 1] = { x = x, y = y, w = w, h = h } end
local function frame(x, y, w, h, u) note(x, y, w, u); note(x, y + h - u, w, u); note(x, y, u, h); note(x + w - u, y, u, h) end
local function pressed(name, x, y, w, h) boxes[#boxes + 1] = { name = name, x = x, y = y, w = w, h = h } end

-- how far each noted box is from the nearest line over it and under it (a box's own frame is not noted)
local function clear(b)
    local up, down
    for _, l in ipairs(lines) do
        if l.w > l.h and l.x < b.x + b.w and b.x < l.x + l.w then
            if l.y + l.h <= b.y then up = math.min(up or 1e9, b.y - l.y - l.h) end
            if l.y >= b.y + b.h then down = math.min(down or 1e9, l.y - b.y - b.h) end
        end
    end
    return up, down
end
-- 6u, whole at 1x; past it the units' rounding may take a pixel
local function six(v) return v >= 6 * S - (S > 1 and 1 or 0) end
-- want: at least this many pressed things; only: "first" its line over, "last" its line under (a scrolled list: the rows
-- between are cut where the list is)
local function judge(want, only)
    check(WHO .. ": something to measure", #boxes >= (want or 1), #boxes)
    for i, b in ipairs(boxes) do
        local up, down = clear(b)
        if only == "first" then up, down = (i == 1) and up or nil, nil
        elseif only == "last" then up, down = nil, (i == #boxes) and down or nil end
        if b.tab then down = nil end   -- (a tab stands on the line under it: the folder's own edge)
        places = places + 1
        check(WHO .. ": " .. b.name .. " 6u clear of the line over it", up == nil or six(up), up)
        check(WHO .. ": " .. b.name .. " 6u clear of the line under it", down == nil or six(down), down)
    end
end

-- the world a cut function runs in
local function world(size, scale)
    local k = scale * ((size == "large") and 1.15 or 1)
    local function fl(v) return math.floor(v + 0.5) end
    local px = function(n) return fl(n * k) end
    local c = { r = 1, g = 1, b = 1, a = 1 }
    local T = setmetatable({ px = px, hair = px(1), scale = k, buttonH = fl(((size == "large") and 30 or 26) * scale), tabH = fl(((size == "large") and 28 or 24) * scale),
        checkboxSz = fl(((size == "large") and 15 or 13) * scale), sp = { scrollbarW = px(12), tabGap = px(2), tabPadX = px(12), buttonPadX = px(8) } },
        { __index = function(_, n) if tostring(n):find("^font") then return n end return c end })
    local W = { boxH = px(24) }
    W.ZeD = { T = T, tr = function(n) return n end, textCase = function(s) return s end, Text = { draw = noop, height = function() return px(20) end },
        Font = { sdf = { head = { face = 64 } } }, TM = {}, Help = { set = noop }, Surface = { fill = noop }, LABELS = { { k = "red", name = "red" } },
        PxIcon = { has = function() return false end }, Focus = { mark = noop },
        Atoms = { drawDividerH = function(_, x, y, w) note(x, y, w, px(1)) end, frame = function(_, x, y, w, h) if W.frames ~= false then frame(x, y, w, h, px(1)) end end,
            drawCheckbox = noop, drawStatusDot = noop, drawSmoothBar = noop, drawHardShadow = noop, truncateText = function(s) return s end,
            wrapText = function(s) return { s } end, radioSize = function() return px(13) end },
        Molecules = { buttonW = function(s) return #tostring(s) * px(6) + px(20) end, drawSectionHeader = noop, drawEmptyLine = noop,
            drawTab = function(_, x, y, t) pressed("tab " .. t, x, y, px(60), T.tabH); boxes[#boxes].tab = true; return px(60) end,
            drawButton = function(_, x, y, w, h, t) pressed(t, x, y, w, h) end } }
    W.MM = { ctx = {}, U = { STACK_PAD = 12 }, fontH = function() return px(13) + 3 end, textW = function(_, s) return #tostring(s) * px(6) end, gamepad = function() return false end,
        rowLook = noop, rowWash = noop, scrollBar = noop, focusOpts = noop, clickSound = noop, hoverSound = noop, palShown = noop, paneView = noop, panePad = noop,
        now = function() return 0 end, mapText = tostring, modeName = tostring, DOT = " | ",
        drawBtn = function(_, b) local h = b.compact and (T.buttonH - px(4)) or b.h; pressed(b.text, b.x, b.y + math.floor((b.h - h) / 2), b.w, h) end }
    W.UI = { styleEntry = function(e, x, y, w, h) e.x, e.y, e.width, e.height = x, y, w, h; pressed("the field", x, y, w, h) end, fieldStop = noop }
    W.styleEntry, W.fieldStop, W.typeIn = W.UI.styleEntry, noop, noop
    W.getMouseX, W.getMouseY = function() return -1 end, function() return -1 end
    W.getText = function(n) return n end
    W.EMPTY = {}
    setmetatable(W, { __index = _G })
    local function run(...)
        local f = assert(loadstring(table.concat({ ... }, "\n")))
        setfenv(f, W); f()
    end
    run(cut("Atoms.lua", "function ZeD.Atoms.ctlRowH("), cut("ZeD_MainMenuSaves.lua", "local function insetBox("), cut("ZeD_MainMenuSaves.lua", "local function findRowH("))
    W.UI.insetBox, W.UI.findRowH = W.insetBox, W.findRowH
    local field = function() return { getInternalText = function() return "" end, getText = function() return "" end, isVisible = function() return true end, setVisible = noop, isFocused = noop, focus = noop, unfocus = noop } end
    local function win(more)
        local w = { kind = "k", width = px(960), height = px(640), _specs = {}, _hits = {}, scroll = 0, dscroll = 0, find = field(), pfind = field(), edit = field(),
            getAbsoluteX = function() return 0 end, getAbsoluteY = function() return 0 end, drawText = noop, setStencilRect = noop, clearStencilRect = noop,
            drawTextureScaled = noop, drawTextureScaledAspect = noop, drawRectBorder = noop, pctx = function() return W.MM.ctx end,
            drawRect = function(_, x, y, w, h) if h <= px(1) and w > px(20) then note(x, y, w, h) end end }
        for n, v in pairs(more or {}) do w[n] = v end
        return w
    end
    return W, T, px, run, win
end

local function case(name) WHO, lines, boxes = name, {}, {} end
places = 0
for _, scale in ipairs({ 1, 1.25, 1.5, 1.75, 2 }) do
    for _, size in ipairs({ "small", "large" }) do
        S = scale
        local at = " (" .. size .. " at " .. scale .. ")"
        local W, T, px, run, win = world(size, scale)
        local M = {}
        W.ZeD_MMOptions, W.ZeD_MMServer, W.ZeD_MMMemoriam, W.ZeD_MMLoad, W.ZeD_MMJoin, W.ZeD_MMMods, W.ZeD_MMTraits, W.ZeD_MMDescEdit, W.O = M, M, M, M, M, M, M, M, M
        local x, y, w, h = px(12), px(40), px(400), px(500)

        -- the Find rows with a field
        local F = "ZeD_MainMenuOptions.lua"
        run(nums(F, "PAGES_W, PAGE_ROW_H"), nums(F, "ROW_H, HEAD_H, HELP_H"), cut(F, "function ZeD_MMOptions:drawPages("))
        case("Options, the page list" .. at); M.drawPages(win({ pageIdx = 1 }), x, y, w, h, {}, false); judge()
        run(nums("ZeD_MainMenuServer.lua", "PAGE_ROW_H, HEAD_H"), cut("ZeD_MainMenuServer.lua", "function ZeD_MMServer:drawPages("))
        case("Server settings, the page list" .. at); M.drawPages(win({ pageIdx = 1 }), x, y, w, h, {}, false); judge()
        W.IM, W.tr = { count = function() return 0 end }, W.ZeD.tr
        run(nums("ZeD_MainMenuMemoriam.lua", "ROW_H, STEP"), cut("ZeD_MainMenuMemoriam.lua", "function ZeD_MMMemoriam:drawList("))
        case("In memoriam" .. at); M.drawList(win({ rows = function() return {} end }), x, y, w, h); judge()
        run(nums("ZeD_MainMenuSaves.lua", "HEAD_H, ROW_H, ROW_THUMB"), cut("ZeD_MainMenuSaves.lua", "function ZeD_MMLoad:drawList("))
        case("Load" .. at); M.drawList(win({ view = {} }), x, y, w, h); judge()

        -- Join: the tabs, then Find with its line over it
        W.mp, W.FILTERS = noop, {}
        run(nums("ZeD_MainMenuJoin.lua", "TABS_H, FILTER_H"), cut("ZeD_MainMenuJoin.lua", "function ZeD_MMJoin:drawList("))
        case("Join, Public" .. at)
        M.drawList(win({ tab = "public", publicRows = function() return {} end, drawColumnHeads = function(_, _, cy) return cy end, place = function(_, e, ...) W.UI.styleEntry(e, ...) end }), x, y, w, h)
        judge(3)

        -- Mods and Load order: the tabs, and the row with Find, Sort and Clear
        F = "ZeD_MainMenuMods.lua"
        local SORTS = read(F):find("function ZeD_MMMods:sortButton(", 1, true) ~= nil   -- (the Sort button: the 1.2 line only)
        W.SORT_KEYS = { name = "By name" }
        run(nums(F, "TABS_H, ROW_H, ICON"), SORTS and cut(F, "function ZeD_MMMods:sortButton(") or "", cut(F, "function ZeD_MMMods:drawList("), cut("ZeD_MainMenuModsOrder.lua", "function ZeD_MMMods:findBar("))
        local function specs(v) for _, s in ipairs(v._specs) do if s.text then pressed(s.text, s.x, s.y, s.w, s.h) end end end
        local mods = { filter = "all", tabList = function() return { { "all", "All" }, { "enabled", "On" } }, 0 end, hideIncBox = function() return 0 end, simple = function() return false end,
            sortMode = function() return "name" end, sortButton = M.sortButton, findBar = M.findBar, foldersOn = function() return true end, drawFolderRows = noop }
        local v = win(mods); v.find.getInternalText = function() return "abc" end
        case("Mods, the list" .. at); M.drawList(v, x, y, px(560), h); specs(v); judge(SORTS and 5 or 4)
        F = "ZeD_MainMenuModsOrder.lua"
        run(nums(F, "ROW_H, HEAD_H, GAP_H, TITLE_H"), nums(F, "DETAIL_PAD"), nums(F, "LIST_SHARE"), cut(F, "local function firstFrom("), cut(F, "function ZeD_MMMods:drawOrder("))
        v = win({ page = "order", findBar = M.findBar, orderView = function() return { ents = {}, total = 0, byPlace = {}, q = "abc" } end, orderCheck = noop, orderOffStop = noop, orderDragStep = noop, drawOrderDetail = noop })
        v.find.getInternalText = function() return "abc" end
        case("Load order" .. at); M.drawOrder(v, x, y, px(900), h); specs(v); judge(2)

        -- the load picker: its Find row as tall as before, the list too
        run(cut(F, "function ZeD_MMMods:drawLoadPicker("))
        local listAt
        v = win({ findBar = M.findBar, pickView = function() return {} end, drawPickRows = function(_, _, _, ly, _, lh) listAt = { ly, lh } end,
            pick = { title = "t", how = "after", name = "n", explain = { "one line" }, explainW = px(400) - px(32) - px(20), btns = { ok = { text = "ok" }, cancel = { text = "no" } } } })
        v.pfind.getInternalText = function() return "abc" end
        case("Load after, the picker" .. at); M.drawLoadPicker(v, x, y, w, h); specs(v); judge(3)
        check(WHO .. ": the list starts where it did", math.abs(listAt[1] - (y + px(12) + px(26) + 2 * px(4) + px(34))) <= 2 * scale, listAt[1])

        -- your rules: Remove under the heading
        run(cut(F, "local function paneOff("), cut(F, "function ZeD_MMMods:drawOrderDetail("))
        v = win({ orderDetailModel = function() return { items = { { t = "head", text = "Your rules" }, { t = "rule", lines = { "after x" }, btn = { text = "Remove" } } } } end })
        case("Load order, your rules" .. at); M.drawOrderDetail(v, x, y, w, h, false); specs(v); judge()

        -- a folder's pane: the label swatches, Take out
        F = "ZeD_MainMenuModsFolders.lua"
        W.labelColor, W.drawFolderPic, W.F = function() return nil end, noop, { labelOf = function() return "red" end, setLabel = noop }
        W.DETAIL_PAD, W.KV_ROW_H, W.SW = 12, 20, 18
        check("folder heads: their row is 20", nums(F, "SW"):find("18", 1, true) ~= nil and read(F):find("KV_ROW_H[^\n]*= [^\n]*20") ~= nil)
        run(cut(F, "function ZeD_MMMods:paneHead("), cut(F, "function ZeD_MMMods:labelSwatches("), cut(F, "function ZeD_MMMods:drawFolderDetail("), cut("ZeD_MainMenuMods.lua", "function ZeD_MMMods:paneVerbs("))
        local det = { f = {}, title = "t", sub = "s", verbs = {}, mods = {}, emptyLines = {}, missing = { "Gone" }, outVerbs = { { { "fout:1", "Take out", noop } } }, keptLines = {}, boxLines = {}, orderLines = {}, inHead = "In", missHead = "Missing", boxHead = "Box", iw = w - 2 * px(12) }
        v = win({ _fDet = det, fsel = "f", folderDetailModel = function() return det end, paneHead = M.paneHead, paneLines = function(_, _, _, cy) return cy end, paneVerbs = M.paneVerbs,
            labelSwatches = function(self, ix, cy, ...) pressed("the swatch in use, its ring", ix, cy - T.hair, px(18), px(18)); return M.labelSwatches(self, ix, cy, ...) end })
        W.frames = false
        case("Mods, a folder" .. at); M.drawFolderDetail(v, x, y, w, h); specs(v); judge(2)
        W.frames = nil

        -- a mod's buttons beside its picture: the row that comes under it stands clear of the picture's frame, whatever
        -- the name's height (with a one-line name and no author the fourth row came right under it, 0 to 1 px)
        F = "ZeD_MainMenuMods.lua"
        run(nums(F, "DETAIL_PAD, POSTER"), cut(F, "function ZeD_MMMods:drawDetail("))
        W.MS, W.getTexture = {}, function() return {} end
        do
            local under = 0
            for _, bigH in ipairs({ 20, 22, 24, 26 }) do
                local d = { modId = "m", name = "n", modInfo = { getPosterCount = function() return 1 end, getPoster = noop, getAuthor = noop,
                    getWorkshopID = function() return "1" end, getSource = noop, getUrl = function() return "u" end } }
                W.ZeD.Text.height = function() return px(bigH) end
                v = win({ selected = function() return d end, problem = noop, simple = noop, folderVerb = noop, fsel = nil, filter = "all",
                    drawDetailTabs = function(_, _, _, _, cy) return cy end, drawAbout = function(_, _, _, _, cy) return cy end })
                case("Mods, the buttons by the picture, a name " .. bigH .. " tall" .. at)
                M.drawDetail(v, x, y, px(128 + 12 + 24 + 200), h)
                local picBot = y + px(12) + px(128)
                check(WHO .. ": every button is there", #v._specs == (read(F):find('verb("notes"', 1, true) and 6 or 5), #v._specs)   -- (Change notes: the 1.2 line only)
                for _, s in ipairs(v._specs) do
                    if s.y >= picBot then
                        under = under + 1
                        check(WHO .. ": " .. s.id .. " 6u clear of the picture over it", six(s.y - picBot), s.y - picBot)
                    else
                        check(WHO .. ": " .. s.id .. " beside the picture, not on it", s.x >= x + px(12) + px(128) + px(12), s.x)
                    end
                end
            end
            check("Mods, the buttons by the picture" .. at .. ": some came under it", under > 0)
            W.ZeD.Text.height = function() return px(20) end
        end

        -- a mod's own options: the first row under a heading
        F = "ZeD_MainMenuModsPanes.lua"
        W.MS, W.RS = { isLoaded = function() return true end }, { plan = noop }
        W.S = { optionRows = function() return { count = 1, sections = { { title = "One", entries = { { kind = "combo" } } }, { title = "Two", entries = { { kind = "combo" } } } } } end }
        run(cut(F, "function ZeD_MMMods:drawOptionsTab("))
        local function row(_, _, _, ix, iw, cy) pressed("an option's box", ix + px(100), cy + math.floor((px(32) - px(24)) / 2), px(100), px(24)); return cy + px(32) end
        case("Mods, a mod's options" .. at)
        M.drawOptionsTab(win({ drawOptionRow = row, drawSettingsFiles = function(_, _, _, _, cy) return cy + px(20) end, paneVerbs = function(_, _, _, cy) return cy end, unsaved = noop }), { modId = "m", isActive = true }, x, w, y, 0, h)
        judge(2)

        -- the color pop-ups (all four sides, the ring round the one in use too)
        local function pop(name, f, fn)
            local st = read(f):find("\nlocal PALETTE = ", 1, true)
            run((read(f):sub(st + 7, select(2, read(f):find("}\n", st, true)))), cut(f, "local function paletteColor("))
            local pv = win({ _palette = { row = { control = {} }, anchor = { x = px(300), y = px(100), w = px(10), h = px(10) }, at = 1, near = 1 } })
            W._render = noop
            W.frames = false
            fn(pv)
            W.frames = nil
            local r, a, z = pv._paletteRect, pv._hits[2], pv._hits[#pv._hits]
            check(name .. at .. ": every swatch", #pv._hits == 85, #pv._hits)
            for side, g in pairs({ left = a.x - r.x, top = a.y - r.y, right = r.x + r.w - z.x - z.w, bottom = r.y + r.h - z.y - z.h }) do
                check(name .. at .. ": the swatches 6u clear of the frame, " .. side, six(g - px(1)), g - px(1))
            end
        end
        run(cut(F, "function ZeD_MMMods:drawPalette("))
        pop("Mods, the colors", F, function(pv) M.drawPalette(pv) end)
        F = "ZeD_MainMenuOptions.lua"
        do
            local s = read(F)
            local a = assert(s:find("\nlocal _render = ZeD_MMOptions.render\n", 1, true))
            local b = s:find("\nfunction ZeD_MMOptions:render()", a, true)
            run(s:sub(b + 1, select(2, s:find("\nend\n", b, true))))
        end
        pop("Options, the colors", F, function(pv) M.render(pv) end)

        -- the settings rows: the first and the last one, and a controller's way to them
        run(nums(F, "ROW_H, HEAD_H, HELP_H"), nums(F, "LABEL_SHARE"), nums(F, "COMBO_W, SWATCH_W"), cut(F, "local function edgePad("), cut(F, "function ZeD_MMOptions:drawRows("))
        W.optionsWin, W.askedAlone, W.needsOff, W.underLine, W.labelLines, W.help, W.defaultText = noop, noop, noop, noop, noop, noop, noop
        W.rowLabel = function() return "row" end
        local function rowsOf(n, first, last)
            local t = {}
            for i = 1, n do t[i] = { kind = "combo", control = { options = {} }, n = i } end
            if first then table.insert(t, 1, { kind = first, text = "Head" }) end
            if last then t[#t + 1] = { kind = last, text = "words" } end
            return t
        end
        local function rowWin(more)
            local rv = win(more)
            rv.isChanged, rv.drawControl = noop, function(_, r, cx, ry, cw, rh) pressed("row " .. r.n, cx, ry + math.floor(rh / 2) - math.floor(px(24) / 2), cw, px(24)) end
            rv.rowHeight = function(_, r) return (r.kind == "header") and (px(20) + px(6)) or (r.kind == "note") and px(24) or px(32) end
            return rv
        end
        for _, noBand in ipairs({ false, true }) do
            local what = noBand and "Looks' rows" or "the settings rows"
            local rv = rowWin({ noHelpBand = noBand })
            local rows = rowsOf(40)
            case(what .. ", at the top" .. at); M.drawRows(rv, x, y, w, h, rows, nil, false); judge(5, "first")
            local first = rv._specs[1]
            check(WHO .. ": the first row's stop reaches the list's top", first.ry == 0, first.ry)
            rv._specs, rv.scroll = {}, 1e6
            case(what .. ", at the end" .. at); M.drawRows(rv, x, y, w, h, rows, nil, false); judge(5, "last")
            local z = rv._specs[#rv._specs]
            check(WHO .. ": coming to the last row scrolls to the end", z.ry + z.rh - rv._list.h == rv.scroll, z.ry + z.rh - rv._list.h - rv.scroll)
            check(WHO .. ": and to the first one to the top of it", rv._specs[1].ry == 0)
            local sum = 0
            for i = 2, #rv._specs do sum = sum + ((rv._specs[i].ry == rv._specs[i - 1].ry + rv._specs[i - 1].rh) and 0 or 1) end
            check(WHO .. ": the stops meet, one row to the next", sum == 0, sum)
        end
        do   -- (a list that starts with a heading or ends in words has no room added)
            local rv = rowWin()
            local rows = rowsOf(40, "header", "note")
            rv.scroll = 1e6
            case("a list with a heading" .. at); M.drawRows(rv, x, y, w, h, rows, nil, false)
            check(WHO .. ": as long as its rows", rv.scroll + rv._list.h == 40 * px(32) + px(20) + px(6) + px(24), rv.scroll + rv._list.h)
        end

        -- the game's sounds: Play or Stop in each row
        F = "ZeD_MainMenuOptionsSub.lua"
        W.GameSounds = { isPreviewPlaying = noop }
        W.sndKept = function() return { cats = { { id = 1, title = "All" } } } end
        W.sndRows = function() local t = {}; for i = 1, 30 do t[i] = { name = "s" .. i, label = "s" .. i, snd = { getUserVolume = function() return 1 end } } end; return t end
        run(nums(F, "CAT_ROW_H, CATS_W"), nums(F, "PICK_H, SLIDER_W, PLAY_W"), cut(F, "function O:drawSoundsPage("))
        run((read(F):match("\nlocal (function sndRowH%(%)[^\n]*)")))
        case("the game's sounds" .. at); W.frames = nil
        v = win({ sndCat = 1 })
        W.ZeD.Atoms.frame, W.keepFrame = function(_, fx, fy, fw, fh) if fh > px(100) then frame(fx, fy, fw, fh, px(1)) end end, W.ZeD.Atoms.frame   -- (a slider's thumb is no line)
        M.drawSoundsPage(v, x, y, px(800), h)
        while boxes[#boxes].y + boxes[#boxes].h > v._list.y + v._list.h - px(8) do boxes[#boxes] = nil end   -- (the row the list's foot cuts)
        judge(10)
        W.ZeD.Atoms.frame = W.keepFrame

        -- a note's question
        F = "ZeD_MainMenuNotes.lua"
        run(cut(F, "local function askButtons("))
        case("a note's question" .. at)
        do
            local c = { x = px(50), y = px(50), w = px(124), h = px(124) }
            local up, keep = W.askButtons(c)
            for n, b in pairs({ ["Throw away"] = up, Keep = keep }) do
                check(WHO .. ": " .. n .. " 6u clear of the paper's edge at the sides", six(b.x - c.x - px(1)) and six(c.x + c.w - px(1) - b.x - b.w), b.x - c.x - 1)
            end
            check(WHO .. ": Keep 6u clear of the paper's foot", six(c.y + c.h - px(1) - keep.y - keep.h), c.y + c.h - 1 - keep.y - keep.h)
            check(WHO .. ": two lines of the question stay clear of the buttons", up.y - (c.y + px(9) + px(5) + 2 * (px(13) + 3)) >= 0)
        end

        -- a trait's choice (the One-Eyed trait), on one line and on two
        F = "ZeD_MainMenuTraits.lua"
        run(nums(F, "HEAD_H, PROF_H, TRAIT_H, SKILL_H"), nums(F, "PROF_PIC_W, PROF_PIC_H, TRAIT_ICON"), nums(F, "CHOICE_FOOT"), nums(F, "CHOICE_GAP"), cut(F, "local function choiceW("), cut(F, "function ZeD_MMTraits:drawRow("))
        check("Traits: the choice's row has the foot, on one line and on two", read(F):find('h = T.px(TRAIT_H) + T.px(CHOICE_FOOT), kind = "choice"', 1, true) ~= nil and read(F):find("r.h = T.px(TRAIT_H) * 2 + T.px(CHOICE_FOOT)", 1, true) ~= nil)
        for _, two in ipairs({ false, true }) do
            local rh = px(30) * (two and 2 or 1) + px(W.CHOICE_FOOT)
            case("Traits, a choice" .. (two and " on two lines" or "") .. at)
            note(x, y + rh - px(1), w, px(1))
            M.drawRow(win({ _clipY = 0, _clipH = 1e6 }), { kind = "choice", twoLine = two or nil, choice = { label = "Missing eye:", options = { { id = "l", text = "Left" }, { id = "r", text = "Right" } } } }, x, y, w, rh, false)
            judge(2)
        end

        -- the description editor: the section buttons, a picked section's small buttons over its field
        F = "ZeD_MainMenuDescEdit.lua"
        W.BB = { KINDS = {}, SECTIONS = {}, text = tostring, lines = function(t) return { t } end, drawBlock = function() return px(20) end }
        for i = 1, 60 do W.BB.SECTIONS[i] = { "s" .. i } end
        W.KIND_LABEL, W.HOW, W.INLINE = {}, {}, { text = true }
        run(nums(F, "CARD_PAD, CARD_GAP, HEAD_H"), cut(F, "function ZeD_MMDescEdit:palBtn("), cut(F, "function ZeD_MMDescEdit:drawPalette("), cut(F, "function ZeD_MMDescEdit:headBtn("), cut(F, "function ZeD_MMDescEdit:drawCanvas("))
        for dh = 0, 30, 3 do   -- (the last button that fits, at window heights a few px apart)
            v = win({ palBtn = M.palBtn })
            case("the section buttons, " .. dh .. " taller" .. at); M.drawPalette(v, x, y, px(180), h + dh); specs(v); judge(5)
        end
        v = win({ blocks = { { kind = "text", text = "words" } }, sel = 1, cscroll = 0, headBtn = M.headBtn, bodyH = function() return px(60) end })
        case("a picked section" .. at); M.drawCanvas(v, x, y, px(420), h)
        local fld = boxes[1]
        for _, s in ipairs(v._specs) do
            if s.text and not s.listRow then check(WHO .. ": " .. s.id .. " 6u clear of the field under it", six(fld.y - s.y - s.h), fld.y - s.y - s.h) end
        end
        check(WHO .. ": its head's click box ends where the field starts", v._hits[1].y + v._hits[1].h == fld.y, v._hits[1].y + v._hits[1].h - fld.y)
    end
end
check("the places measured", places > 1000, places)
print("menu_gaps_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
