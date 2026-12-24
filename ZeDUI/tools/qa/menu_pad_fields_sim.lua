-- ZeDUI/tools/qa/menu_pad_fields_sim.lua  (Dec 23 2026, punch 353, B7): the main menu's typed fields by controller. A on a
-- field puts the caret in it with the mouse; with a controller nothing can be typed until ZeD's pad keyboard is up, and these
-- never opened it: a Workshop item's title and change note, a page's text, Find on Mods, Load order and the Load after picker,
-- and the band's name field in the Mods window (a profile, a folder, a separator), which had no controller stop at all.
-- The windows' own functions are cut out of their files and run over stand-ins: the band, the D-pad and A, the field stops
-- and the keyboard's opening and closing are the real ones too.
-- What it can't show: the keyboard's picture, and the frame the game draws it in.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/menu_pad_fields_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]menu_pad_fields_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function noop() end
local kept = {}
local function read(name)
    if not kept[name] then
        local f = assert(io.open(Z .. name, "rb"), name)
        kept[name] = f:read("*a"):gsub("\r\n", "\n")
        f:close()
    end
    return kept[name]
end
-- a top-level piece of a file: from its first words to the line that ends it
local function cut(name, head, tail)
    local s = read(name)
    local a = s:find("\n" .. head, 1, true)
    if not a then check(name .. ": " .. head .. " found", false); return "" end
    tail = tail or "\nend\n"
    local b = select(2, s:find(tail, a, true))
    return s:sub(a + 1, b)
end

-- ---------------------------------------------------------------------------
-- THE STAND-INS
-- ---------------------------------------------------------------------------
local W = setmetatable({}, { __index = _G })
W._G = W
local function run(...)
    local src = table.concat({ ... }, "\n")
    local f, err = loadstring(src)
    if not f then print("menu_pad_fields_sim: " .. tostring(err)); os.exit(1) end
    setfenv(f, W); f()
end
local pad = true
local menu = { name = "MainScreen" }
local jd = { focus = menu, player = 0 }
local color = { r = 1, g = 1, b = 1, a = 1 }
local T = setmetatable({ px = function(v) return v end, buttonH = 26, sp = { buttonPadX = 8, scrollbarW = 12 } }, { __index = function() return color end })
W.MM = { ctx = {}, gamepad = function() return pad end, joypad = function() return jd end, focusOpts = noop, clickSound = noop, hoverSound = noop,
         textW = function(_, s) return #tostring(s) * 7 end, fontH = function() return 14 end, rowLook = noop, pageOf = noop, helpFor = noop, now = function() return 0 end,
         scrollBar = noop, panePad = noop, paneView = noop }
W.hoverSound, W.STACK_PAD, W.EMPTY = noop, 8, {}
W.getText = function(k) return k end
W.ZeD = {
    T = T, tr = function(k) return k end, textCase = function(s) return s end, Focus = { mark = noop }, Help = { set = noop },
    Atoms = { frame = noop, wrapText = function(s, _, w)       -- (a line holds a seventh of the width in letters)
        local n, out = math.max(1, math.floor(w / 7)), {}
        repeat out[#out + 1] = s:sub(1, n); s = s:sub(n + 1) until s == ""
        return out
    end },
    Molecules = { buttonW = function(s) return #tostring(s) * 7 + 20 end, drawEmptyLine = noop },
}
-- the band: its buttons from the right edge
W.MM.band = function(win, y, w, row, btns, ask)
    local x = w - 8
    for i = #btns, 1, -1 do
        local b = btns[i]
        local bw = W.ZeD.Molecules.buttonW(b.text)
        x = x - bw
        win._specs[#win._specs + 1] = { id = b.id, text = b.text, fn = b.fn, disabled = b.disabled, row = row, col = i, x = x, y = y + 7, w = bw, h = 26, band = true }
        x = x - 8
    end
end
W.MM.bandFieldX = function(ask) return 18 + #tostring(ask or "") * 7 end

-- a text field of the game's: a caret, shown or not
local function field(text)
    local e = { javaObject = { onTextChange = noop }, onTextChange = noop, text = text or "", shown = false, caret = 0 }
    function e:getText() return self.text end
    function e:getInternalText() return self.text end
    function e:setText(t) self.text = tostring(t); self.caret = #self.text end
    function e:setVisible(v) self.shown = v end
    function e:isVisible() return self.shown end
    function e:isReallyVisible() return self.shown end
    function e:focus() self.on = true end
    function e:unfocus() self.on = false end
    function e:isFocused() return self.on == true end
    function e:getCursorPos() return self.caret end
    function e:setCursorPos(n) self.caret = n end
    return e
end

-- the pad keyboard: its own way to open on a field and to shut; put away on the frame its field is not shown
local KB = {}
W.ZeD.Keyboard = KB
W.updateJoypadFocus, W.getSpecificPlayer = noop, noop
W.ZeD_Keyboard, W.KB = {}, KB
run(cut("ZeD_Keyboard.lua", "function ZeD_Keyboard:accept()"), cut("ZeD_Keyboard.lua", "function ZeD_Keyboard:hide()"),
    cut("ZeD_Keyboard.lua", "function KB.entryOf("), cut("ZeD_Keyboard.lua", "function KB.edit("))
local kb = setmetatable({ setVisible = noop, removeFromUIManager = noop }, { __index = W.ZeD_Keyboard })
W.OnScreenKeyboard = { Show = function(pn, e, j)
    kb.playerNum, kb.textEntryBox, kb.joypadData, kb.onAccept, kb.onCancel = pn, e, j, nil, nil
    e:focus()
    if j.focus ~= kb then kb.prevFocus = j.focus; j.focus = kb end
    return kb
end }
check("the keyboard goes with a field that is not shown, as here", read("ZeD_Keyboard.lua"):find("if not (e and e:isReallyVisible()) then self:hide(); return end", 1, true) ~= nil)
local function up(e) return jd.focus == kb and kb.textEntryBox == e end
local function kbFrame() if jd.focus == kb and not kb.textEntryBox:isReallyVisible() then kb:hide() end end
local function kbAway() if jd.focus == kb then kb:accept() end; jd.focus = menu end

-- the menu windows' D-pad and A, their field stops, the band's buttons
run("ZeD.SpatialNav = {}\nlocal N = ZeD.SpatialNav\nlocal SIDE_WEIGHT, CROSS_WEIGHT, LEFT_BIAS = 2, 0.05, 0.5\n" .. cut("Input/SpatialNav.lua", "function N.cost("), cut("Input/SpatialNav.lua", "function N.pick("))
W.ZeD_MMWindow = {}
for _, n in ipairs({ "listOf", "specRect", "chosenRow", "joyDir", "focusRows", "focusPos", "joyA" }) do run(cut("ZeD_MainMenu.lua", "function ZeD_MMWindow:" .. n .. "(")) end
run("local MM = MM\n" .. cut("ZeD_MainMenuSaves.lua", "local function stripSpecs("), cut("ZeD_MainMenuSaves.lua", "local function typeIn("), cut("ZeD_MainMenuSaves.lua", "local function fieldStop("),
    "UI = { stripSpecs = stripSpecs, typeIn = typeIn, fieldStop = fieldStop, insetBox = function() end }")
W.UI.styleEntry = function(e, x, y, w, h) e.x, e.y, e.width, e.height = x, y, w, h end
local function window(class, more)
    local w = { kind = "k", width = 1000, height = 700, scroll = 0, _specs = {}, _hits = {}, getAbsoluteX = function() return 0 end, getAbsoluteY = function() return 0 end,
                drawText = noop, drawRect = noop, setStencilRect = noop, clearStencilRect = noop, say = noop }
    for k, v in pairs(more or {}) do w[k] = v end
    return setmetatable(w, { __index = class })
end
local function stop(w, id) for _, s in ipairs(w._specs) do if s.id == id then return s end end end

-- ---------------------------------------------------------------------------
-- 1. a Workshop item's title and change note
-- ---------------------------------------------------------------------------
do
    W.ZeD_MMWorkshop = setmetatable({}, { __index = W.ZeD_MMWindow })
    run(cut("ZeD_MainMenuWorkshop.lua", "function ZeD_MMWorkshop:formEntry("))
    local w = window(W.ZeD_MMWorkshop, { _fv = { y = 0, h = 600 } })
    for _, f in ipairs({ { "f:title", "the title", 24 }, { "f:note", "the change note", 80 } }) do
        local e = field("My mod")
        w._specs = {}
        w:formEntry(e, f[1], 20, 40, 400, f[3], 450)
        w.focusId = f[1]
        w:joyA(); kbFrame()
        check("Workshop, A on " .. f[2] .. " brings the pad keyboard", up(e))
        kbAway()
        check("Workshop, " .. f[2] .. ": shut, the menu has the controller again and the field lets go", jd.focus == menu and not e:isFocused() and w.focusId == f[1])
        pad = false
        w:joyA()
        check("Workshop, " .. f[2] .. ": with no controller the caret only", e:isFocused() and not up(e))
        pad = true
    end

    -- the change note's box grows with its words: in a form taller than its place it stays in full view (the form's real lines)
    local WS = "ZeD_MainMenuWorkshop.lua"
    W.BB = { plain = function(s) return s end, bytes = function(s) return #s end, count = tostring }
    W.ZeD.btnCase, W.ZeD.trBare = W.ZeD.textCase, W.ZeD.tr
    W.ZeD.Atoms.drawStatusDot, W.ZeD.Atoms.truncateText = noop, function(s) return s end
    run(cut(WS, "local LIST_SHARE, ROW_H, LABEL_W, PAD", ", 96\n"), cut(WS, "local NOTE_LINES, NOTE_MIN, NOTE_MAX", ", 8\n"), cut(WS, "local function label("), cut(WS, "function ZeD_MMWorkshop:paneText("),
        cut(WS, "function ZeD_MMWorkshop:formBtn("), cut(WS, "function ZeD_MMWorkshop:drawForm("), cut(WS, "function ZeD_MMWorkshop:formBottom("), cut(WS, "function ZeD_MMWorkshop:noteH("))
    local H = 260
    local function frame()
        w._specs, w._hits = {}, {}
        w:drawForm(10, 10, 600, H)
        kbFrame()
    end
    local function open()
        local it = { getID = function() return 123 end, getContentFolder = function() return "Contents" end }
        w = window(W.ZeD_MMWorkshop, { titleE = field("My mod"), noteE = field(), desc = "A mod.", fscroll = 0, item = function() return it end, descRoom = function() return 8000 end,
                                       formTop = function(_, _, _, _, cy) return cy + 230 end })
        frame()
    end
    local function type(e)       -- (90 words, frame by frame, as long as it is up)
        local n, text = 0, ""
        for _ = 1, 90 do
            if up(e) or (not pad and e.shown) then n, text = n + 1, text .. "changed "; e:setText(text); frame() end
        end
        return n
    end
    open()
    check("Workshop, a small form: the change note is under its foot", not w.noteE.shown)
    w.focusId = "f:note"; frame(); frame()
    w:joyA(); frame()
    check("Workshop, a small form: A on the change note brings the pad keyboard", up(w.noteE))
    local n = type(w.noteE)
    check("Workshop, a small form: it stays while the note grows to its 8 lines", n == 90 and up(w.noteE) and w.noteE.height == 8 * 16 + 8, n .. " words in, " .. tostring(w.noteE.height) .. " high")
    kbAway(); frame()
    -- the same with the mouse: the box a player types in
    pad = false
    open()
    w.fscroll = 1000; frame(); frame()
    for _ = 1, 40 do if w.fscroll > 0 and stop(w, "f:note").y + w.noteE.height < 10 + H - 8 then w.fscroll = w.fscroll - 4; frame() end end
    w.noteE:focus()
    local at = w.fscroll
    w.noteE:setText("one word"); frame()
    check("Workshop, a small form, the mouse: a word on the same line moves nothing", w.noteE.shown and w.fscroll == at and at > 0, w.fscroll .. " from " .. at)
    n = type(w.noteE)
    check("Workshop, a small form, the mouse: the box stays while the note grows", n == 90 and w.noteE.shown, n .. " words in")
    w.fscroll = 0; frame()
    check("Workshop, a small form, the mouse: the wheel can still leave it", w.fscroll == 0 and not w.noteE.shown, w.fscroll)
    pad = true
end

-- ---------------------------------------------------------------------------
-- 2. Find: the Mods list, Load order, the Load after picker
-- ---------------------------------------------------------------------------
W.ZeD_MMMods = setmetatable({}, { __index = W.ZeD_MMWindow })
do
    run(cut("ZeD_MainMenuModsOrder.lua", "function ZeD_MMMods:findBar("))
    local w = window(W.ZeD_MMMods, { find = field(), pfind = field() })
    w.find.shown, w.pfind.shown = true, true
    for _, f in ipairs({ { "find", w.find, "Find" }, { "lpfind", w.pfind, "the picker's Find" } }) do
        w._specs, w._hits = {}, {}
        w:findBar(10, 10, 400, 36, f[2], f[1], nil)
        w.focusId = f[1]
        w:joyA(); kbFrame()
        check("Mods, A on " .. f[3] .. " brings the pad keyboard", up(f[2]))
        kbAway()
        w._hits[1].fn()
        check("Mods, " .. f[3] .. ": a click takes the caret as before", f[2]:isFocused() and not up(f[2]))
        f[2]:unfocus()
    end
end

-- ---------------------------------------------------------------------------
-- 3. the Mods window's band: a name asked for
-- ---------------------------------------------------------------------------
do
    local MODS, SEPS, FOLD = "ZeD_MainMenuMods.lua", "ZeD_MainMenuModsSeps.lua", "ZeD_MainMenuModsFolders.lua"
    local taken = { Old = true }
    W.F = { NAME_MAX = 48, trim = function(s) return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "")) end, byId = function() return { name = "Old" } end,
            nameProblem = function(n) if n == "" then return "UI_ZeD_Folders_NameEmpty" end end }
    W.model = noop
    run(cut(MODS, "local FIELD_MODES = ", "ZeD_MMMods.FIELD_MODES = FIELD_MODES\n"), cut(MODS, "local SAFE_ANSWER = ", "MM31)\n"), cut(MODS, "function ZeD_MMMods:setConfirm("),
        cut(MODS, "function ZeD_MMMods:prerender("), cut(MODS, "function ZeD_MMMods:buildStrip("), cut(MODS, "local function inBand(", "end\n"), cut(MODS, "function ZeD_MMMods:joyDir("), cut(FOLD, "function ZeD_MMMods:folderStrip("))
    run(cut(SEPS, "local FM = ", "FM.srename = true end\n"), "local NAME_MAX = 48\nlocal function nameTaken() return nil end", cut(SEPS, "local _setConfirm = "), cut(SEPS, "local _buildStrip = "),
        cut(SEPS, "function ZeD_MMMods:sepConfirmStrip("))
    -- (the window's own frame, its panes stood in for)
    W.MS, W.ZeD_Window, W.LIST_SHARE, W.U = { step = noop, wsPoll = noop }, { prerender = noop }, 0.48, { STACK_PAD = 8 }
    W.UI.placeOnTube, W.MM.bandH, T.titleBarH = function() return 1000, 700 end, function() return 40 end, 20
    local w, made, turned
    local function rows(id)      -- (the list's rows: A on one turns its mod on or off, or loads its profile, the first No mods)
        return function(s)
            for i = 1, 12 do
                s._specs[#s._specs + 1] = { id = id .. i, listRow = true, key = "m" .. i, row = i, col = 1, x = 10, y = 60 + i * 40, w = 500, h = 40, clipTop = 60, clipBot = 600, ry = (i - 1) * 40, rh = 40, fn = function() turned = i end }
            end
        end
    end
    local function frame()
        w:prerender()
        kbFrame()
    end
    local function open(mode)
        made, turned = nil, nil
        w = window(W.ZeD_MMMods, { field = field(), find = field(), page = "list", confirm = false, focusId = "mrow:3", sel = "m3", psel = "Old", _fieldPre = "Old", oLo = {}, dscroll = 0,
                                   sepGet = function() return { name = "Old" } end, fieldEnter = function(s) made = s.confirm .. " " .. s.field:getText() end,
                                   nameFree = function(_, n, but) return n ~= "" and (not taken[n] or n == but) end,
                                   warmFind = noop, paletteWatch = noop, counts = function() return 12, 3 end, profileInUse = noop, footerHeight = function() return 20 end,
                                   tabList = function() return {}, 300 end, drawList = rows("mrow:"), drawDetail = noop, drawProfiles = rows("prow:"),
                                   buildStrip = function(s, ...) if s.confirm then W.ZeD_MMMods.buildStrip(s, ...) end end })
        frame()
        w:setConfirm(mode)
        frame()
    end
    for _, q in ipairs({ { "save", "New profile" }, { "paste", "Paste a profile's text", "Mine: a; b;" }, { "rename", "Rename a profile" }, { "dup", "Duplicate a profile" },
                         { "fnew", "New folder" }, { "frename", "Rename a folder" }, { "snew", "New separator" }, { "srename", "Rename a separator" } }) do
        local words = q[3] or "Winter"
        open(q[1])
        for _ = 1, 4 do if w.focusId ~= "field:band" then w:joyDir("left"); frame() end end
        w:joyA(); frame()
        local on = up(w.field)
        check(q[2] .. ": Left and A bring the pad keyboard on the name", on, tostring(w.focusId) .. (turned and ", a mod of the list turned on or off" or ""))
        if on then w.field:setText(words) end
        kbAway(); frame()
        for _ = 1, 3 do w:joyDir("right"); frame() end
        w:joyA()
        check(q[2] .. ": then Right to its button, and A", made == q[1] .. " " .. words, tostring(made) .. ", on " .. tostring(w.focusId))
        -- the hand never leaves the question for the list
        open(q[1])
        local out = false
        for _, d in ipairs({ "left", "left", "left", "left", "up", "down", "right", "right", "right", "up", "down" }) do
            w:joyDir(d); frame()
            if not (stop(w, w.focusId) and (w.focusId == "field:band" or stop(w, w.focusId).band)) then out = w.focusId end
        end
        check(q[2] .. ": the D-pad stays in the band", out == false, out)
        -- with the mouse, nothing new
        pad = false
        open(q[1])
        check(q[2] .. ": with the mouse the caret, and Return on its button as before", w.field:isFocused() and w.focusId == "confirm:yes" and not up(w.field), w.focusId)
        pad = true
    end
    open("save")
    check("New profile, nothing typed: the hand is on the field, not on the list", w.focusId == "field:band" and stop(w, "confirm:yes").disabled == true, w.focusId)
    w:joyA(); kbAway(); w:setConfirm(false)
    check("and back where it was once the question is shut", w.focusId == "mrow:3", w.focusId)
    -- a copy's name that is taken already: its button waits for another
    taken["UI_ZeD_Mods_CopyName"] = true
    open("dup")
    w.page = "profiles"; frame()
    check("Duplicate, its name taken: the hand is on the name, not on No mods", stop(w, "confirm:yes").disabled == true and w.focusId == "field:band", w.focusId)
    w:joyA(); frame()
    check("Duplicate, its name taken: A brings the pad keyboard", up(w.field) and not turned, turned and "loaded profile " .. turned)
    kbAway()
    taken["UI_ZeD_Mods_CopyName"] = nil
    -- a question opened with the mouse, the controller taken up in it (MM.joyFocus: the hand is nowhere)
    for _, m in ipairs({ "save", "paste", "rename", "dup", "fnew", "frename", "snew", "srename" }) do
        pad = false
        open(m)
        w.focusId = nil; pad = true
        frame()
        w:joyA(); frame()
        check("the controller taken up in a question opened with the mouse, " .. m .. ": A brings the pad keyboard", up(w.field) and not turned, turned and "a mod of the list turned on or off")
        kbAway()
    end
    open("rename")
    frame(); frame()
    check("a button that can be pressed keeps the hand", w.focusId == "confirm:yes" and not stop(w, "confirm:yes").disabled, w.focusId)
    open("save")
    w:joyDir("right"); frame()
    check("and so does Cancel", w.focusId == "confirm:no", w.focusId)
end

-- ---------------------------------------------------------------------------
-- 3b. Load game, Join, Documents, Traits: a question open over a list keeps the hand (they all use the window's own D-pad)
-- ---------------------------------------------------------------------------
do
    local w = window(W.ZeD_MMWindow, { confirm = "delete", focusId = "confirm:no" })
    for i = 1, 6 do w._specs[i] = { id = "save:" .. i, listRow = true, x = 10, y = 40 * i, w = 400, h = 36, row = i, fn = noop } end
    w._specs[7] = { id = "confirm:no", band = true, x = 700, y = 660, w = 100, h = 26, row = 9, fn = noop }
    w._specs[8] = { id = "confirm:yes", band = true, x = 820, y = 660, w = 100, h = 26, row = 9, fn = noop }
    for _, d in ipairs({ "left", "up", "down", "left" }) do
        w:joyDir(d)
        check("a question over a list, " .. d .. " from Cancel: the hand stays", w.focusId == "confirm:no" and not w._edge, w.focusId)
    end
    w:joyDir("right"); check("... Right goes to the other answer", w.focusId == "confirm:yes", w.focusId)
    w:joyDir("right"); check("... and no further", w.focusId == "confirm:yes" and not w._edge, w.focusId)
    w:joyDir("left"); check("... and back", w.focusId == "confirm:no", w.focusId)
    -- (C2) Rename: its field is one of the question's own stops, and holds the hand as they do
    w.confirm = "rename"
    w._specs[9] = { id = "field:rename", listRow = true, noDraw = true, x = 300, y = 660, w = 380, h = 24, row = 9, fn = noop }
    w:joyDir("left"); check("Rename: Left from Cancel goes to the name", w.focusId == "field:rename", w.focusId)
    for _, d in ipairs({ "left", "up", "down" }) do
        w.focusId = "field:rename"
        w:joyDir(d)
        check("... " .. d .. " from the name: never the list behind", (w.focusId == "field:rename" or w.focusId == "confirm:no") and not w._edge, w.focusId)
    end
    w.focusId = "field:rename"
    w:joyDir("right"); check("... Right goes back to Cancel", w.focusId == "confirm:no", w.focusId)
    w._specs[9] = nil
    w.confirm = false
    w:joyDir("left"); check("no question: Left goes to the list as before", string.find(w.focusId, "^save:") ~= nil, w.focusId)
end

-- ---------------------------------------------------------------------------
-- 3c. (QA's F7, Dec 24 2026) a window with the controller's hand on nothing: just opened, or the controller taken up with it
-- open. The real last draw (drawStripAndButtons) of every window over stops as the windows make them
-- ---------------------------------------------------------------------------
do
    local SAVES = "ZeD_MainMenuSaves.lua"
    W.MM.bandHits = noop
    local marked
    W.MM.drawBtn = function(_, b, _, on) if on then marked = b.id end end
    local land = read(SAVES):find("local ASK_STOPS = ", 1, true) and (cut(SAVES, "local ASK_STOPS = ", "}\n") .. cut(SAVES, "local function landHand(")) or ""
    run("local MM = MM\n" .. land .. cut(SAVES, "local function drawStripAndButtons("), "LAST = drawStripAndButtons")
    local function draw(w) marked = nil; W.LAST(w); return w.focusId end
    -- stops: a list of n rows (row 1 and on, as Mods and Load game make them), pane buttons, the band's
    local function rows(w, id, n, scroll, more)
        w._list, w.scroll = { x = 10, y = 60, w = 500, h = 400 }, scroll or 0
        for i = 1, n do
            local s = { id = id .. i, listRow = true, row = i, col = 1, key = "k" .. i, ry = (i - 1) * 40, rh = 40, fn = noop }
            for k, v in pairs(more or {}) do s[k] = v end
            w._specs[#w._specs + 1] = s
        end
        return w
    end
    local function btn(w, id, row, col, band, off)
        w._specs[#w._specs + 1] = { id = id, row = row, col = col, x = 520 + col * 90, y = band and 660 or 100 + row, w = 80, h = 26, band = band, disabled = off, fn = noop }
        return w
    end
    local function new(more) return window(W.ZeD_MMWindow, more) end
    -- Options, Looks, Sandbox, Host: the band's buttons come first in no window, the first control of the page does
    local w = btn(btn(btn(new(), "back", 1000, 1, true), "tab", 1, 2), "tab0", 1, 1)
    check("a page of buttons: the first control is marked on the first frame", draw(w) == "tab0" and marked == "tab0", w.focusId)
    -- ... and the first press goes from it, not past an unseen one
    w:joyDir("right")
    check("... and the first press moves on from it", w.focusId == "tab", w.focusId)
    check("... a hand already somewhere stays", draw(w) == "tab" and marked == "tab", w.focusId)
    w.focusId = "gone"
    check("... an id of the window's own is never thrown elsewhere", draw(w) == "gone", w.focusId)
    -- a list with its picked row: Load game's A plays the picked save, so the hand is on that one
    w = btn(rows(new({ sel = "k3" }), "save:", 6), "back", 1000, 1, true)
    check("a list: the hand starts on the picked row", draw(w) == "save:3", w.focusId)
    w = btn(rows(new(), "mail:", 6), "back", 1000, 1, true)
    check("a list with nothing picked: its first row", draw(w) == "mail:1", w.focusId)
    w = btn(rows(new({ sel = "k3" }), "save:", 30, 600), "back", 1000, 1, true)
    check("a list whose picked row is scrolled away: not another row, which A would not play", draw(w) == "back", w.focusId)
    w = btn(rows(new(), "m", 30, 200), "back", 1000, 1, true)
    check("a list scrolled down, nothing picked: a row in sight", draw(w) == "m6", w.focusId)
    -- New Game's icons and Spawn's regions (rows with their own place, no list of the window's)
    w = new({ sel = 2 })
    for i = 1, 4 do w._specs[i] = { id = "mode:" .. i, listRow = true, index = i, row = i, col = 1, x = 10, y = 60 * i, w = 80, h = 60, fn = noop } end
    check("New Game: the hand starts on the picked icon", draw(w) == "mode:2", w.focusId)
    -- a list that fills after the window shows (the game reads the mods, Steam answers): the hand waits for its rows
    w = btn(btn(new({ sel = "k2" }), "back", 1000, 1, true), "get", 90, 1)
    check("a list still empty: a control is marked meanwhile", draw(w) == "get", w.focusId)
    check("... and stays while nothing comes", draw(w) == "get", w.focusId)
    rows(w, "mrow:", 5)
    check("... then the hand goes to the list as its rows come in", draw(w) == "mrow:2", w.focusId)
    w:joyDir("down")
    check("... once", draw(w) == "mrow:3", w.focusId)
    w = btn(btn(new(), "back", 1000, 1, true), "get", 90, 1)
    draw(w); w._handWaits = nil      -- (MM.joyDir and MM.joyDown: a press on the controller)
    rows(w, "mrow:", 5)
    check("... not after a press", draw(w) == "get", w.focusId)
    w = btn(btn(new(), "back", 1000, 1, true), "get", 90, 1)
    draw(w); w.focusId = "back"
    rows(w, "mrow:", 5)
    check("... nor after the hand moved", draw(w) == "back", w.focusId)
    -- the press itself, MM.joyDir and MM.joyDown
    do
        local MAIN = "ZeD_MainMenu.lua"
        w = btn(btn(new(), "back", 1000, 1, true), "get", 90, 1)
        W.MM.window, W.MM.poweringOn, W.MM.deskOn = function() return w end, noop, noop
        W.Joypad = setmetatable({}, { __index = function(_, k) return k end })
        run(cut(MAIN, "function MM.joyDown("), cut(MAIN, "function MM.joyDir("))
        draw(w); W.MM.joyDir(menu, "up"); w.focusId = "get"
        rows(w, "mrow:", 5)
        check("... a real press on the D-pad ends the wait", draw(w) == "get", w.focusId)
        w = btn(btn(new(), "back", 1000, 1, true), "get", 90, 1)
        draw(w); W.MM.joyDown(menu, "AButton")
        rows(w, "mrow:", 5)
        check("... and so does A", draw(w) == "get", w.focusId)
    end
    -- a question in the band, over a list: never a row, never the answer that loses something
    local function ask(ids, field)
        w = rows(new({ sel = "k3", confirm = "q" }), "save:", 6)
        for i, id in ipairs(ids) do btn(w, id, 1000, i, true) end
        if field then w._specs[#w._specs + 1] = { id = field, noDraw = true, listRow = true, row = 1000, col = 0, x = 20, y = 660, w = 300, h = 24, fn = noop } end
        return draw(w)
    end
    check("a question to delete: Cancel", ask({ "confirm:no", "confirm:yes" }) == "confirm:no", w.focusId)
    check("Notepad's unsaved note (Discard, Cancel, Save): Cancel, not Discard", ask({ "confirm:discard", "confirm:no", "confirm:yes" }) == "confirm:no", w.focusId)
    check("Workshop's Leave (Cancel, Discard, Save): Cancel, not Discard", ask({ "confirm:cancel", "confirm:no", "confirm:yes" }) == "confirm:cancel", w.focusId)
    check("Mods' Turn off (its Cancel is keep)", ask({ "confirm:keep", "confirm:one", "confirm:all" }) == "confirm:keep", w.focusId)
    check("a name asked for: its field", ask({ "confirm:no", "confirm:yes" }, "field:band") == "field:band", w.focusId)
    check("Load game's Rename: its field", ask({ "confirm:no", "confirm:yes" }, "field:rename") == "field:rename", w.focusId)
    check("a question with one answer: that one", ask({ "confirm:ok" }) == "confirm:ok", w.focusId)
    -- the hand left alone
    pad = false
    w = btn(new(), "back", 1000, 1, true)
    check("with the mouse alone nothing is marked", draw(w) == nil and marked == nil, w.focusId)
    pad = true
    w = btn(new(), "back", 1000, 1, true, true)
    check("every control gray: nothing to mark, and no error", draw(w) == nil, w.focusId)
    w = btn(new({ _colFocus = {} }), "back", 1000, 1, true)
    check("Traits, whose panes hold the hand: left to it", draw(w) == nil, w.focusId)
end

-- ---------------------------------------------------------------------------
-- 4. a page's text: the description editor's blocks
-- ---------------------------------------------------------------------------
do
    local D = "ZeD_MainMenuDescEdit.lua"
    W.BB = { lines = function(t) local o = {}; for l in (t .. "\n"):gmatch("([^\n]*)\n") do o[#o + 1] = l end return o end, drawBlock = function() return 40 end }
    W.ZeD_MMDescEdit = setmetatable({}, { __index = W.ZeD_MMWindow })
    local function fns(...) local t = {}; for i, n in ipairs({ ... }) do t[i] = cut(D, "function ZeD_MMDescEdit:" .. n .. "(") end return table.concat(t, "\n") end
    run("local CARD_PAD, CARD_GAP, HEAD_H = 8, 8, 28\nlocal KIND_LABEL, HOW, INLINE = {}, {}, { text = true }", cut(D, "local function copyBlocks("),
        fns("loadEdit", "snapshot", "typed", "select", "wrapAtCursor", "headBtn", "bodyH", "drawCanvas"))
    local w
    local H = 350
    -- a frame: the box's words into its block, the canvas, then the keyboard over it
    local function frame()
        w._specs, w._hits = {}, {}
        local cur = w.blocks[w.sel or 0]
        if cur and w.edit:getText() ~= cur.text then w:typed() end
        w:drawCanvas(10, 10, 300, H)
        kbFrame()
    end
    local function open(scroll)
        w = window(W.ZeD_MMDescEdit, { edit = field(), blocks = {}, sel = 1, cscroll = 0, undo = {}, redo = {} })
        for i = 1, 8 do w.blocks[i] = { kind = "text", text = "block " .. i } end
        w:loadEdit(); frame()
        w.cscroll = scroll or 0
        frame()
    end
    open()
    -- (the last card with its head in view and its field out of it)
    local last
    for i = 1, 8 do local s = stop(w, "card:" .. i); if s.y + s.h <= 10 + H and s.y + 84 > 10 + H then last = i end end
    check("a card with its head in view and its words under the canvas' foot", last == 4, last)
    for _, i in ipairs({ 1, 2, 4 }) do
        open()
        w.focusId = "card:" .. i
        w:joyA(); frame()
        check("a page's block " .. i .. ": A brings the pad keyboard on its words", up(w.edit) and w.sel == i and w.edit:getText() == "block " .. i, tostring(w.sel))
        local text = "block " .. i
        for _ = 1, 40 do
            if up(w.edit) then text = text .. " more"; w.edit:setText(text); frame() end
        end
        check("a page's block " .. i .. ": it stays while the words grow over lines", up(w.edit) and w.blocks[i].text == text and #text > 200, #w.blocks[i].text .. " letters in")
        kbAway(); frame()
        check("a page's block " .. i .. ": shut, the hand is on its card", w.focusId == "card:" .. i and jd.focus == menu)
    end
    open()
    w.focusId = "card:2"; w:joyA(); frame(); kbAway(); frame()
    w.edit:setCursorPos(2)
    stop(w, "mk:2:5").fn(); frame()
    check("a page's Bold: the keyboard, the caret between the marks", up(w.edit) and w.blocks[2].text == "bl[b][/b]ock 2" and w.edit.caret == 5, w.blocks[2].text .. " " .. w.edit.caret)
    kbAway()
    -- with the mouse: the words' own growing only, and only downward
    pad = false
    open(20)
    local at = w.cscroll
    w.edit:setText("block 1!"); frame()
    check("with the mouse a letter moves nothing", w.cscroll == at and at > 0, w.cscroll)
    open()
    w:select(3); frame()
    for n = 1, 40 do w.edit:setText("block 3" .. string.rep(" more", n)); frame() end
    check("with the mouse too the field stays while the words grow", w.edit.shown and w.blocks[3].text == w.edit:getText())
    pad = true
end

-- ---------------------------------------------------------------------------
-- 5. no controller stop of a menu window that only puts the caret in a field
-- ---------------------------------------------------------------------------
do
    local n, bad = 0, {}
    for _, name in ipairs({ "Docs", "Host", "Join", "JoinMore", "Looks", "Mail", "Memoriam", "Mods", "ModsFiles", "ModsFolders", "ModsOrder", "ModsPanes", "ModsSeps", "Notes", "Options",
                            "Players", "Sandbox", "Saves", "Server", "Spawn", "Traits", "Workshop", "DescEdit" }) do
        local s = read("ZeD_MainMenu" .. name .. ".lua")
        for spec in s:gmatch("_specs%[#[%w_%.]+ %+ 1%] = (%b{})") do
            n = n + 1
            if spec:find(":focus()", 1, true) then bad[#bad + 1] = name .. " " .. (spec:match("id = ([^,]+),") or "?") end
        end
    end
    check("no stop only focuses a field", n > 40 and #bad == 0, n .. " stops; " .. table.concat(bad, ", "))
end

print("menu_pad_fields_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
