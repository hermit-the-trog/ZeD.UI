-- ZeD-UI/42/media/lua/client/ZeD/ZeD_MainMenuOptions.lua
-- ============================================================================
-- OPTIONS. Client-side; the Options window organism (ZeD_MMOptions). The
-- Sandbox settings window (with Sandbox in game and the server settings
-- editor on top of it) and the character's Looks window derive from it, the
-- Mods window borrows its row controls, and ZeD_MainMenuOptionsSub.lua adds
-- two pages to it.
--
-- A ZeD window in place of vanilla's Options: on the desk's monitor at the
-- main menu, centred over the dimmed world in game (from the pause window).
-- Vanilla's MainOptions stays the engine. Its pages and controls are built as
-- always (hidden); this window READS them, every frame, and draws each option
-- with ZeD parts, and a change is made on vanilla's control exactly as a click
-- would (the combo's onChange, the tick box's changeOptionMethod, setVolume,
-- setCurrentValue, a colour button's backgroundColor + gameOptions:onChange).
-- APPLY runs vanilla's MainOptions:apply (there is no Accept: Apply keeps the
-- window open), so every rule stays vanilla's:
-- what applies live, restart-required options, the screen-settings revert,
-- Lua resets, mod options (PZAPI.ModOptions) saved to ModOptions.ini.
--
-- Rows are discovered, not listed: each page's controls are paired with the
-- label on their row, section titles become headers. Mod options and any
-- future vanilla option show up by themselves.
--
-- What it adds over vanilla:
--   * one Find field across every page
--   * a dot on every option changed since the window opened (or the last Apply)
--   * the option under the pointer (or the controller) explained in a panel
--     at the bottom (vanilla's tooltips)
--   * Back with changes asks in the band at the foot: Keep editing, Discard changes or Apply (KISS #33)
--     (and a discard really reverts key bindings; vanilla keeps them for the next Apply)
--   * the 20-second "keep these screen settings?" and "restart to apply"
--     are band states, not pop-ups
--   * binding a key happens in the band: press the key (or a mouse button),
--     No key / Default / Cancel; a key already in use asks there too
--   * LB / RB walk the pages; left / right change a value in place
--   * ZeD setup draws ZeD's own options as radio buttons, colour wells, a stepped slider,
--     checkboxes and pop-up menus, in groups, with a Defaults button
-- ============================================================================

require "ZeD/ZeD_GameCall"
require "ZeD/ZeD_MainMenu"
require "ZeD/ZeD_MainMenuSaves"
require "ZeD/ZeD_MainMenuOptionGroups"
require "ZeD/ZeD_ModOrder"
require "OptionScreens/MainOptions"

local MM = ZeD.MainMenu
local U  = MM.U
local UI = MM.ui

-- design units
local PAGES_W, PAGE_ROW_H = 210, 30
local ROW_H, HEAD_H, HELP_H = 32, 20, 54
local LABEL_SHARE = 0.44
local COMBO_W, SWATCH_W = 280, 48
local INGAME_W, INGAME_H = 1000, 700

local function ms() return MainScreen and MainScreen.instance end
local function mo() local m = ms(); return m and m.mainOptions end

-- vanilla's 84-colour palette (ISColorPicker: three base-6 digits per colour)
local PALETTE = { 555, 303, 304, 403, 503, 314, 315, 505, 414, 523, 524, 525, 535, 545,
                  444, 300, 400, 310, 500, 311, 501, 510, 422, 521, 433, 532, 533, 544,
                  333, 420, 330, 430, 431, 530, 341, 442, 443, 543, 451, 550, 553, 554,
                  222, 20, 121, 30, 132, 230, 141, 142, 50, 52, 243, 250, 343, 353,
                  111, 33, 35, 134, 43, 233, 44, 144, 145, 53, 55, 154, 254, 455,
                  0, 2, 3, 4, 5, 103, 113, 125, 224, 225, 325, 235, 345, 445 }
local function paletteColor(code)
    return { r = math.floor(code / 100) / 5, g = math.fmod(math.floor(code / 10), 10) / 5, b = math.fmod(code, 10) / 5 }
end

-- a vanilla page's title in sentence case: "DISPLAY & PERFORMANCE" -> "Display & performance"
local function titleCase(s)
    return ZeD.textCase(tostring(s or ""))
end

-- ============================================================================
-- READING VANILLA'S PAGES
-- ============================================================================
local CONTROL = { ISComboBox = "combo", ISTickBox = "tick", ISVolumeControl = "volume", ISMegaVolumeControl = "volume",
                  ISSliderPanel = "slider", ISButton = "button", ISTextEntryBox = "text", ISRichTextPanel = "desc" }
local SPECIAL = { ISControllerBindingsEditorPanel = true, ISControllerTestPanel = true }
local SKIP = { HorizontalLine = true, ISVolumeIndicator = true, ISScrollBar = true }

local function childList(el)
    local t = {}
    local ch = el.getChildren and el:getChildren() or nil
    if ch then for _, c in pairs(ch) do t[#t + 1] = c end end
    return t
end

local function labelText(l)
    local t = l.translation or l.name
    if t == nil and l.getName then t = l:getName() end
    return tostring(t or "")
end

-- every label and control under a page, with absolute positions
local function collect(el, out, depth)
    if depth > 8 then return end
    local kids = childList(el)
    local hasSlider = false
    for _, c in ipairs(kids) do if c.Type == "ISSliderPanel" then hasSlider = true end end
    for _, c in ipairs(kids) do
        local ty = c.Type
        local ok, ax, ay = pcall(function() return c:getAbsoluteX(), c:getAbsoluteY() end)
        if ok then
            if SPECIAL[ty] then
                out.controls[#out.controls + 1] = { kind = "special", el = c, x = ax, y = ay, w = c.width, h = c.height }
            elseif SKIP[ty] then
                -- nothing
            elseif ty == "ISLabel" then
                if not hasSlider then   -- a slider's value label sits beside it; it is not a row label
                    out.labels[#out.labels + 1] = { el = c, x = ax, y = ay, w = c.width or 0, h = c.height or 0, text = labelText(c),
                                                     medium = (c.font == UIFont.Medium) }
                end
            elseif CONTROL[ty] then
                out.controls[#out.controls + 1] = { kind = CONTROL[ty], el = c, x = ax, y = ay, w = c.width, h = c.height }
            else
                collect(c, out, depth + 1)
            end
        end
    end
end

-- the controller page's deadzone stepper (vanilla: a "Deadzone" label over a "-" button, a
-- value label and a "+" button). GameOptionControllerTab only builds the panels, so it is
-- found through a collected button's target.
local function stepperOwner(controls)
    for _, c in ipairs(controls) do
        local t = c.el and c.el.target
        if type(t) == "table" and t.btnJoypadSensitivityM and t.btnJoypadSensitivityP and t.labelJoypadSensitivity then return t end
    end
    return nil
end

--- The rows of a page: headers, options (control + its label), descriptions.
function MM.optionRows(page)
    local o = mo()
    if not (o and page and page.view) then return {} end
    local bucket = { labels = {}, controls = {} }
    collect(page.view, bucket, 0)
    -- the deadzone's three parts and its label become one stepper row
    local st = stepperOwner(bucket.controls)
    local stepper = nil
    if st then
        local dzText = getText("UI_optionscreen_gamepad_deadzone")
        local keep = {}
        for _, c in ipairs(bucket.controls) do
            if c.el ~= st.btnJoypadSensitivityM and c.el ~= st.btnJoypadSensitivityP then keep[#keep + 1] = c end
        end
        bucket.controls = keep
        local keepL = {}
        for _, l in ipairs(bucket.labels) do
            if l.el == st.labelJoypadSensitivity then -- the value: drawn in the row
            elseif l.text == dzText and not stepper then
                stepper = { kind = "stepper", label = l.text, owner = st, minus = st.btnJoypadSensitivityM, plus = st.btnJoypadSensitivityP,
                            value = st.labelJoypadSensitivity, y = l.y, x = l.x }
            else keepL[#keepL + 1] = l end
        end
        bucket.labels = keepL
    end
    local optOf = {}
    for _, opt in ipairs(o.gameOptions.options or {}) do if opt.control then optOf[opt.control] = opt end end
    local keyOf = {}
    for _, e in ipairs(MainOptions.keyText or {}) do if not e.value and e.btn then keyOf[e.btn] = e end end
    local used = {}
    local rows = {}
    -- (beast W39) the labels filed by height in bands of LBAND px, so each control looks only at the labels near
    -- its own row, not at every label on the page. The rule is the one it always was: a label on the same row
    -- (its middle within tol of the control's), ending left of the control, the right-most one wins; on a tie
    -- the label that came first (i, its place in the list) wins, as when every label was walked in order.
    local LBAND = 16
    local bands = {}
    for i, l in ipairs(bucket.labels) do
        if not l.medium then
            l.i, l.mid, l.right = i, l.y + l.h / 2, l.x + l.w
            local b = math.floor(l.mid / LBAND)
            local t = bands[b]
            if not t then t = {}; bands[b] = t end
            t[#t + 1] = l
        end
    end
    for _, c in ipairs(bucket.controls) do
        local best, bestRight = nil, -1e9
        local ch = c.h
        if ch > 40 then ch = 40 end                  -- min(c.h, 40), once per control
        local cmid = c.y + ch / 2
        local tol = ch / 2
        if tol < 8 then tol = 8 end                  -- max(8, ...), once per control
        local maxRight = c.x + 6
        for b = math.floor((cmid - tol) / LBAND), math.floor((cmid + tol) / LBAND) do
            local t = bands[b]
            if t then
                for _, l in ipairs(t) do
                    if not used[l] then
                        local d = l.mid - cmid
                        if d < 0 then d = -d end
                        local right = l.right
                        if d <= tol and right <= maxRight and (right > bestRight or (best and right == bestRight and l.i < best.i)) then
                            best, bestRight = l, right
                        end
                    end
                end
            end
        end
        if best then used[best] = true end
        local r = { kind = c.kind, control = c.el, label = best and best.text or "", y = c.y, x = c.x, opt = optOf[c.el] }
        -- a lone tick box that carries its own words (vanilla's toggles): the words become
        -- the row's name, so it reads like every other row
        if c.kind == "tick" and not best and c.el.options and #c.el.options == 1 and tostring(c.el.options[1] or "") ~= "" then
            r.label = tostring(c.el.options[1])
            r.tickNoText = true
        end
        if c.kind == "button" then
            local e = keyOf[c.el]
            if e then r.kind = "key"; r.entry = e
            elseif c.el.backgroundColor and (c.el.title == "" or c.el.title == nil) and optOf[c.el] then r.kind = "color"
            elseif (c.el.title == "" or c.el.title == nil) and c.el.colorPicker then r.kind = "color" end
        end
        if c.kind == "desc" then r.text = UI.plain(c.el.text or "") end
        if c.kind == "special" then r.label = ZeD.tr((c.el.Type == "ISControllerTestPanel") and "UI_ZeD_Options_ControllerTest" or "UI_ZeD_Options_ButtonMap") end
        if not (c.kind == "desc" and (r.text == nil or r.text == "")) then rows[#rows + 1] = r end
    end
    for _, l in ipairs(bucket.labels) do
        if not used[l] and l.text ~= "" then
            -- (el: the label itself, so a mod's support can tell whose section a row is in: ModSupport/BetterModExperience.lua)
            rows[#rows + 1] = { kind = l.medium and "header" or "note", text = l.text, y = l.y, x = l.x, el = l.el }
        end
    end
    if stepper then rows[#rows + 1] = stepper end
    -- (the merge sort of ZeD_ModOrder: the rows come nearly in order, where the game's table.sort is slowest. With many
    -- mods' settings on the Mods page Options took long to open. Dec 23 2026)
    local sort = ZeD.ModOrder and ZeD.ModOrder.sort or table.sort
    sort(rows, function(a, b) if math.abs(a.y - b.y) > 2 then return a.y < b.y end; return a.x < b.x end)
    -- the controller page's two special panels become one row
    local out, sawSpecial = {}, false
    for _, r in ipairs(rows) do
        if r.kind == "special" then
            if not sawSpecial then out[#out + 1] = { kind = "special", label = ZeD.tr("UI_ZeD_Options_ButtonMapAndTest") }; sawSpecial = true end
        else
            out[#out + 1] = r
        end
    end
    return out
end

--- A cheap mark of what a vanilla page holds (beast W39): the page itself, how many elements are under it, the key
--- list's length and ZeD's language generation. The cached rows are built again only when it changes (or the window
--- opens, applies or discards), not every two seconds.
local function countKids(el, depth)
    if depth > 8 then return 0 end
    local n = 0
    local ch = el and el.getChildren and el:getChildren() or nil
    if ch then for _, c in pairs(ch) do n = n + 1 + countKids(c, depth + 1) end end
    return n
end
function MM.optionPageSig(view)
    local n = 0
    pcall(function() n = countKids(view, 0) end)
    return tostring(view) .. "|" .. n .. "|" .. #(MainOptions and MainOptions.keyText or {}) .. "|" .. tostring(ZeD._trGen)
end

--- The key bindings page: vanilla's own list (MainOptions.keyText), its toggles first.
function MM.keyRows(page)
    local rows = {}
    local o = mo()
    local toggles = {}
    -- (beast W39) the toggles are vanilla's keyTickBoxes: read straight from that list, with no pairing walk. They sit
    -- on rows of their own with no label to their left, so each is the row optionRows made for it, its own words
    -- as the name (tickNoText). Without the list, the full reading as before.
    local boxes = o and o.keyTickBoxes
    if page and boxes and #boxes > 0 then
        local optOf = {}
        for _, opt in ipairs(o.gameOptions and o.gameOptions.options or {}) do if opt.control then optOf[opt.control] = opt end end
        for _, el in ipairs(boxes) do
            local ok, ax, ay = pcall(function() return el:getAbsoluteX(), el:getAbsoluteY() end)
            if ok then
                local r = { kind = "tick", control = el, label = "", y = ay, x = ax, opt = optOf[el] }
                if el.options and #el.options == 1 and tostring(el.options[1] or "") ~= "" then
                    r.label = tostring(el.options[1])
                    r.tickNoText = true
                end
                toggles[#toggles + 1] = r
            end
        end
        -- top to bottom, then left to right, as optionRows sorts (a handful of rows: a plain insertion sort)
        for i = 2, #toggles do
            local r, j = toggles[i], i - 1
            while j >= 1 and (toggles[j].y - r.y > 2 or (math.abs(toggles[j].y - r.y) <= 2 and toggles[j].x > r.x)) do
                toggles[j + 1] = toggles[j]; j = j - 1
            end
            toggles[j + 1] = r
        end
    else
        local generic = page and MM.optionRows(page) or {}
        for _, r in ipairs(generic) do if r.kind == "tick" then toggles[#toggles + 1] = r end end
    end
    if #toggles > 0 then
        rows[#rows + 1] = { kind = "header", text = ZeD.tr("UI_ZeD_Options_Toggles"), id = "toggles" }   -- (id: ZeD_MainMenuOptionGroups finds this header by it)
        for _, r in ipairs(toggles) do rows[#rows + 1] = r end
    end
    for _, e in ipairs(MainOptions.keyText or {}) do
        if e.value then
            local name = tostring(e.value):gsub("^%[", ""):gsub("%]$", "")
            rows[#rows + 1] = { kind = "header", text = getTextOrNull("UI_optionscreen_binding_" .. name) or name }
        elseif not e.isModBind and e.txt then
            rows[#rows + 1] = { kind = "key", entry = e, label = labelText(e.txt) }
        end
    end
    return rows
end

-- ============================================================================
-- VALUES: read, change (as vanilla's own control would), compare
-- ============================================================================
local function comboText(c, i)
    local ok, t = pcall(function() return c:getOptionText(i) end)
    t = ok and tostring(t or "") or ""
    -- the language list: ZeD's machine-drafted languages carry a mark, drawn only (the game picks a language by its
    -- option text, so the option itself stays as the game wrote it)
    if t ~= "" and ZeD.isMachineLangText and ZeD.isMachineLangText(t) then t = t .. " " .. ZeD.tr("UI_ZeD_Options_MachineTranslation") end
    return t
end

-- UI scale's steps above what fits this screen (ZeD.Scale.fitCap): dimmed, and no pick takes them
local function stepOff(c, i)
    local S = ZeD.Settings
    return (S and S.scaleStepOff and S.scaleStepOff(c, i)) or false
end

-- the next step from i in direction dir that is not off (the retired 0.5x sits right after Auto),
-- wrapping round when wrap is set; nil when none is
local function nextOn(c, i, dir, wrap)
    local n = #(c.options or {})
    for _ = 1, n do
        i = i + dir
        -- (wrapping down from the first step: Kahlua's % keeps a negative dividend's sign, so it is floored by hand)
        if wrap then i = ((i - 1) % n + n) % n + 1 elseif i < 1 or i > n then return nil end
        if not stepOff(c, i) then return i end
    end
    return nil
end

local function setCombo(c, i)
    if c.disabled or stepOff(c, i) then return end
    c.selected = i
    if c.onChange then c.onChange(c.target, c, c.onChangeArgs and c.onChangeArgs[1], c.onChangeArgs and c.onChangeArgs[2]) end
end

local function tickDisabled(c, i)
    if c.enable == false then return true end
    local name = c.optionsIndex and c.optionsIndex[i]
    return name ~= nil and c.disabledOptions and c.disabledOptions[name] and true or false
end

local function setTick(c, i, v)
    if tickDisabled(c, i) then return end
    c.selected[i] = v
    -- NG34 (Nov 27 2026): B42's ISTickBox keeps its args in changeOptionArgs[1] and [2] (ISTickBox.lua:47, 317);
    -- older builds kept changeOptionArg1 and 2. Read both, so the game's handler gets its option name either way.
    local a = c.changeOptionArgs
    local a1, a2 = c.changeOptionArg1, c.changeOptionArg2
    if type(a) == "table" then
        if a[1] ~= nil then a1 = a[1] end
        if a[2] ~= nil then a2 = a[2] end
    end
    if c.changeOptionMethod then c.changeOptionMethod(c.changeOptionTarget, i, v, a1, a2, c) end
end

local function volumeMax(c) return (c.Type == "ISMegaVolumeControl") and 11 or 10 end

local function keyLabel(e)
    if not e then return "" end
    local ok, s = pcall(function() return MainOptions.getKeyPrefix(e) .. getKeyName(e.keyCode or 0) end)
    return ok and s or tostring(e.keyCode)
end

-- a short signature of a row's value (the "changed" dot compares these)
local function sig(r)
    local c = r.control
    if c and c.zedSig then return c.zedSig()   -- (a row over one option per base theme: every pick, ZeD_MainMenuOptionGroups)
    elseif r.kind == "combo" then return tostring(c.selected)
    elseif r.kind == "tick" then
        local t = {}
        for i = 1, #(c.options or {}) do t[#t + 1] = c.selected[i] and "1" or "0" end
        return table.concat(t)
    elseif r.kind == "volume" then return tostring(c.volume)
    elseif r.kind == "slider" then return tostring(c.currentValue)
    elseif r.kind == "color" then local b = c.backgroundColor or {}; return string.format("%.3f%.3f%.3f", b.r or 0, b.g or 0, b.b or 0)
    elseif r.kind == "key" then local e = r.entry; return tostring(e.keyCode) .. tostring(e.shift) .. tostring(e.ctrl) .. tostring(e.alt)
    elseif r.kind == "text" then return tostring(c:getText())
    end
    return nil
end

local function rowKey(r)
    if r.kind == "key" then
        -- (Dec 22 2026: two mods can give a key the same name, so a mod's key goes by its own entry: the table itself.
        -- The game's tostring writes a table's contents out, so its words changed with the key and the change was not
        -- seen: Back put the key back without a question. QA)
        local e = r.entry
        if e.isModBind then return e end
        return "key:" .. tostring(e.txt and e.txt:getName())
    end
    if r.opt then return "opt:" .. tostring(r.opt.name) end
    if r.control then return r.control.ID and ("ctl:" .. tostring(r.control.ID)) or r.control end
    return nil
end

-- a ZeD setup row that works only while another of ZeD's switches is on (ZeD_MainMenuOptionGroups'
-- needs: a row that works only with another switch on): true while that switch's live pick, Apply or not, is Off. Such a row
-- dims, takes no click or press, and the controller passes over it; its pick is kept for when the switch comes on.
local function needsOff(r)
    local id = r.zedNeeds or r.zedNeedsNot   -- (needsNot: the same row, dim while that switch is On)
    if not id then return false end
    -- (Nov 15 2026, add-on hooks: an add-on's row, ZeD.Options.addGroup, names a switch among its own options)
    local zo = PZAPI and PZAPI.ModOptions and PZAPI.ModOptions:getOptions(r.zedOwner or "ZeD_UI")
    local o = zo and zo:getOption(id)
    if not o then return false end
    local el = o.element
    if r.zedNeedsNot then return ((el and el.selected) or o:getValue()) == 2 end
    return ((el and el.selected) or o:getValue() or 2) ~= 2
end

-- the option's help: vanilla's tooltip for it, plain
local function help(r)
    local c = r.control
    local t = nil
    pcall(function()
        if r.kind == "combo" then
            local tt = c.tooltip
            if type(tt) == "table" then t = tt[comboText(c, c.selected)] or tt.defaultTooltip
            elseif type(tt) == "string" then t = tt end
            -- (a merged row's stand-in control has no option tooltips; its help is its zedTipKey, below: QA, Nov 20 2026)
            local ot = c.getOptionTooltip and c:getOptionTooltip(c.selected) or nil
            if ot and ot ~= "" and type(ot) == "string" then t = ot end
        elseif c and c.tooltip and type(c.tooltip) == "string" then
            t = c.tooltip
        end
    end)
    if r.zedTipKey then t = ZeD.tr(r.zedTipKey) end   -- ZeD's own options (ZeD_MainMenuOptionGroups)
    -- (Nov 15 2026, add-on hooks: an add-on's row without a tipKey carries its option's own tooltip, as passed)
    if r.zedTip and not r.zedTipKey then t = r.zedTip end
    if r.kind == "chord" then
        -- what the chord does, in the pad's own names (ZeD_PadGlyphs)
        local PG = ZeD.PadGlyphs
        local b, f = r.chord:match("^(%a+)%+(%w+)$")
        local nb, nf = PG and PG.name(b) or b, PG and PG.name(f) or f
        local path, words = ZeD.QuickChords.get(r.chord)
        if not path then return ZeD.tr("UI_ZeD_Chord_HelpNone", nb, nf) end
        return ZeD.tr("UI_ZeD_Chord_Help", nb, nf, table.concat(words or {}, " \226\128\186 "))
    end
    if r.kind == "key" then t = ZeD.tr("UI_ZeD_Options_HelpKey") end
    if r.kind == "special" then t = ZeD.tr("UI_ZeD_Options_HelpPadMap") end   -- (a page of its own: ZeD_MainMenuOptionsSub.lua)
    if r.kind == "stepper" then t = ZeD.tr("UI_ZeD_Options_HelpDeadzone") end
    t = t and UI.plain(t) or nil
    -- the groups' marks (ZeD_MainMenuOptionGroups): why it does nothing, where it works, where it lives
    -- (r.moot, r.only[2] and r.why are translation keys or plain words: G.text turns them into the player's language)
    if r.moot then return ZeD.tr("UI_ZeD_Options_MootHelp", MM.optionGroups.text(r.moot)) end
    if needsOff(r) then return ZeD.tr(r.zedNeedsWhy) end
    -- vanilla's tooltips often end without a full stop: add one before ZeD's words
    local function join(a, b)
        if not a or a == "" then return b end
        if not a:match("[%.%!%?]%s*$") then a = a .. "." end
        return a .. " " .. b
    end
    if r.only then t = join(t, MM.optionGroups.text(r.only[2])) end
    if r.why then t = join(t, MM.optionGroups.text(r.why)) end
    -- UI scale on a small screen: which steps are off, and why
    if r.labelKey == "UI_ZeD_Settings_UiScale" and ZeD.Settings and ZeD.Settings.scaleTooBigHelp then
        local tb = ZeD.Settings.scaleTooBigHelp()
        if tb then t = join(t, tb) end
    end
    return t
end

-- the line under a row's name: does nothing / only somewhere / where it lives
local function underLine(r)
    if r.moot then return ZeD.tr("UI_ZeD_Options_MootUnder") end
    -- a ZeD screen a mod took (ZeD_StepAside.lua): which mod, while it is handed back
    local taken = r.zedBack and ZeD.StepAside and ZeD.StepAside.underFor(r.zedBack)
    if taken then return taken end
    -- (QA's visual noise audit, Nov 20 2026: the seven screens are one row of check boxes; the first one a mod took names it)
    if r.zedBacks and ZeD.StepAside and ZeD.StepAside.underFor then
        for _, t in ipairs(r.zedBacks) do
            local tk = t[3] and ZeD.StepAside.underFor(t[3])
            if tk then return tk end
        end
    end
    if r.under then return MM.optionGroups.text(r.under) end
    return r.only and MM.optionGroups.text(r.only[1])
end

-- A row's name as drawn (ZeD's own options go through ZeD.tr at draw time, so the test language reaches them)
local function rowLabel(r)
    local label = r.label ~= "" and r.label or ""
    if r.labelKey then label = ZeD.tr(r.labelKey) end
    return label or ""
end

-- The name's lines in its column (room px wide, measured in the active font): nil when it fits on one line, else
-- two lines (a name of forty-odd letters would otherwise be cut short in Large text); past two the second is cut
-- short. The row grows by the second line, as it does for the line under a name.
local function labelLines(r, f2, room)
    if r.kind == "header" or r.kind == "note" or r.kind == "desc" or r.kind == "chord" then return nil end
    local label = rowLabel(r)
    if label == "" or MM.textW(f2, label) <= room then return nil end
    local lines = ZeD.Atoms.wrapText(label, f2, room)
    if #lines < 2 then return nil end
    -- (a table of its own: wrapText's answer is shared and kept, never written into)
    if #lines > 2 then lines = { lines[1], table.concat(lines, " ", 2) } else lines = { lines[1], lines[2] } end
    lines[1] = ZeD.Atoms.truncateText(lines[1], f2, room)   -- (a single word wider than the column)
    lines[2] = ZeD.Atoms.truncateText(lines[2], f2, room)
    return lines
end

-- ============================================================================
-- THE KEY CATCHER: a top-level element that takes the next key or mouse button
-- while a binding is being set (vanilla's ISSetKeybindDialog, without the dialog)
-- ============================================================================
ZeD_MMKeyCatcher = ISPanel:derive("ZeD_MMKeyCatcher")

function ZeD_MMKeyCatcher:new(win)
    local o = ISPanel:new(0, 0, 1, 1)
    setmetatable(o, self)
    self.__index = self
    o.win = win
    o.background = false
    o.keepOnScreen = false
    o.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    o.borderColor = { r = 0, g = 0, b = 0, a = 0 }
    o:setWantKeyEvents(true)
    o:setWantExtraMouseEvents(true)
    return o
end
-- (punch 306a, Ache Dec 9 2026: the middle and side buttons never bound. The game's extra mouse events did not reach
-- this catcher, so it also reads those buttons itself on every frame drawn while it waits, as they go down: buttons
-- 2 to 7, the left and right buttons being the window's own clicks. A button already down when the wait began is
-- taken only once it has come up and gone down again.)
ZeD_MMKeyCatcher.FIRST_BTN, ZeD_MMKeyCatcher.LAST_BTN = 2, 7
function ZeD_MMKeyCatcher:armButtons()
    self._btnWas = {}
    for b = self.FIRST_BTN, self.LAST_BTN do
        local ok, d = pcall(isMouseButtonDown, b)
        self._btnWas[b] = ok and d or false
    end
end
function ZeD_MMKeyCatcher:prerender()
    if not (self.win and self.win.confirm == "key" and self._btnWas) then return end
    for b = self.FIRST_BTN, self.LAST_BTN do
        local ok, d = pcall(isMouseButtonDown, b)
        d = ok and d or false
        if d and not self._btnWas[b] then
            self._btnWas = nil   -- (one button a wait)
            self.win:gotKey(Mouse.BTN_OFFSET + b, false, false, false)
            return
        end
        self._btnWas[b] = d
    end
end
function ZeD_MMKeyCatcher:render() end
function ZeD_MMKeyCatcher:isKeyConsumed(key) return true end
function ZeD_MMKeyCatcher:onKeyRelease(key)
    local shift = Keyboard.isKeyDown(Keyboard.KEY_LSHIFT) or Keyboard.isKeyDown(Keyboard.KEY_RSHIFT)
    local ctrl = Keyboard.isKeyDown(Keyboard.KEY_LCONTROL) or Keyboard.isKeyDown(Keyboard.KEY_RCONTROL)
    local alt = Keyboard.isKeyDown(Keyboard.KEY_LMENU) or Keyboard.isKeyDown(Keyboard.KEY_RMENU)
    if shift and (ctrl or alt) then ctrl, alt = false, false end   -- one modifier, as vanilla
    if ctrl and alt then alt = false end
    -- a modifier on its own is the key itself
    if key == Keyboard.KEY_LSHIFT or key == Keyboard.KEY_RSHIFT then shift = false end
    if key == Keyboard.KEY_LCONTROL or key == Keyboard.KEY_RCONTROL then ctrl = false end
    if key == Keyboard.KEY_LMENU or key == Keyboard.KEY_RMENU then alt = false end
    self.win:gotKey(key, shift, ctrl, alt)
end
function ZeD_MMKeyCatcher:onMouseButtonDown(btn)
    -- a click on the band's own buttons (No key / Default / Cancel) is not a binding
    if self.win:pointerOnStrip() or self.win.confirm ~= "key" then return end
    self._btnWas = nil
    self.win:gotKey(Mouse.BTN_OFFSET + btn, false, false, false)
end

-- ============================================================================
-- ZeD_MMOptions
-- ============================================================================
ZeD_MMOptions = ZeD_MMWindow:derive("ZeD_MMOptions")

-- quick action chords (ZeD_QuickChords): the chord's two buttons, and its action's
-- name with where it lives on the wheels (the drawing and the drop list below use them)
local CHEV = " \226\128\186 "   -- (U+203A, the wheels' crumb)
local function chordParts(chord) return chord:match("^(%a+)%+(%w+)$") end
local function chordAction(chord)
    local Qc = ZeD.QuickChords
    local path, words = Qc.get(chord)
    if not path then return nil, nil end
    local w = words or {}
    local where = {}
    for i = 1, #w - 1 do where[#where + 1] = w[i] end
    return w[#w] or "?", table.concat(where, CHEV)
end

--- The Options window: inGame true for the pause window's own copy, false for the desk's.
function ZeD_MMOptions:new(inGame)
    local o = ZeD_MMWindow.new(self, inGame and "options_ig" or "options")
    o.inGame = inGame and true or false
    o.noResetControl = true
    o.pageIdx = 1
    o.scroll = 0
    o.confirm = false     -- false | "back" | "monitor" | "restart" | "key" | "dup" | "text"
    o.snap = {}
    o.ctx = { hot = nil, press = nil, wasDown = false }   -- in game: its own pointer
    return o
end

-- pop-ups (MM.openPopup) live on the shared context, in game too
function ZeD_MMOptions:pctx() return MM.ctx end

--- Find and the band's text field (the windows built on this one call it for theirs).
function ZeD_MMOptions:createChildren()
    ZeD_Window.createChildren(self)
    self.find = UI.newEntry(self)
    self.find.onTextChange = function() self.scroll = 0 end
    self.find.onCommandEntered = function() self._enterAt = MM.now(); self.find:unfocus() end
    self.field = UI.newEntry(self)
    self.field:setVisible(false)
    self.field.onCommandEntered = function() self._enterAt = MM.now(); self:commitText() end
    self.field.onEscape = function() self:setConfirm(false) end
end

-- the pages vanilla built (tab title + its panel)
function ZeD_MMOptions:vpages()
    local o = mo()
    local t = {}
    local list = o and o.tabs and o.tabs.viewList or {}
    local keyTitle = getText("UI_optionscreen_keybinding")
    for _, v in ipairs(list) do
        t[#t + 1] = { title = titleCase(v.name), raw = v.name, view = v.view, keys = (v.name == keyTitle) }
    end
    return t
end

-- a vanilla page's rows (cached: the pairing walks every control; values are read live anyway). Every two
-- seconds the page's mark (MM.optionPageSig) is checked, and the rows are built again only when it changed (beast W39)
function ZeD_MMOptions:vrowsFor(page)
    if not page then return {} end
    self._cache = self._cache or {}
    local c = self._cache[page.raw]
    local t = MM.now()
    if c and t - c.at < 2000 then return c.rows end
    local sig = MM.optionPageSig(page.view)
    if c and c.sig == sig then c.at = t; return c.rows end
    local rows = page.keys and MM.keyRows(page) or MM.optionRows(page)
    self._cache[page.raw] = { at = t, rows = rows, sig = sig }
    return rows
end
-- every vanilla page's mark in one string (the groups are built again only when one changed) (beast W39)
function ZeD_MMOptions:vpagesSig()
    local t = {}
    for _, p in ipairs(self:vpages()) do t[#t + 1] = MM.optionPageSig(p.view) end
    return table.concat(t, ";")
end

-- The window's pages are the groups (ZeD_MainMenuOptionGroups: ZeD setup,
-- Display, Graphics, Audio, Controls, Gameplay, Interface, Accessibility,
-- Mods), each re-filed from vanilla's pages.
-- Mods is a heading in the list with each mod under it, a page of its own (punch 303, layout 2: the director,
-- Dec 7 2026). No mod with settings: Mods stays one page, as before.
function ZeD_MMOptions:pages()
    local t = {}
    local mods = self:modPages()
    for _, g in ipairs(MM.optionGroups.GROUPS) do
        if g.id == "mods" and mods and #mods > 0 then
            t[#t + 1] = { title = MM.optionGroups.text(g.title), raw = g.id, group = true, heading = true, count = #mods }
            for i, m in ipairs(mods) do
                t[#t + 1] = { title = m.name, raw = "mod:" .. i .. ":" .. tostring(m.name), sub = true, mod = m, count = m.count }
            end
        else
            t[#t + 1] = { title = MM.optionGroups.text(g.title), raw = g.id, group = true, setup = g.setup }
        end
    end
    return t
end

--- The Mods group's rows cut into one page per mod (MM.optionGroups.splitMods), kept with the group cache.
function ZeD_MMOptions:modPages()
    local gc = self:groupCache()
    if gc.modsSplit == nil then gc.modsSplit = MM.optionGroups.splitMods(gc.rows.mods or {}) or false end
    return gc.modsSplit or nil
end

function ZeD_MMOptions:rowsFor(page)
    if not page then return {} end
    if page.heading then return {} end            -- (Mods over its mods: each mod's rows are on its own page)
    if page.sub then self:groupCache(); return page.mod.rows end
    local rows = self:groupCache().rows[page.raw] or {}
    -- the first time ZeD runs, its setup opens by itself with a word on top
    if page.setup and self.firstRun then
        local t = { { kind = "note", text = ZeD.tr("UI_ZeD_Options_FirstRunNote") } }
        for _, r in ipairs(rows) do t[#t + 1] = r end
        return t
    end
    return rows
end

--- The groups' rows (ZeD_MainMenuOptionGroups' build), built again when a page, a state or an add-on changed.
function ZeD_MMOptions:groupCache()
    local now = MM.now()
    local gc = self._groupCache
    -- (Nov 15 2026, add-on hooks: rev goes up each time an add-on adds a group, ZeD.Options.addGroup, so a group
    -- added while the window is open shows at once; with none added it stays 0 and only the two seconds count)
    local rev = (ZeD.Options and ZeD.Options.rev) or 0
    -- (QA's visual noise audit, Nov 20 2026: rows come and go with Style, a showIf switch's pick and debug mode; a change builds again at once)
    local st = MM.optionGroups.stateKey and MM.optionGroups.stateKey() or ""
    -- (beast W39) past two seconds the pages' marks are checked: unchanged, the groups stay as built
    -- (Dec 22 2026: one page's controls are counted a call, not every page's in the one frame each two seconds)
    if gc and now - gc.at >= 2000 and gc.rev == rev and gc.st == st then
        local walk = gc.walk
        if not walk then walk = { pages = self:vpages(), marks = {} }; gc.walk = walk end
        local n = #walk.marks + 1
        if walk.pages[n] then walk.marks[n] = MM.optionPageSig(walk.pages[n].view) end
        if n < #walk.pages then return gc end
        gc.walk = nil
        if gc.sig == table.concat(walk.marks, ";") then gc.at = now end
    end
    if not (gc and now - gc.at < 2000 and gc.rev == rev and gc.st == st) then
        gc = { at = now, rev = rev, st = st, sig = self:vpagesSig(), rows = MM.optionGroups.build(self:vpages(), function(p) return self:vrowsFor(p) end) }
        self._groupCache = gc
    end
    return gc
end

-- how many settings changed since the window opened (ZeD setup's copies not counted twice)
function ZeD_MMOptions:changedCount()
    local n, seen = 0, {}
    -- (Dec 22 2026: with another mod's settings in the list each mod has its own page and ZeD's options are on ZeD
    -- setup only, so its rows count then. They counted 0, and Back dropped a change there without asking)
    local pages, split = self:pages(), false
    for _, p in ipairs(pages) do if p.sub then split = true; break end end
    for _, p in ipairs(pages) do
        if split or not p.setup then
            for _, r in ipairs(self:rowsFor(p)) do
                local k = rowKey(r)
                if k and not seen[k] and self:isChanged(r) then seen[k] = true; n = n + 1 end
            end
        end
    end
    -- (QA OP24, Nov 27 2026: a chord pick or X is a change like any row's; each chord not as it was counts once)
    return n + ((ZeD.QuickChords and ZeD.QuickChords.pendingCount) and ZeD.QuickChords.pendingCount() or 0)
end

-- every time Options opens: vanilla's toUI (Core -> controls, live values stored), a fresh snapshot
function ZeD_MMOptions:onShow()
    self._cache = nil
    self._groupCache = nil
    -- the additions' preset set to what the stored values make, before the controls take them (Settings.lua)
    if ZeD.Settings and ZeD.Settings.reconcileAdditions then pcall(ZeD.Settings.reconcileAdditions) end
    local o = mo()
    if o then pcall(function() o:toUI() end) end
    self.confirm = false
    self._leaveGo = nil   -- (none left over from a screen that was shut under its question)
    self.field:setVisible(false)
    self.find:setText("")
    self.scroll = 0
    self.focusId = nil
    self:snapshot()
    self:holdChords()
end
-- (QA OP24, Nov 27 2026: the chords wait for Apply while the window is shown; Discard brings them back. The hold lives
-- until the window, once seen, is no longer shown: onShow runs a frame before the desk shows it.)
-- (Dec 23 2026: really shown. Its own flag stays up when the pause screen is shut over it, and the hold went on in play:
-- a chord picked from the wheel then was never written, and gone at the next pause. QA's leave-1. A mod's own sound screen
-- over it is still Options.)
function ZeD_MMOptions:holdChords()
    local Qc = ZeD.QuickChords
    if not (Qc and Qc.hold) then return end
    self._chordSeen = false
    Qc.hold(function()
        local m = self._handed and ms()
        if self:isReallyVisible() or (m and m:isVisible()) then self._chordSeen = true; return true end
        return not self._chordSeen
    end)
end
-- (the flag stays up after Discard or Apply went straight back to the game too: only the window that is the view opens)
function ZeD_MMOptions:onEnterFromGame() if self:isVisible() and MM.pauseView == "options" then self:onShow() end end
-- Back to the game with the window up (Escape, Start): nothing of its own goes on in play. The chords' hold ends, and so
-- does the button map's live test, which kept the controller to itself until the next pause. (Dec 23 2026, QA's leave-1, 7)
function ZeD_MMOptions:onReturnToGame()
    if JoypadState then JoypadState.controllerTest = nil end
    if self.stopPreview then self:stopPreview() end
    -- (from a mod's own sound screen Options is still to come back, as it was left: _handed)
    if ZeD.QuickChords and ZeD.QuickChords.release and not self._handed then ZeD.QuickChords.release() end
end

function ZeD_MMOptions:snapshot()
    self.snap = {}
    for _, p in ipairs(self:pages()) do
        for _, r in ipairs(self:rowsFor(p)) do
            local k, s = rowKey(r), sig(r)
            if k and s then self.snap[k] = s end
        end
    end
end

function ZeD_MMOptions:isChanged(r)
    if r.kind == "chord" then return ZeD.QuickChords.isPending ~= nil and ZeD.QuickChords.isPending(r.chord) end   -- (OP24, Nov 27 2026)
    local k, s = rowKey(r), sig(r)
    return k and s and self.snap[k] ~= nil and self.snap[k] ~= s
end

function ZeD_MMOptions:anyChanged()
    local o = mo()
    if o and o.gameOptions.changed then return true end
    -- (QA OP24, Nov 27 2026: a chord changed and not applied counts too)
    local Qc = ZeD.QuickChords
    return (Qc and Qc.pendingCount and Qc.pendingCount() > 0) and true or false
end

-- CLOSING ---------------------------------------------------------------------

function ZeD_MMOptions:finish()
    -- (punch list 261: "Keep these display settings?" is never left unanswered: leaving answers No, the old ones back)
    if self.confirm == "monitor" then self:answerMonitor(false) end
    -- (Dec 22 2026: a move askLeave held back goes on from here, unless Apply is about to reload the game's Lua,
    -- which comes back to the main window by itself; in a running game nothing is reloaded)
    local go = self._leaveGo
    if go and not self.inGame and mo() and mo().resetLua then go = nil end
    self._leaveGo = nil   -- (used up: setConfirm below does nothing when Apply has shut the question already)
    self.firstRun = nil
    if self.find:isFocused() then self.find:unfocus() end
    self:setConfirm(false)   -- (every answer through setConfirm: _backFocus never left stale)
    self:stopCapture()
    JoypadState.controllerTest = nil
    -- (QA OP24, Nov 27 2026: the chords' hold ends; Apply wrote them, Discard put them back)
    if ZeD.QuickChords and ZeD.QuickChords.release then ZeD.QuickChords.release() end
    if self.inGame then
        MM.pauseView = "pause"
        if go then go() end   -- (Escape's way back to the game: MM.pauseHolds)
    elseif go then MM.leaveRun(go)
    else MM.showView("main") end
end

-- vanilla's BACK: no changes -> reload the keys file and leave
function ZeD_MMOptions:back()
    MM.clickSound()
    -- (punch list 261: Back during "Keep these display settings?" answers No, as Escape does; the old ones come back)
    if self.confirm == "monitor" then self:answerMonitor(false); return end
    self._leaveGo = nil   -- (a move still held after an Apply that failed: Back only goes back)
    -- (QA OP46, Nov 27 2026: the game's changed flag stays up after a change set back by hand, so Back asked
    -- "Discard 1 changes?" with nothing changed. Only rows that really differ count; with none, Back leaves without
    -- asking, through Discard so the flag and the held values are cleared too.)
    if self:anyChanged() then
        if self:changedCount() > 0 then self:setConfirm("back"); return end
        self:discard()
        return
    end
    pcall(MainOptions.loadKeys)
    self:finish()
end

-- the footer's Discard (and X): asks only when a row really differs, else discards at once (QA OP46, Nov 27 2026)
function ZeD_MMOptions:askDiscard()
    if self:changedCount() > 0 then self:setConfirm("discard") else self:discardStay() end
end

--- DISCARD: vanilla's "No" (live values restored), and the key list put back as the file has it;
--- then the window closes (Settings.lua wraps this to re-apply ZeD's stored settings afterwards).
function ZeD_MMOptions:discard()
    local o = mo()
    -- (QA OP24, Nov 27 2026: the chords as they were at the window's opening or the last Apply)
    if ZeD.QuickChords and ZeD.QuickChords.revert then ZeD.QuickChords.revert() end
    if o then
        pcall(function() o.gameOptions:restoreOriginalValues() end)
        o.gameOptions.changed = false
        pcall(MainOptions.loadKeys)
        for _, e in ipairs(MainOptions.keyText or {}) do
            if not e.value and e.txt and not e.isModBind then
                for _, k in ipairs(MainOptions.keys or {}) do
                    if k.value == e.txt:getName() then
                        e.keyCode, e.altCode, e.shift, e.ctrl, e.alt = k.key, k.altCode, k.shift, k.ctrl, k.alt
                        if e.btn then e.btn:setTitle(keyLabel(e)) end
                    end
                end
            end
        end
        -- (Dec 22 2026: a mod's key, which is not in the game's key list, goes back to its option's saved one; it
        -- stayed as pressed, and the next Apply of anything saved it)
        for _, md in pairs((PZAPI and PZAPI.ModOptions and PZAPI.ModOptions.Data) or {}) do
            for _, opt in ipairs(md.data or {}) do
                local el = opt.type == "keybind" and opt.element
                if type(el) == "table" then
                    el.keyCode = tonumber(opt.key) or 0
                    el.shift, el.ctrl, el.alt = opt.shift, opt.ctrl, nil
                    if el.btn then el.btn:setTitle(keyLabel(el)) end
                end
            end
        end
        pcall(function() o:toUI() end)
    end
    self:finish()
end

-- DISCARD in the footer: the changes go, the window stays
function ZeD_MMOptions:discardStay()
    local fin = self.finish
    self.finish = function() end
    self:discard()
    self.finish = fin
    self:setConfirm(false)
    self._groupCache = nil
    self._cache = nil
    self:snapshot()
end

function ZeD_MMOptions:apply(closeAfter)
    local o = mo()
    if not o then return end
    MM.clickSound()
    local go = closeAfter and self._leaveGo or nil
    self:setConfirm(false)
    self._leaveGo = go   -- (Back's question answered Apply: finish goes on with the move)
    self._closeAfter = closeAfter
    -- (QA OP24, Nov 27 2026: Apply writes ZeD_chords.txt; until now the chord picks waited)
    if ZeD.QuickChords and ZeD.QuickChords.commit then ZeD.QuickChords.commit() end
    o:apply(closeAfter)          -- vanilla: keys, options, mod options, save, then the dialogs (ours, below)
    -- (Dec 23 2026: the volumes, the precipitation's speed and the view cone are heard and seen as they move, and Discard
    -- puts back what the game stored for them. It stores that only as the screen opens, so a Discard after an Apply took
    -- them back past it. QA's leave-6)
    if o.gameOptions.storeCurrentValues then pcall(o.gameOptions.storeCurrentValues, o.gameOptions) end
    self._groupCache, self._cache = nil, nil   -- (vanilla's apply can rewrite labels: read the pages afresh) (beast W39)
    if not closeAfter and self:isVisible() then self:snapshot() end
end

-- vanilla's dialogs, as band states (installed on MainOptions in MM.hookOptions)
function ZeD_MMOptions:askMonitor(closeAfter)
    self._closeAfter = closeAfter
    self._monitorUntil = MM.now() + 20000
    -- (in a running game the move askLeave held back waits for this answer too; at the main menu the game reloads its
    -- Lua after it, and the move goes with that)
    local go = self.inGame and self._leaveGo or nil
    self:setConfirm("monitor")
    self._leaveGo = go
end
--- late: nobody answered in time. The old settings come back and the pause screen stays.
function ZeD_MMOptions:answerMonitor(keep, late)
    local o = mo()
    local go = self.inGame and not late and self._leaveGo or nil
    self:setConfirm(false)
    self._leaveGo = go
    if o then o:onConfirmMonitorSettingsClick({ internal = keep and "YES" or "NO" }, self._closeAfter) end
    if self:isVisible() then self:snapshot() end
end
function ZeD_MMOptions:askRestart(closeAfter)
    self._closeAfter = closeAfter
    local go = self._leaveGo   -- (the move askLeave held back waits for this answer too)
    self:setConfirm("restart")
    self._leaveGo = go
end
function ZeD_MMOptions:answerRestart()
    local o = mo()
    local go = self._leaveGo
    self:setConfirm(false)
    self._leaveGo = go
    if o then o:onRestartRequiredClick({ internal = "OK" }, self._closeAfter) end
end

-- KEYS --------------------------------------------------------------------------

function ZeD_MMOptions:startCapture(e)
    self._keyEntry = e
    self:setConfirm("key")
    if not self.catcher then
        self.catcher = ZeD_MMKeyCatcher:new(self)
        self.catcher:initialise()
    end
    self.catcher:addToUIManager()
    self.catcher:setAlwaysOnTop(true)
    self.catcher:armButtons()
    GameKeyboard.setDoLuaKeyPressed(false)
end

function ZeD_MMOptions:stopCapture()
    if self.catcher then self.catcher:removeFromUIManager() end
    GameKeyboard.setDoLuaKeyPressed(true)
end

function ZeD_MMOptions:pointerOnStrip()
    local mx, my = getMouseX(), getMouseY()
    for _, h in ipairs(self._hits or {}) do
        if h.strip and mx >= h.x and mx < h.x + h.w and my >= h.y and my < h.y + h.h then return true end
    end
    return false
end

local function same(a, b) return (a and true or false) == (b and true or false) end

-- vanilla's keyPressHandler, with the duplicate question in the band
function ZeD_MMOptions:gotKey(key, shift, ctrl, alt)
    local e = self._keyEntry
    if not e or not key or key <= 0 then return end
    self:stopCapture()
    local dups = {}
    for _, v in ipairs(MainOptions.keyText or {}) do
        if not v.value and v ~= e and v.keyCode == key and same(v.shift, shift) and same(v.ctrl, ctrl) and same(v.alt, alt) then dups[#dups + 1] = v end
    end
    if #dups > 0 then
        self._dup = { key = key, shift = shift, ctrl = ctrl, alt = alt, others = dups }
        self:setConfirm("dup")
        return
    end
    self:assignKey(e, key, shift, ctrl, alt)
    self:setConfirm(false)
end

function ZeD_MMOptions:assignKey(e, key, shift, ctrl, alt)
    local o = mo()
    e.keyCode, e.shift, e.ctrl, e.alt = key, shift, ctrl, alt
    if e.btn then e.btn:setTitle(keyLabel(e)) end
    if o then
        pcall(function() o:onKeybindChanged(e.txt:getName(), key) end)
        o.gameOptions.changed = true
    end
    MM.clickSound()
end

function ZeD_MMOptions:answerDup(clearOthers)
    local d, e = self._dup, self._keyEntry
    if d and e then
        if clearOthers then for _, v in ipairs(d.others) do self:assignKey(v, 0, nil, nil, nil) end end
        self:assignKey(e, d.key, d.shift, d.ctrl, d.alt)
    end
    self._dup = nil
    self:setConfirm(false)
end

-- NO KEY / DEFAULT (vanilla's dialog buttons)
function ZeD_MMOptions:clearKey()
    local e = self._keyEntry
    self:stopCapture()
    if e then self:assignKey(e, 0, nil, nil, nil) end
    self:setConfirm(false)
end
function ZeD_MMOptions:defaultKey()
    local e = self._keyEntry
    self:stopCapture()
    if not e then self:setConfirm(false); return end
    local def = 0
    if e.isModBind then def = e.defaultKeyCode or 0
    else
        for _, v in ipairs(keyBinding or {}) do if v.value == e.txt:getName() then def = v.key or 0 end end
    end
    self:setConfirm(false)
    if def == 0 then self:assignKey(e, 0, nil, nil, nil) else self._keyEntry = e; self:gotKey(def, nil, nil, nil) end
end

-- TEXT FIELDS (a mod's text option) ------------------------------------------------
function ZeD_MMOptions:editText(r)
    self._textRow = r
    self:setConfirm("text")
    self.field:setText(tostring(r.control:getText() or ""))
    self.field:setVisible(true)
    self.field:focus()
    -- with a controller the hand goes to the field and the pad keyboard opens on it (punch list 252)
    if MM.gamepad() and UI.typeIn then
        self.focusId = "field:band"
        UI.typeIn(self.field)
    end
end
function ZeD_MMOptions:commitText()
    local r = self._textRow
    if r and self.confirm == "text" then
        r.control:setText(self.field:getText())
        if r.control.onTextChange then r.control.onTextChange(r.control) end
    end
    self:setConfirm(false)
end

-- the controller page's editor + test: vanilla's own page, then back here. The fallback only:
-- ZeD_MainMenuOptionsSub.lua, loaded after this file, replaces it with a page of this window
function ZeD_MMOptions:openVanillaController(page)
    local o = mo()
    if not o then return end
    MM._vanillaOptions = true
    if not self.inGame then MM.toVanilla() else MM.pauseView = "vanilla" end
    o:setVisible(true, JoypadState.getMainMenuJoypad())
    -- (the groups file the controller page under Controls: open vanilla's own page)
    pcall(function() o.tabs:activateView(getText("UI_optionscreen_controller")) end)
end

-- The answer the controller lands on when a question opens: Back or Discard with changes can
-- lose work, so they land on Keep editing and Discard needs a deliberate move; the other
-- questions land on their main answer (confirm:yes) where they have one.
-- (punch list 261: "Keep these display settings?" lands on Cancel, the old settings: a screen that can't be read
-- must not be kept by one press)
-- (KISS #33: Back's question lands on Apply, its main answer; nothing is lost by it)
-- (QA OP61, Nov 27 2026: the key band has No key, Default and Cancel, no confirm:yes; the hand lands on Cancel)
local SAFE_ANSWER = { back = "confirm:apply", discard = "confirm:no", monitor = "confirm:no", key = "confirm:no" }
-- (QA OP43, Nov 27 2026) the Options window itself, not the windows built on it (Sandbox, the server, Looks), whose
-- questions have answers of their own
local function optionsWin(self) return self.kind == "options" or self.kind == "options_ig" end
-- (Dec 23 2026: Sandbox options in the game too: a setting changed under its question went uncounted)
local function askedAlone(self) return self.confirm and (optionsWin(self) or self.kind == "sandbox_ig") end
function ZeD_MMOptions:setConfirm(mode)
    if self.confirm == mode then return end
    self._leaveGo = nil   -- (a move held back by askLeave goes with its question)
    -- (B on a question goes back to the stop it was asked from)
    if mode and not self.confirm then self._backFocus = self.focusId end
    self.confirm = mode
    MM.ctx.open = nil
    if mode ~= "text" then
        self.field:setVisible(false)
        if self.field:isFocused() then self.field:unfocus() end
    end
    if mode ~= "key" then self:stopCapture() end
    self.focusId = mode and (SAFE_ANSWER[mode] or "confirm:yes") or self._backFocus
    if not mode then self._backFocus = nil end
end

-- (Dec 22 2026) Left any way but Back (the menu bar, an icon, the power button, Continue) with changes not applied:
-- Back's question first (MM.leaveGuard); Discard changes or Apply goes on with the move (finish). "Keep these screen
-- settings?" is answered No, as Back answers it. The windows built on this one have questions of their own.
function ZeD_MMOptions:askLeave(go, view)
    if not optionsWin(self) then return false end
    if self.confirm == "monitor" then self:answerMonitor(false); return true end
    -- (the note's OK, and on with the move: the reload it held back, for a font or a language, still comes)
    if self.confirm == "restart" then self._leaveGo, self._closeAfter = go, true; self:answerRestart(); return true end
    if self.confirm == "text" then self:commitText() end   -- (a value typed in the band is a change too)
    if self.confirm == "key" then self:setConfirm(false) end   -- (no key is waited for over the next window)
    if not self:anyChanged() then return false end
    if self:changedCount() == 0 then self:discardStay(); return false end   -- (OP46, as Back)
    self:setConfirm("back")
    self._leaveGo = go
    MM.deskAt, MM.deskBack = nil, nil   -- (asked from an icon: the controller comes to the question)
    return true
end

-- ============================================================================
-- DRAWING
-- ============================================================================
function ZeD_MMOptions:place()
    if not self.inGame then return UI.placeOnTube(self) end
    local T = ZeD.T
    local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
    local w = math.min(T.px(INGAME_W), sw - T.px(40))
    local h = math.min(T.px(INGAME_H), sh - T.px(40))
    local x, y = math.floor((sw - w) / 2), math.floor((sh - h) / 2)
    if self.x ~= x or self.y ~= y then self:setX(x); self:setY(y) end
    if self.width ~= w or self.height ~= h then self:setWidth(w); self:setHeight(h) end
    return w, h
end

function ZeD_MMOptions:prerender()
    local T = ZeD.T
    self._specs, self._hits = {}, {}
    -- the additions' preset shows the preset the live picks make, or Custom (Settings.lua)
    if ZeD.Settings and ZeD.Settings.syncAdditionsPreset then pcall(ZeD.Settings.syncAdditionsPreset) end
    local w, h = self:place()
    local pages = self:pages()
    if self.pageIdx > #pages then self.pageIdx = 1 end
    if pages[self.pageIdx] and pages[self.pageIdx].heading and pages[self.pageIdx + 1] then self.pageIdx = self.pageIdx + 1 end   -- (Mods' heading: its first mod)
    local page = pages[self.pageIdx]
    local q = string.lower(tostring(self.find:getInternalText() or ""))
    if not q:find("%S") then q = "" end   -- (only spaces: no Find)
    self.title = ZeD.tr("UI_ZeD_Options_Title")
    self.titleStats = {}
    if self:anyChanged() then self.titleStats = { { text = ZeD.tr("UI_ZeD_Options_Changed"), color = T.accent } } end
    ZeD_Window.prerender(self)
    local tb = T.titleBarH
    local pad = T.px(U.STACK_PAD)
    local stripH = MM.bandH()
    local stripY = h - self:footerHeight() - stripH
    local bodyY, bodyH = tb + pad, stripY - tb - pad * 2
    local pw = T.px(PAGES_W)
    -- which rows: the page's, or everything matching Find
    local rows
    if q ~= "" then
        -- (ZeD's own options found on ZeD setup with ZeD's controls; the game's settings in their own groups)
        -- (QA's frame count, Nov 27 2026: one letter in Find halved the frame rate, every group read and every help line
        -- built each frame. The hits are kept until the words, the page or the groups change (a new group cache: Apply,
        -- Discard, a page's mark, a Style or debug switch, an add-on's group).)
        self:rowsFor(page)   -- (brings the group cache up to date first)
        local fc = self._findCache
        if not (fc and fc.q == q and fc.gc == self._groupCache and fc.page == self.pageIdx and fc.n == #pages) then
            fc = { q = q, gc = self._groupCache, page = self.pageIdx, n = #pages }
            fc.rows, fc.counts = MM.optionGroups.findRows(pages, function(p) return self:rowsFor(p) end, q, function(r)
                local name = r.labelKey and ZeD.tr(r.labelKey) or ""
                return tostring(r.label or "") .. " " .. name .. " " .. tostring(help(r) or "")
            end)
            self._findCache = fc
        end
        rows = fc.rows
        self._findCounts = fc.counts   -- (how many each page found: the page list says it, drawPages)
    else
        rows = self:rowsFor(page)
        self._findCounts = nil
    end
    self:drawPages(pad, bodyY, pw, bodyH, pages, q ~= "")
    self:drawRows(pad * 2 + pw, bodyY, w - pad * 3 - pw, bodyH, rows, page, q ~= "")
    self:buildStrip(stripY, stripH, w)
end

-- the footer line when nothing is under the pointer: whether anything changed
function ZeD_MMOptions:getStatusLine()
    if self:anyChanged() then return ZeD.tr("UI_ZeD_Options_Changed") end
    return nil
end

function ZeD_MMOptions:render()
    UI.drawStripAndButtons(self)
    -- the band's buttons are what the key catcher leaves alone
    for _, hh in ipairs(self._hits) do if hh.id and hh.id:find(":confirm:") then hh.strip = true end end
    -- (QA OP43, Nov 27 2026: under a question the rows, the pages, Find and the scroll bars took clicks, so a change
    -- could be made under Back's ask and go uncounted. While the band asks only its answers take the pointer.)
    if askedAlone(self) then
        local keep = {}
        for _, hh in ipairs(self._hits) do if hh.strip then keep[#keep + 1] = hh end end
        self._hits = keep
    end
    -- (QA OP43, Nov 27 2026: Find is the game's own text box and takes its clicks itself, past the hit list: under a
    -- question it is made read-only and kept unfocused, and given back when the question goes)
    local lock = askedAlone(self) and true or false
    local fe = self.find
    if fe then
        if lock and fe:isFocused() then fe:unfocus() end
        if self._findLocked ~= lock then
            self._findLocked = lock
            if fe.setEditable then fe:setEditable(not lock) end
        end
    end
    ZeD_Window.render(self)
end

--- The left column: Find, then the page list in its own scroll box (Sandbox in game
--- draws its step list with this too).
function ZeD_MMOptions:drawPages(x, y, w, h, pages, finding)
    local T = ZeD.T
    local bs, s2 = T.borderS, T.surf2
    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
    UI.insetBox(self, x, y, w, h)
    local fH = UI.findRowH()
    ZeD.Surface.fill(self, x + T.px(1), y + T.px(1), w - 2 * T.px(1), fH - T.px(1), "surf2")
    ZeD.Atoms.drawDividerH(self, x, y + fH, w, true)
    local f2, c = T.fontF2, T.text
    local findLabel = ZeD.tr("UI_ZeD_Options_Find")
    self:drawText(findLabel, x + T.px(8), y + math.floor((fH - MM.fontH(f2)) / 2), c.r, c.g, c.b, c.a or 1, f2)
    local ex = x + T.px(8) + MM.textW(f2, findLabel) + T.px(8)
    local eh = T.px(24)
    UI.styleEntry(self.find, ex, y + math.floor((fH - eh) / 2), x + w - T.px(8) - ex, eh)
    local kind = self.kind
    self._hits[#self._hits + 1] = { id = kind .. ":find", x = ax + self.find.x, y = ay + self.find.y, w = self.find.width, h = self.find.height,
                                    fn = function() self.find:focus() end }
    -- the controller's stop on it (punch list 252): A opens the pad keyboard (after the rows in the old grid, so the
    -- hand still lands on the page's first option). Options, Sandbox and the server settings share it.
    if UI.fieldStop then UI.fieldStop(self, self.find, "field:find", self.find.x, self.find.y, self.find.width, self.find.height, 999) end
    -- the pages under Find scroll in their own box (with a long mod list the Sandbox step has
    -- dozens of pages, more than the window holds). The wheel over the box moves it, the bar
    -- drags, and the picked page comes into view whenever it changes (a bumper, a page shown from elsewhere).
    local top0 = y + fH + T.px(1)
    local vh = y + h - T.px(1) - top0
    local rh = T.px(PAGE_ROW_H)
    local total = #pages * rh
    if self._pagesShown ~= self.pageIdx then
        self._pagesShown = self.pageIdx
        local at, ps = (self.pageIdx - 1) * rh, self.pagesScroll or 0
        if at < ps then ps = at elseif at + rh > ps + vh then ps = at + rh - vh end
        self.pagesScroll = ps
    end
    self.pagesScroll = math.max(0, math.min(self.pagesScroll or 0, math.max(0, total - vh)))
    self._pagesBox = { x = x, y = top0, w = w, h = vh }
    local sbW = T.sp.scrollbarW
    local over = total > vh
    local rw = w - 2 * T.px(1) - (over and sbW or 0)
    self._pagesRowW = rw   -- (Sandbox in game sets its change marks inside the rows)
    self:setStencilRect(x + T.px(1), top0, w - 2 * T.px(1), vh)
    local ry = top0 - self.pagesScroll
    -- (1.2, Options Search's ask: while Find has words each page says how many options it found, in the accent,
    -- and a page with none dims. Options sets them; Sandbox's lists draw here without)
    local counts = finding and self._findCounts or nil
    for i, p in ipairs(pages) do
        if ry + rh > top0 and ry < top0 + vh and p.heading then
            -- Mods over its mods (punch 303): dim words, how many mods on the right, no click of its own
            local d = T.textDim
            local cnt = counts and "" or tostring(p.count or "")
            local cw = MM.textW(f2, cnt)
            local ty = ry + math.floor((rh - MM.fontH(f2)) / 2)
            self:drawText(ZeD.Atoms.truncateText(p.title, f2, rw - cw - T.px(28)), x + T.px(10), ty, d.r, d.g, d.b, d.a or 1, f2)
            self:drawText(cnt, x + rw - T.px(10) - cw, ty, d.r, d.g, d.b, d.a or 1, f2)
        elseif ry + rh > top0 and ry < top0 + vh then
            local isSel = (i == self.pageIdx) and not finding
            local hid = kind .. ":page:" .. i
            MM.rowWash(self, x + T.px(1), ry, rw, rh, isSel, (not MM.gamepad()) and self:pctx().hot == hid)
            local tc = isSel and T.textHead or T.text
            local ty = ry + math.floor((rh - MM.fontH(f2)) / 2)
            local found = counts and (counts[i] or 0) or nil
            if found == 0 then tc = T.textDim end
            if p.sub then
                -- a mod's page: in under Mods, its settings counted on the right, the changed dot when one changed
                local d = T.textDim
                local cnt = tostring(p.count or "")
                if found then cnt = found > 0 and tostring(found) or ""; d = T.accentText or T.accent end
                local cw = MM.textW(f2, cnt)
                if self:modChanged(p.mod) then
                    local dsz = T.px(7)
                    ZeD.Atoms.drawStatusDot(self, x + T.px(12), ry + math.floor((rh - dsz) / 2), T.accent, dsz)
                end
                self:drawText(ZeD.Atoms.truncateText(p.title, f2, rw - cw - T.px(46)), x + T.px(26), ty, tc.r, tc.g, tc.b, tc.a or 1, f2)
                self:drawText(cnt, x + rw - T.px(10) - cw, ty, d.r, d.g, d.b, d.a or 1, f2)
            elseif found and found > 0 then
                local cnt, a = tostring(found), T.accentText or T.accent
                local cw = MM.textW(f2, cnt)
                self:drawText(ZeD.Atoms.truncateText(p.title, f2, rw - cw - T.px(28)), x + T.px(10), ty, tc.r, tc.g, tc.b, tc.a or 1, f2)
                self:drawText(cnt, x + rw - T.px(10) - cw, ty, a.r, a.g, a.b, a.a or 1, f2)
            else
                self:drawText(ZeD.Atoms.truncateText(p.title, f2, rw - T.px(18)), x + T.px(10), ty, tc.r, tc.g, tc.b, tc.a or 1, f2)
            end
            local top, bot = math.max(ry, top0), math.min(ry + rh, top0 + vh)   -- (a row half out takes clicks only where it shows)
            self._hits[#self._hits + 1] = { id = hid, x = ax + x, y = ay + top, w = rw + T.px(1), h = bot - top, fn = function()
                if self.find:getInternalText() ~= "" then self.find:setText("") end
                if self.pageIdx ~= i then self.pageIdx = i; self.scroll = 0; self.focusId = nil; MM.clickSound() end end }
        end
        ry = ry + rh
    end
    self:clearStencilRect()
    if over then
        local sx = x + w - T.px(1) - sbW
        MM.scrollBar(self, kind .. ":pagestrack", sx, top0, sbW, vh, self.pagesScroll, total, function(v) self.pagesScroll = v end, { step = rh })
    end
end

-- ============================================================================
-- ZeD SETUP'S CONTROLS
-- Each of ZeD's own options is still a combo (ModOptions saves its item's number); these
-- draw it as the control that fits it, and a click picks the item exactly as the drop-down
-- would (setCombo). Left / right step it (nudge), A moves to the next choice (activateRow).
-- ============================================================================
local ZROW_H = 24     -- a radio row's hit height
local SW_SZ, SW_GAP = 22, 4
local SCALE_W, SCALE_MIN = 270, 140

-- the accents in Settings.lua's order (the wells' items 1..9)
local function accentKeys() return (ZeD.Settings and ZeD.Settings.accentKeys) or {} end

-- an accent's colour for the base theme in use (Light has its own, darker set)
local function accentColor(key)
    local set = ZeD.AccentColors and ZeD.AccentColors[key]
    if not set then return nil end
    local v = (((ZeD.T and ZeD.T.baseKey) or ZeD.currentBase) == "light") and set.light or set.dark
    return v and v.accent
end

-- a scale as words: 2 -> "2x", 1.333 -> "1.33x"
local function scaleText(v)
    local s = string.format("%.2f", tonumber(v) or 1):gsub("0+$", ""):gsub("%.$", "")
    return s .. "x"
end

-- the see-through rows, the windows' and the HUD's (their steps are percentages, not sizes; an item is its number)
local function isSeeRow(r) return r.labelKey == "UI_ZeD_Settings_SeeThrough" end
local function seeText(r, i) return ZeD.tr("UI_ZeD_Settings_SeeThroughPct", comboText(r.control, i)) end

-- what the stepped slider says beside it: what Auto picks on this screen, or the size a capped step draws at; nil
-- for any other pick
-- (QA's visual noise audit 10, Nov 20 2026: See-through had "90%" at the right and a bold "90%" under its tick, UI
-- scale "1.75x" twice, the dead zone "0.35" twice. The pick's name under the track says it: the number at the right
-- stays only where it adds something, what Auto came to or what a capped step is drawn at.)
local function scaleReadout(r)
    local c = r.control
    if isSeeRow(r) then return nil end
    if r.labelKey == "UI_ZeD_Settings_WheelDeadZone" then return nil end
    -- (Nov 15 2026, add-on hooks: an add-on's slider is no UI scale; the pick's name under its tick says it)
    if r.zedOwner then return nil end
    if (c.selected or 1) == 1 then
        local root = ZeD.Scale and ZeD.Scale.root and ZeD.Scale.root() or 1
        return ZeD.tr("UI_ZeD_Options_ScaleAutoNow", scaleText(root))
    end
    -- a saved step above this screen's cap (picked on a bigger monitor): kept, drawn at the cap
    if stepOff(c, c.selected) then
        local root = ZeD.Scale and ZeD.Scale.root and ZeD.Scale.root() or 1
        -- a retired step (0.5x) draws at the floor in game; the main menu's own root is no guide to that
        if ZeD.Settings and ZeD.Settings.scaleStepRetired and ZeD.Settings.scaleStepRetired(c.selected) then
            root = (ZeD.Scale and ZeD.Scale.STEP_FLOOR) or 0.75
        end
        return ZeD.tr("UI_ZeD_Options_ScaleCappedNow", comboText(c, c.selected), scaleText(root))
    end
    return nil
end

-- a choice's words on a ZeD control: the short ones where G.ZED_GROUPS gives them, else the item's
local function itemText(r, i)
    if isSeeRow(r) then return seeText(r, i) end
    local k = r.zedShort and r.zedShort[i]
    if k then return ZeD.tr(k) end
    return comboText(r.control, i)
end

-- the width a ZeD control needs in the space cw (wider: drawn as the pop-up menu)
local function zedWidth(r, cw)
    local T = ZeD.T
    local c = r.control
    local f2 = T.fontF2
    local n = #(c.options or {})
    if r.zedStyle == "radio" then
        local rs = ZeD.Atoms.radioSize()
        local w = 0
        for i = 1, n do w = w + rs + T.px(6) + MM.textW(f2, itemText(r, i)) end
        return w + math.max(0, n - 1) * T.px(18)
    elseif r.zedStyle == "swatch" then
        local k = #accentKeys()
        local w = k * T.px(SW_SZ) + (k - 1) * T.px(SW_GAP)
        if n > k then w = w + T.px(SW_GAP) + T.px(SW_SZ) end
        return w
    elseif r.zedStyle == "scale" then
        local ro = scaleReadout(r)
        return T.px(SCALE_MIN) + (ro and (T.px(14) + MM.textW(f2, ro)) or 0)
    elseif r.zedStyle == "onoff" then
        return T.checkboxSz + T.px(4)
    end
    return math.huge   -- (no style: the pop-up menu)
end

function ZeD_MMOptions:drawZedControl(r, cx, ry, cw, rowId, hit)
    local T = ZeD.T
    local A = ZeD.Atoms
    local c = r.control
    local f2 = T.fontF2
    local bs = T.borderS
    local kind = self.kind
    local hot = self:pctx().hot
    local n = #(c.options or {})
    local sel = c.selected or 1
    local dim = c.disabled and T.disabledAlpha or 1
    local midY = ry + math.floor(T.px(ROW_H) / 2)
    local function isHot(id) return hot == kind .. ":" .. id end
    local function pick(i) return function() if i ~= c.selected then setCombo(c, i) end end end

    if r.zedStyle == "radio" then
        -- System 7 radio buttons in a row, the pick filled, each with its words after it
        local rs = A.radioSize()
        local by = midY - math.floor(T.px(ZROW_H) / 2)
        local x0 = cx
        for i = 1, n do
            local t = itemText(r, i)
            local id = rowId .. ":seg" .. i
            local cellW = rs + T.px(6) + MM.textW(f2, t)
            A.drawRadio(self, x0, midY - math.floor(rs / 2), i == sel, { hover = isHot(id), disabled = c.disabled })
            local tc = T.text
            self:drawText(t, x0 + rs + T.px(6), midY - math.floor(MM.fontH(f2) / 2), tc.r, tc.g, tc.b, (tc.a or 1) * dim, f2)
            hit(id, x0 - T.px(2), by, cellW + T.px(4), T.px(ZROW_H), pick(i), { disabled = c.disabled })
            x0 = x0 + cellW + T.px(18)
        end

    elseif r.zedStyle == "swatch" then
        -- the nine accents as colour wells, as System 7's Color control panel has them: the pick in a
        -- 2u frame, the one under the pointer in a 1u frame; the window accents add "Same as Accent"
        -- (the item after the nine): a well in the Accent color with a hole in it
        local keys = accentKeys()
        local sz, gap = T.px(SW_SZ), T.px(SW_GAP)
        local sy = midY - math.floor(sz / 2)
        local th = T.textHead
        local x0 = cx
        local function well(x, id, i, name, col, same)
            if col then
                if same then
                    local s1 = T.surf1
                    A.frame(self, x, sy, sz, sz, T.borderS)
                    self:drawRect(x + T.hair, sy + T.hair, sz - 2 * T.hair, sz - 2 * T.hair, dim, col.r, col.g, col.b)
                    self:drawRect(x + T.px(7), sy + T.px(7), sz - 2 * T.px(7), sz - 2 * T.px(7), 1, s1.r, s1.g, s1.b)
                    self:drawRect(x + T.px(9), sy + T.px(9), sz - 2 * T.px(9), sz - 2 * T.px(9), dim, col.r, col.g, col.b)
                else
                    self:drawRect(x, sy, sz, sz, dim, col.r, col.g, col.b)
                    A.frame(self, x, sy, sz, sz, T.borderS)
                end
            end
            if i == sel then A.frame(self, x - T.px(3), sy - T.px(3), sz + 2 * T.px(3), sz + 2 * T.px(3), th, 1, T.px(2))
            elseif isHot(id) then
                A.frame(self, x - T.px(2), sy - T.px(2), sz + 2 * T.px(2), sz + 2 * T.px(2), th)
                local wr = self._wellR
                if not wr then wr = {}; self._wellR = wr end
                wr.x, wr.y, wr.w, wr.h = x, sy, sz, sz
                A.requestHint(self, kind .. ":" .. id, name, self, wr)
            end
            hit(id, x, sy, sz, sz, pick(i), { disabled = c.disabled })
        end
        for i, key in ipairs(keys) do
            well(x0, rowId .. ":sw" .. i, i, comboText(c, i), accentColor(key), false)
            x0 = x0 + sz + gap
        end
        x0 = x0 - gap
        local follow = #keys + 1
        if n >= follow then
            x0 = x0 + gap
            well(x0, rowId .. ":same", follow, ZeD.tr("UI_ZeD_Options_SameAsAccent"), T.accent, true)
            x0 = x0 + sz
        end
        -- the pick's name, when there is room for it
        local name = (sel <= #keys) and comboText(c, sel) or ((sel == follow) and ZeD.tr("UI_ZeD_Options_SameAsAccent") or nil)
        if name then
            local nx = x0 + T.px(12)
            if nx + MM.textW(f2, name) <= cx + cw then
                local d = T.textDim
                self:drawText(name, nx, midY - math.floor(MM.fontH(f2) / 2), d.r, d.g, d.b, d.a or 1, f2)
            end
        end

    elseif r.zedStyle == "scale" then
        -- a stepped slider: the System 7 bar for the track, a tick and its name under every step, Auto at the left
        local ro = scaleReadout(r)
        local tw = math.min(T.px(SCALE_W), cw - (ro and (T.px(14) + MM.textW(f2, ro)) or 0))
        local bh = A.fillBarCompactH()
        local barY = midY - math.floor(bh / 2)
        local function stepX(i) return cx + math.floor((i - 1) / math.max(1, n - 1) * tw) end
        A.drawSmoothBar(self, cx, barY, tw, (stepX(sel) - cx) / math.max(1, tw), false, nil, bh)   -- (a slider's track stays smooth)
        local f1 = T.fontF1
        local d = T.textDim
        -- a tick under every step; a step's name where it does not run into another: the two ends
        -- first, then the rest left to right (all eight at 1x, fewer with Large text)
        local spans = {}
        local nameY = barY + bh + T.px(6)
        local function place(i)
            local lt = itemText(r, i)
            local lw = MM.textW(f1, lt)
            local lx = math.max(cx, math.min(cx + tw - lw, stepX(i) - math.floor(lw / 2)))
            for _, sp in ipairs(spans) do
                if lx < sp[2] + T.px(4) and lx + lw + T.px(4) > sp[1] then return end
            end
            spans[#spans + 1] = { lx, lx + lw }
            local lc = (i == sel) and T.text or d
            local la = (lc.a or 1) * (stepOff(c, i) and T.disabledAlpha or 1)   -- (too big for this screen: dimmed)
            self:drawText(lt, lx, nameY, lc.r, lc.g, lc.b, la, f1)
        end
        for i = 1, n do self:drawRect(stepX(i), barY + bh + T.px(1), T.px(1), T.px(4), bs.a * (stepOff(c, i) and T.disabledAlpha or 1), bs.r, bs.g, bs.b) end
        -- (the pick's name first, so it is always there: with the number at the right gone it says the value alone)
        place(sel)
        place(1)
        if n > 1 then place(n) end
        for i = 2, n - 1 do place(i) end
        local id = rowId .. ":sc"
        local thW, thH = T.px(12), T.px(18)
        local thX, thY = stepX(sel) - math.floor(thW / 2), midY - math.floor(thH / 2)
        local tbk = isHot(id) and T.accentBright or T.surf4
        self:drawRect(thX, thY, thW, thH, 1, tbk.r, tbk.g, tbk.b)
        A.frame(self, thX, thY, thW, thH, bs)
        if ro then
            local tc = T.text
            self:drawText(ro, cx + tw + T.px(14), midY - math.floor(MM.fontH(f2) / 2), tc.r, tc.g, tc.b, (tc.a or 1) * dim, f2)
        end
        -- a click picks the nearest step (no drag: a new UI scale re-lays the window out under the pointer)
        local ax = self:getAbsoluteX()
        hit(id, cx - T.px(8), thY, tw + T.px(16), thH + MM.fontH(f1), function()
            local f = (getMouseX() - ax - cx) / math.max(1, tw)
            local i = math.max(1, math.min(n, math.floor(f * (n - 1) + 0.5) + 1))
            if i ~= c.selected then setCombo(c, i) end
        end, { disabled = c.disabled })

    elseif r.zedStyle == "onoff" then
        -- a System 7 checkbox (the library's: a square with an X when on); item 1 Off, item 2 On.
        -- The option's name at the row's left is its label.
        local on = (sel == 2)
        local cb = T.checkboxSz
        local by = midY - math.floor(cb / 2)
        local id = rowId .. ":onoff"
        A.drawCheckbox(self, cx, by, on, isHot(id), c.disabled)
        hit(id, cx - T.px(2), by - T.px(4), cb + T.px(4), cb + T.px(8), pick(on and 1 or 2), { disabled = c.disabled })
    end
end

-- The Controller highlight's live sample between x0 and x1: ZeD.Focus draws a short row with the
-- picked mark on it (the hand points in from the left, so the row starts a little way in)
function ZeD_MMOptions:drawFocusSample(x0, y, x1, h)
    local F = ZeD.Focus
    if not (F and F.drawSample) then return end
    local T = ZeD.T
    local sx = x0 + T.px(36)
    local sw = math.min(T.px(140), x1 - sx - T.px(8))
    if sw < T.px(60) then return end
    local S = ZeD.Settings
    local style = (S and S.focusStyle and S.focusStyle()) or "hand"
    local ok, err = pcall(F.drawSample, self, sx, y, sw, h, style)
    if not ok then ZeD.logOnce("ZeD.Focus.drawSample", err) end
end

-- A mod's custom row (kind "custom", below), drawn with its stencils counted: what it leaves set is cleared, and
-- each rect it set is repainted at the list's level (cut to its row and the list's band), so it can't hide the rest.
local function drawCustomRow(win, r, x, y, w, h, clip)
    local ownSet, ownClear = rawget(win, "setStencilRect"), rawget(win, "clearStencilRect")
    local set, clear = win.setStencilRect, win.clearStencilRect
    local open, rects = 0, {}
    win.setStencilRect = function(s, sx, sy, sw, sh)
        open = open + 1
        rects[#rects + 1] = { sx, sy, sw, sh }
        return set(s, sx, sy, sw, sh)
    end
    win.clearStencilRect = function(s) if open > 0 then open = open - 1; return clear(s) end end
    local ok, bx, by, bw, bh = pcall(r.draw, win, x, y, w, h, clip)
    win.setStencilRect, win.clearStencilRect = ownSet, ownClear
    for _ = 1, open do clear(win) end
    if win.repaintStencilRect then
        local top, bot = clip and clip.y or y, clip and clip.y + clip.h or y + h
        for _, q in ipairs(rects) do
            local x0, y0 = math.max(q[1], x), math.max(q[2], top)
            local x1, y1 = math.min(q[1] + q[3], x + w), math.min(q[2] + q[4], bot)
            if x1 > x0 and y1 > y0 then win:repaintStencilRect(x0, y0, x1 - x0, y1 - y0) end
        end
    end
    return ok, bx, by, bw, bh
end

--- One row's control, drawn at (cx, ry) in width cw; registers its hit boxes, cut to clip (the
--- list's visible band). The Sandbox, Looks and Mods windows draw their rows' controls with it.
function ZeD_MMOptions:drawControl(r, cx, ry, cw, rh, rowId, clip)
    local T = ZeD.T
    local c = r.control
    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
    local f2 = T.fontF2
    local bs = T.borderS
    local hot = self:pctx().hot
    local ctx = self:pctx()
    local kind = self.kind
    local function hit(id, x, y, w, h, fn, extra)
        if self._inert then return end   -- (a setting that does nothing with ZeD active)
        local top, bot = math.max(y, clip.y), math.min(y + h, clip.y + clip.h)
        if bot <= top then return end
        local hh = { id = kind .. ":" .. id, x = ax + x, y = ay + top, w = w, h = bot - top, fn = fn, sound = true }
        if extra then for k, v in pairs(extra) do hh[k] = v end end
        self._hits[#self._hits + 1] = hh
    end
    local midY = ry + math.floor(rh / 2)
    if r.zedStyle == "scale" then midY = ry + math.floor(T.px(ROW_H) / 2) end   -- (its row is taller: the step names go under it)
    -- ZeD's own options on ZeD setup: the control each one wants (ZeD_MainMenuOptionGroups
    -- G.ZED_GROUPS). Too wide for the space: the drop-down below instead.
    if r.kind == "combo" and r.zedStyle and zedWidth(r, cw) <= cw then
        self:drawZedControl(r, cx, ry, cw, rowId, hit)
        return
    end
    if r.kind == "chord" then
        -- the chord's action in a drop-down box: its name, where it lives on the wheels (dim), the triangle
        local bw = math.min(math.floor(T.px(COMBO_W) * 1.6), cw)
        local bh = T.px(24)
        local by = midY - math.floor(bh / 2)
        local id = rowId .. ":box"
        -- the pop-up menu's closed box (the library look), the action's name and where it lives drawn in it
        MM.drawDropBox(self, cx, by, bw, bh, "", hot == kind .. ":" .. id and not MM.gamepad())
        local name, where = chordAction(r.chord)
        local ty = by + math.floor((bh - MM.fontH(f2)) / 2)
        local tc, d = T.text, T.textDim
        local padX, tri = T.sp.inputPadX, T.px(5)
        local room = bw - padX * 2 - tri - T.px(8)
        if name then
            local nt = ZeD.Atoms.truncateText(name, f2, room)
            self:drawText(nt, cx + padX, ty, tc.r, tc.g, tc.b, tc.a or 1, f2)
            local nw = MM.textW(f2, nt) + T.px(12)
            if where and where ~= "" and nw < room then
                local f3 = T.fontF3
                local wt = ZeD.Atoms.truncateText(where, f3, room - nw)
                self:drawText(wt, cx + bw - padX - tri - T.px(8) - MM.textW(f3, wt), by + math.floor((bh - MM.fontH(f3)) / 2), d.r, d.g, d.b, d.a or 1, f3)
            end
        else
            self:drawText(ZeD.tr("UI_ZeD_Chord_None"), cx + padX, ty, d.r, d.g, d.b, d.a or 1, f2)
        end
        hit(id, cx, by, bw, bh, function() self:openChord(r, { x = ax + cx, y = ay + by, w = bw, h = bh }) end)
        return
    end
    if r.kind == "combo" then
        local bw = math.min(T.px(COMBO_W), cw)
        local bh = T.px(24)
        local by = midY - math.floor(bh / 2)
        local id = rowId .. ":box"
        MM.drawDropBox(self, cx, by, bw, bh, comboText(c, c.selected), hot == kind .. ":" .. id and not MM.gamepad(), c.disabled)
        hit(id, cx, by, bw, bh, function() self:openCombo(r, { x = ax + cx, y = ay + by, w = bw, h = bh }) end, { disabled = c.disabled })
        -- Controller highlight: a short sample row beside it, with the mark picked on it
        if r.labelKey == "UI_ZeD_Settings_FocusStyle" then self:drawFocusSample(cx + bw, by, cx + cw, bh) end
    elseif r.kind == "tick" then
        local cb = T.checkboxSz
        local x0 = cx
        local ly = midY - math.floor(cb / 2)
        for i, name in ipairs(c.options or {}) do
            local text = r.tickNoText and "" or tostring(name or "")
            local tw = (text ~= "") and (MM.textW(f2, text) + T.px(6)) or 0
            if x0 + cb + tw > cx + cw and x0 > cx then x0 = cx; ly = ly + cb + T.px(10) end
            local id = rowId .. ":t" .. i
            local dis = tickDisabled(c, i)
            ZeD.Atoms.drawCheckbox(self, x0, ly, c.selected[i] == true, hot == kind .. ":" .. id, dis)
            if text ~= "" then
                local tc = T.text
                self:drawText(text, x0 + cb + T.px(6), ly + math.floor((cb - MM.fontH(f2)) / 2), tc.r, tc.g, tc.b, (tc.a or 1) * (dis and T.disabledAlpha or 1), f2)
            end
            hit(id, x0 - T.px(2), ly - T.px(4), cb + tw + T.px(6), cb + T.px(8), function() setTick(c, i, not (c.selected[i] == true)); MM.clickSound() end, { disabled = dis })
            x0 = x0 + cb + tw + T.px(16)
        end
    elseif r.kind == "volume" then
        local n = volumeMax(c)
        local bw = math.min(T.px(COMBO_W), cw - T.px(30))
        local bh = ZeD.Atoms.fillBarCompactH()
        local by = midY - math.floor(bh / 2)
        local seg = bw / n
        -- the System 7 bar: a framed strip, a flat solid fill up to the volume
        ZeD.Atoms.drawSmoothBar(self, cx, by, bw, (c.volume or 0) / n, false, nil, bh)   -- (a slider's track stays smooth)
        local tc = T.text
        self:drawText(tostring(c.volume or 0), cx + bw + T.px(10), midY - math.floor(MM.fontH(f2) / 2), tc.r, tc.g, tc.b, tc.a or 1, f2)
        hit(rowId .. ":vol", cx, by - T.px(6), bw, bh + T.px(12), nil, { drag = function(mx)
            local v = math.max(0, math.min(n, math.ceil((mx - ax - cx) / seg)))
            if v ~= c.volume then c:setVolume(v) end
        end })
    elseif r.kind == "slider" then
        local bw = math.min(T.px(COMBO_W), cw - T.px(50))
        local trH = ZeD.Atoms.fillBarCompactH()
        local trY = midY - math.floor(trH / 2)
        local minV, maxV = c.minValue or 0, c.maxValue or 1
        local frac = (maxV > minV) and ((c.currentValue or minV) - minV) / (maxV - minV) or 0
        -- the track is the System 7 bar; the thumb a flat box with a 1u frame
        ZeD.Atoms.drawSmoothBar(self, cx, trY, bw, frac, false, nil, trH)   -- (a slider's track stays smooth)
        local thW, thH = T.px(12), T.px(18)
        local thX = cx + math.floor(bw * frac) - math.floor(thW / 2)
        local thY = midY - math.floor(thH / 2)
        local tbk = (hot == kind .. ":" .. rowId .. ":sl") and T.accentBright or T.surf4
        self:drawRect(thX, thY, thW, thH, 1, tbk.r, tbk.g, tbk.b)
        ZeD.Atoms.frame(self, thX, thY, thW, thH, bs)
        local step = c.stepValue or 1
        local txt = (step < 1) and string.format("%.2f", c.currentValue or 0) or tostring(math.floor((c.currentValue or 0) + 0.5))
        local tc = T.text
        self:drawText(txt, cx + bw + T.px(12), midY - math.floor(MM.fontH(f2) / 2), tc.r, tc.g, tc.b, tc.a or 1, f2)
        hit(rowId .. ":sl", cx - T.px(6), thY, bw + T.px(12), thH, nil, { drag = function(mx)
            local f = math.max(0, math.min(1, (mx - ax - cx) / math.max(1, bw)))
            c:setCurrentValue(minV + (maxV - minV) * f)
        end })
    elseif r.kind == "color" then
        local sw, sh = T.px(SWATCH_W), T.px(22)
        local sy = midY - math.floor(sh / 2)
        local b = c.backgroundColor or { r = 1, g = 1, b = 1 }
        self:drawRect(cx, sy, sw, sh, 1, b.r or 1, b.g or 1, b.b or 1)
        ZeD.Atoms.frame(self, cx, sy, sw, sh, bs)
        if hot == kind .. ":" .. rowId .. ":sw" then ZeD.Atoms.frame(self, cx - T.px(2), sy - T.px(2), sw + 2 * T.px(2), sh + 2 * T.px(2), T.textHead) end
        hit(rowId .. ":sw", cx, sy, sw, sh, function() self:openPalette(r, { x = ax + cx, y = ay + sy, w = sw, h = sh }) end)
    elseif r.kind == "key" then
        local text = keyLabel(r.entry)
        local capturing = (self.confirm == "key" and self._keyEntry == r.entry)
        local label = capturing and ZeD.tr("UI_ZeD_Options_PressKey") or text
        local bw = math.max(T.px(90), ZeD.Molecules.buttonW(label))
        local b = { x = cx, y = midY - math.floor(T.buttonH / 2), w = bw, h = T.buttonH, compact = true, text = label, variant = capturing and "primary" or "default", keepCase = not capturing }
        local id = rowId .. ":key"
        MM.drawBtn(self, b, hot == kind .. ":" .. id and not MM.gamepad(), false, false)
        hit(id, b.x, b.y, b.w, b.h, function() self:startCapture(r.entry) end)
    elseif r.kind == "button" then
        local text = tostring(c.title or "")
        local b = { x = cx, y = midY - math.floor(T.buttonH / 2), w = ZeD.Molecules.buttonW(text), h = T.buttonH, compact = true, text = text, variant = "default", disabled = (c.enable == false) }
        local id = rowId .. ":btn"
        MM.drawBtn(self, b, hot == kind .. ":" .. id and not MM.gamepad(), false, false)
        hit(id, b.x, b.y, b.w, b.h, function()
            if c.onclick then c.onclick(c.target, c, c.onClickArgs and c.onClickArgs[1], c.onClickArgs and c.onClickArgs[2]) end
        end, { disabled = b.disabled })
    elseif r.kind == "text" then
        local bw = math.min(T.px(COMBO_W) * 1.4, cw)
        local bh = T.px(24)
        local by = midY - math.floor(bh / 2)
        UI.insetBox(self, cx, by, bw, bh, true)
        local tc = T.text
        self:drawText(ZeD.Atoms.truncateText(tostring(c:getText() or ""), f2, bw - T.px(12)), cx + T.px(6), by + math.floor((bh - MM.fontH(f2)) / 2), tc.r, tc.g, tc.b, tc.a or 1, f2)
        hit(rowId .. ":txt", cx, by, bw, bh, function() self:editText(r) end)
    elseif r.kind == "stepper" then
        -- the deadzone: [-] value [+] on vanilla's buttons (off until a test controller is chosen)
        local bh = T.buttonH
        local by = midY - math.floor(bh / 2)
        local gap = T.px(8)
        local off = (r.minus.enable == false)
        -- the live value: vanilla's label reads it right after a step, before the engine has
        -- applied it, so it shows the value one press behind
        local tp = r.owner and r.owner.controllerTestPanel
        local ctrl = tp and tp.selectedController
        local val
        if off then val = ZeD.tr("UI_ZeD_Options_PickController")
        elseif ctrl then val = string.format("%.2f", getControllerDeadZone(ctrl, 0))
        else val = tostring(r.value.name or "") end
        local vw = math.max(T.px(64), MM.textW(f2, val) + T.px(16))
        local function step(id, text, x, btn)
            local b = { x = x, y = by, w = bh, h = bh, compact = true, text = text, variant = "default", disabled = (btn.enable == false) }
            MM.drawBtn(self, b, hot == kind .. ":" .. id and not MM.gamepad(), false, false)
            hit(id, b.x, b.y, b.w, b.h, function() if btn.onclick then btn.onclick(btn.target, btn) end end, { disabled = b.disabled })
        end
        step(rowId .. ":dzm", "-", cx, r.minus)
        local tc = off and T.textDim or T.text
        local vx = cx + bh + gap
        self:drawText(val, vx + math.floor((vw - MM.textW(f2, val)) / 2), midY - math.floor(MM.fontH(f2) / 2), tc.r, tc.g, tc.b, tc.a or 1, f2)
        step(rowId .. ":dzp", "+", vx + vw + gap, r.plus)
    elseif r.kind == "custom" then
        -- (1.2, Dec 11 2026) a row a mod's support file draws itself (ModSupport/MuzzleSmoke.lua's preview):
        -- r.draw(win, x, y, w, h, clip) -> the rect a click (or A, activateRow) runs r.activate on. It may set its own
        -- stencil inside the list's. The game counts stencil levels: one set but not cleared (by the row, or an error
        -- in it) leaves the level up and hides all drawn after (the help band, the foot). So each set is counted and
        -- cleared here, never the list's own, and its rect repainted at the list's level.
        local ok, bx, by, bw, bh = drawCustomRow(self, r, cx, ry, cw, rh, clip)
        if ok and bx and r.activate then hit(rowId .. ":custom", bx, by, bw, bh, r.activate) end
    elseif r.kind == "special" then
        local text = ZeD.tr("UI_ZeD_Options_OpenController")
        local b = { x = cx, y = midY - math.floor(T.buttonH / 2), w = ZeD.Molecules.buttonW(text), h = T.buttonH, compact = true, text = text, variant = "default" }
        local id = rowId .. ":spc"
        MM.drawBtn(self, b, hot == kind .. ":" .. id and not MM.gamepad(), false, false)
        local pages = self:pages()
        hit(id, b.x, b.y, b.w, b.h, function() self:openVanillaController(pages[self.pageIdx]) end)
    end
end

--- The height a row needs (a tick box with many options wraps; a line under the name adds its height).
function ZeD_MMOptions:rowHeight(r, cw)
    local T = ZeD.T
    if r.kind == "header" then return T.px(HEAD_H) + T.px(6) end
    if r.kind == "custom" then return r.h and r.h() or T.px(ROW_H) end
    if r.kind == "note" or r.kind == "desc" then
        local lines = ZeD.Atoms.wrapText(r.text or "", T.fontF2, cw)
        return math.max(1, #lines) * (MM.fontH(T.fontF2) + T.px(3)) + T.px(8)
    end
    if r.kind == "tick" and #(r.control.options or {}) > 1 then
        local f2, cb = T.fontF2, T.checkboxSz
        local x0, lines = 0, 1
        for _, name in ipairs(r.control.options) do
            local tw = (tostring(name or "") ~= "") and (MM.textW(f2, tostring(name)) + T.px(6)) or 0
            if x0 + cb + tw > cw and x0 > 0 then x0 = 0; lines = lines + 1 end
            x0 = x0 + cb + tw + T.px(16)
        end
        return math.max(T.px(ROW_H), lines * (cb + T.px(10)) + T.px(12)) + (underLine(r) and MM.fontH(T.fontF1) or 0)
    end
    -- UI scale's stepped slider: the step names go under the track
    if r.zedStyle == "scale" then return T.px(ROW_H) + MM.fontH(T.fontF1) + T.px(6) end
    -- a row with a line under its name grows by that line
    if underLine(r) then return T.px(ROW_H) + MM.fontH(T.fontF1) + T.px(2) end
    return T.px(ROW_H)
end

-- A head that folds (r.onFold: the Looks screen's add-on details, ModSupport/SPNCC.lua; r.shut, r.count): a stop of its own in
-- reading order, where A or a click opens and shuts it. Left and right aren't its business: nudge answers no and the D-pad moves on.
function ZeD_MMOptions:foldRow(r)
    r.onFold()
    MM.clickSound()
end

-- returns whether the pointer is on it
function ZeD_MMOptions:drawFoldHead(r, rowId, x, y, w, focused)
    local T = ZeD.T
    local bleed, hh = T.px(11), T.px(HEAD_H)
    local id = self.kind .. ":" .. rowId .. ":fold"
    local hot = self:pctx().hot == id and not MM.gamepad()
    ZeD.Molecules.drawSectionHeader(self, x, y, w, tostring(r.text), r.count, not r.shut, hot, T.fontF1, true, bleed, hh, false,
        focused and { focus = MM.focusOpts() } or nil)
    self._hits[#self._hits + 1] = { id = id, x = self:getAbsoluteX() + x - bleed, y = self:getAbsoluteY() + y, w = w + bleed, h = hh,
        sound = true, fn = function() self:foldRow(r) end }
    return hot
end

-- the help band's "Default: X" for a row (ZeD's own options and the chords), and the column it takes at the right
local function defaultText(r)
    local chordDefault = r.kind == "chord" and ZeD.QuickChords.defaultName(r.chord) or nil
    local def = r.zedDefault or (r.control and r.control.zedDefaultNow and r.control.zedDefaultNow())   -- (the theme in use's)
    if (def and r.control) or chordDefault then
        return ZeD.tr("UI_ZeD_Options_DefaultIs", chordDefault or comboText(r.control, def))
    end
    return nil
end
local function defaultColW(dt, f2) return math.min(ZeD.T.px(240), MM.textW(f2, dt) + ZeD.T.px(26)) end

--- (QA OP31, Nov 27 2026) The most help lines any of these rows needs in a band w wide: worked out once for the
--- list, the width and the font (the rows list is kept while the page, Find and the groups stay), not each frame.
function ZeD_MMOptions:helpLinesFor(rows, w)
    local T = ZeD.T
    local f2 = T.fontF2
    local c = self._helpLines
    if c and c.rows == rows and c.w == w and c.f == f2 and c.s == T.px(100) and c.n == #rows then return c.lines end
    local most = 0
    for _, r in ipairs(rows) do
        if r.kind ~= "header" and r.kind ~= "note" and r.kind ~= "desc" then
            local ok, t = pcall(help, r)
            if ok and t and t ~= "" then
                local dt = defaultText(r)
                local hw = w - T.px(24) - (dt and defaultColW(dt, f2) or 0)
                local n = #ZeD.Atoms.wrapText(t, f2, hw)
                if n > most then most = n end
            end
        end
    end
    self._helpLines = { rows = rows, w = w, f = f2, s = T.px(100), n = #rows, lines = most }
    return most
end

-- The room before the first row and after the last one when it holds a control (punch 351): a box in it stands 6u
-- clear of the list's edge and of the help band's line. A heading or words have room of their own.
local function edgePad(r)
    if not r or r.kind == "header" or r.kind == "note" or r.kind == "desc" then return 0 end
    return ZeD.T.px(3)
end

--- The rows list and the help band. A window built on this one bends it through hooks:
--- noHelpBand / helpBandH, tagsW / drawRowTags, rowDisabled and drawHelp (Sandbox in game uses
--- most of them; the Looks window has no help band; the Sandbox and server windows dim rows).
function ZeD_MMOptions:drawRows(x, y, w, h, rows, page, finding)
    local T = ZeD.T
    local bs = T.borderS
    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
    UI.insetBox(self, x, y, w, h)
    -- the help band: three lines of the body font (two cut the longer ZeD tips short)
    -- (a window without help text has no band; one with its own band says how tall: Sandbox in game)
    -- (QA OP31, Nov 27 2026: at 1280x800 the longer ZeD tips ran past three lines and the rest was dropped with no
    -- mark. The band grows to the longest help on the rows shown, up to three tenths of the list's height; a help
    -- longer still ends its last line in an ellipsis.)
    local helpH = self.noHelpBand and 0 or (self.helpBandH and self:helpBandH()) or nil
    local helpLineH = MM.fontH(T.fontF2) + T.px(3)
    if not helpH then
        local most = math.max(3, math.floor(h * 0.3 / helpLineH))
        -- (the Options window only: the windows built on this one keep their three lines and their own help)
        local lines = optionsWin(self) and math.max(3, math.min(most, self:helpLinesFor(rows, w))) or 3
        helpH = math.max(T.px(HELP_H), T.px(14) + lines * helpLineH)
    end
    local vy, vh = y + T.px(1), h - helpH - T.px(2)
    local sbW = T.sp.scrollbarW
    local inner = w - T.px(2) - sbW
    local lw = math.floor(inner * (self.labelShare or LABEL_SHARE))   -- (a narrow host may ask for less: TIYL's ID record)
    local cx0 = x + T.px(1) + lw + T.px(12)
    -- (labelAbove: each name on a line of its own over its controls, which take the row's whole width: a box too
    -- narrow for a name column, This Is Your Life's ID record at 1280x800)
    local above = self.labelAbove and true or false
    if above then cx0 = x + T.px(26) end
    local tagsW = self.tagsW and self:tagsW() or 0   -- (room at the right for a row's tags: Sandbox in game)
    local cw = x + inner - T.px(10) - cx0 - tagsW
    -- layout pass
    local padT, padB = edgePad(rows[1]), edgePad(rows[#rows])
    local total = padT + padB
    local room, lineH = lw - T.px(26), MM.fontH(T.fontF2) + T.px(2)
    if above then room = inner - T.px(36) end
    for _, r in ipairs(rows) do
        r._above = above and not (r.kind == "header" or r.kind == "note" or r.kind == "desc" or r.kind == "chord") or nil
        r._lab = (not r._above) and labelLines(r, T.fontF2, room) or nil
        r._labX = r._lab and lineH or 0                     -- what the name's second line adds to the row
        if r._above then r._labX = lineH + T.px(2) end      -- (or the name's own line over the controls)
        r._h = self:rowHeight(r, (r.kind == "note" or r.kind == "desc") and (inner - T.px(24)) or cw) + r._labX
        total = total + r._h
    end
    self.scroll = math.max(0, math.min(self.scroll, math.max(0, total - vh)))
    self._list = { x = x, y = vy, w = w, h = vh }
    local gp = MM.gamepad()
    local f2 = T.fontF2
    local clip = { y = vy, h = vh }
    local focusRow = nil
    self:setStencilRect(x + T.px(1), vy, w - T.px(2), vh)
    local ry = vy - self.scroll + padT
    local idx = 0
    local hovered = nil
    local mx, my = getMouseX() - ax, getMouseY() - ay
    for i, r in ipairs(rows) do
        local rh = r._h
        local visible = ry + rh > vy and ry < vy + vh
        if r.kind == "header" then
            -- (the library's head claims its place in the window body: only a head wholly inside the list, so a
            -- half-scrolled one never leaves a hole above the pane)
            local whole = visible and ry + T.px(3) >= vy and ry + T.px(3) + T.px(HEAD_H) <= vy + vh
            if r.onFold then
                idx = idx + 1
                local fid = "orow:" .. idx
                self._specs[#self._specs + 1] = { id = fid, listRow = true, row = idx, col = 1, rowRef = r, ry = ry + self.scroll - vy, rh = rh,
                    fn = function() self:foldRow(r) end }
                local isFoc = gp and self.focusId == fid
                if isFoc then focusRow = r end
                if whole and self:drawFoldHead(r, "r" .. i, x + T.px(12), ry + T.px(3), inner - T.px(12), isFoc) then hovered = r end
            elseif whole then
                ZeD.Molecules.drawSectionHeader(self, x + T.px(12), ry + T.px(3), inner - T.px(12), tostring(r.text), nil, true, false, T.fontF1, false, T.px(11), T.px(HEAD_H), true)
            end
        elseif r.kind == "note" or r.kind == "desc" then
            if visible then
                local d = T.textDim
                local ly = ry + T.px(4)
                for _, l in ipairs(ZeD.Atoms.wrapText(r.text or "", f2, inner - T.px(24))) do
                    self:drawText(l, x + T.px(12), ly, d.r, d.g, d.b, d.a or 1, f2)
                    ly = ly + MM.fontH(f2) + T.px(3)
                end
            end
        else
            idx = idx + 1
            local rowId = "r" .. i
            local fid = "orow:" .. idx
            local off = needsOff(r)
            -- a dimmed row (waiting on another switch, or a game setting that does nothing with ZeD active) is no stop
            -- for the controller and takes no hover wash; its line underneath and the help line say why.
            -- Every dimmed row behaves the same.
            -- (noStop: a row that only tells something, no stop and no wash either: a mod's line on the Character window)
            local dimRow = off or (r.moot and true) or r.noStop or (self.rowDisabled and self:rowDisabled(r)) or false
            if not (off or r.moot or r.noStop) then
                -- (the list's ends belong to the first and the last row's stop: coming to it scrolls them in too)
                local e0, e1 = (i == 1) and padT or 0, (i == #rows) and padB or 0
                self._specs[#self._specs + 1] = { id = fid, listRow = true, row = idx, col = 1, rowRef = r, ry = ry + self.scroll - vy - e0, rh = rh + e0 + e1,
                    fn = function() self:activateRow(r) end }
            end
            local isFoc = gp and self.focusId == fid
            if isFoc then focusRow = r end
            if visible then
                local isHov = mx >= x and mx < x + inner and my >= ry and my < ry + rh and my >= vy and my < vy + vh
                    and not askedAlone(self)   -- (QA OP43, Nov 27 2026: under a question no row is live)
                if isHov then hovered = r end
                -- the row's wash: T.hover under the pointer, the controller's mark on the focused row (under the words)
                local onFocus = MM.rowLook(self, x + T.px(1), ry, inner, rh, false, isHov and not gp and not MM.ctx.open and not dimRow, isFoc)
                -- the changed dot, the label
                local lx = x + T.px(12)
                if self:isChanged(r) then
                    local dsz = T.px(7)
                    ZeD.Atoms.drawStatusDot(self, lx, ry + math.floor((T.px(ROW_H) - dsz) / 2), T.accent, dsz)
                end
                lx = lx + T.px(14)
                local tc = T.text
                if self.rowDisabled and self:rowDisabled(r) then tc = T.textDim end   -- (Sandbox: an option that does nothing now)
                if r.moot or off then tc = T.textDim end
                if onFocus then tc = T.textOnFocus end
                local label = rowLabel(r)   -- ZeD's own options: read at draw time (test language)
                local PG = ZeD.PadGlyphs
                if r.kind == "chord" and PG and PG.set() then
                    -- a quick action chord's name is its two buttons, as ZeD's pictures (ZeD_PadGlyphs)
                    local b, f = chordParts(r.chord)
                    local k = PG.k(MM.fontH(f2))
                    local gx = lx + PG.draw(self, { b }, lx, ry, T.px(ROW_H), k) + T.px(4)
                    self:drawText("+", gx, ry + math.floor((T.px(ROW_H) - MM.fontH(f2)) / 2), T.textDim.r, T.textDim.g, T.textDim.b, T.textDim.a or 1, f2)
                    PG.draw(self, { f }, gx + MM.textW(f2, "+") + T.px(4), ry, T.px(ROW_H), k)
                    label = ""
                elseif r.kind == "chord" then
                    label = r.chord:gsub("%+", " + ")
                end
                local ly = ry + math.floor((T.px(ROW_H) - MM.fontH(f2)) / 2)
                if r._above then ly = ry + T.px(3) end
                if r._lab then
                    -- a name too long for its column: on two lines, the row grown by the second
                    self:drawText(r._lab[1], lx, ly, tc.r, tc.g, tc.b, tc.a or 1, f2)
                    self:drawText(r._lab[2], lx, ly + r._labX, tc.r, tc.g, tc.b, tc.a or 1, f2)
                else
                    self:drawText(ZeD.Atoms.truncateText(label, f2, room), lx, ly, tc.r, tc.g, tc.b, tc.a or 1, f2)
                end
                -- the line under the name (Does nothing with ZeD active / Only ... / Game: where it lives)
                local ul = underLine(r)
                if ul then
                    local f1 = T.fontF1
                    local uc = onFocus and T.textOnFocus or T.textDim
                    local uy = ry + T.px(ROW_H) - T.px(6) + r._labX
                    local ux = lx
                    if r.moot then   -- (a warning square, the words in the default dim)
                        ZeD.Atoms.drawStatusDot(self, lx, uy + math.floor((MM.fontH(f1) - T.px(6)) / 2), T.warning, T.px(6))
                        ux = lx + T.px(12)
                    end
                    self:drawText(ZeD.Atoms.truncateText(ul, f1, lw - T.px(26) - (ux - lx)), ux, uy, uc.r, uc.g, uc.b, uc.a or 1, f1)
                end
                -- (the control keeps to the name's first line when the name takes two)
                local crh = (r.kind == "tick" and #(r.control.options or {}) > 1) and T.px(ROW_H) or (ul and T.px(ROW_H) or (rh - r._labX))
                -- a setting that does nothing with ZeD active: its control drawn, dimmed, and inert
                self._inert = (r.moot or off) and true or false
                if r._above then
                    self:drawControl(r, cx0, ry + r._labX, cw, rh - r._labX, rowId, clip)
                else
                    self:drawControl(r, cx0, ry, cw, crh, rowId, clip)
                end
                self._inert = false
                if self.drawRowTags then self:drawRowTags(r, x + inner - T.px(10), ry, crh) end
                if (r.moot or off) and not self.onArt then   -- (on a mod's art, onArt, no veil of ZeD's surface)
                    -- dim just the control (a drop-down's box, a bar and its number, else the row's control area)
                    local dw = cw
                    if r.kind == "combo" then dw = math.min(T.px(COMBO_W), cw)
                    elseif r.kind == "volume" or r.kind == "slider" then dw = math.min(T.px(COMBO_W) + T.px(50), cw) end
                    local s1 = T.surf1
                    self:drawRect(cx0 - T.px(2), ry + T.px(2), dw + 2 * T.px(2), crh - 2 * T.px(2), 1 - T.disabledAlpha, s1.r, s1.g, s1.b)
                end
            end
        end
        ry = ry + rh
    end
    self:clearStencilRect()
    -- the scroll bar
    if total > vh then
        local sx = x + w - T.px(1) - sbW
        MM.scrollBar(self, self.kind .. ":track", sx, vy, sbW, vh, self.scroll, total, function(v) self.scroll = v end)
    end
    if #rows == 0 and finding then
        ZeD.Molecules.drawEmptyLine(self, x + T.px(12), vy + T.px(8), w - T.px(24), ZeD.tr("UI_ZeD_Options_NoMatch"))
    end
    -- the help band: the option under the pointer (or the controller's)
    if helpH == 0 then return end
    local hy = y + h - helpH
    ZeD.Surface.fill(self, x + T.px(1), hy, w - 2 * T.px(1), helpH - T.px(1), "surf2")
    ZeD.Atoms.drawDividerH(self, x, hy, w, true)
    local hr = self._cellRow or focusRow or ((not MM.ctx.open and not self._palette) and hovered or nil)   -- (_cellRow: a row edited in place)
    if self.drawHelp then self:drawHelp(x, hy, w, helpH, hr); return end   -- (a window with its own band: Sandbox in game)
    local htext = hr and help(hr) or nil
    if hr and not htext and self:isChanged(hr) then htext = self.changedNote and MM.optionGroups.text(self.changedNote) or ZeD.tr("UI_ZeD_Options_ChangedNote") end
    -- ZeD's own options: their default in a column at the right of the band
    local dcol = 0
    local dt = hr and defaultText(hr) or nil
    if dt then
        dcol = defaultColW(dt, f2)
        local dx = x + w - T.px(1) - dcol
        local bd, d = T.border, T.textDim
        self:drawRect(dx, hy + T.px(7), T.px(1), helpH - 2 * T.px(7), bd.a or 1, bd.r, bd.g, bd.b)
        -- QA's visual audit B5, Nov 20 2026: the default was cut to one line with free lines under it; it now
        -- wraps down the column, as many lines as the band holds (the last one cut short if it still runs over)
        local dlh = MM.fontH(f2) + T.px(3)
        local dmax = math.max(1, math.floor((helpH - 2 * T.px(8) + T.px(3)) / dlh))
        local dls = ZeD.Atoms.wrapText(dt, f2, dcol - T.px(24))
        local dly = hy + T.px(8)
        for k, l in ipairs(dls) do
            if k > dmax then break end
            local lt = l
            if k == dmax and #dls > dmax then lt = ZeD.Atoms.truncateText(l .. " " .. dls[k + 1], f2, dcol - T.px(24)) end
            self:drawText(lt, dx + T.px(12), dly, d.r, d.g, d.b, d.a or 1, f2)
            dly = dly + dlh
        end
    end
    if htext then
        local tc = T.text
        local ly = hy + T.px(8)
        local hw = w - T.px(24) - dcol
        local hls = ZeD.Atoms.wrapText(htext, f2, hw)
        local hmax = math.max(1, math.floor((helpH - T.px(14)) / helpLineH))   -- (QA OP31, Nov 27 2026: as many as the band holds)
        for k, l in ipairs(hls) do
            if k > hmax then break end
            local lt = l
            if k == hmax and #hls > hmax then lt = ZeD.Atoms.truncateText(l .. " " .. hls[k + 1], f2, hw) end   -- (cut: an ellipsis)
            self:drawText(lt, x + T.px(12), ly, tc.r, tc.g, tc.b, tc.a or 1, f2)
            ly = ly + helpLineH
        end
    end
end

-- POP-UPS -------------------------------------------------------------------------

--- A drop-down's choices as a pop-up at anchor; UI scale's steps too big for this screen are
--- dimmed and skipped (the Mods window borrows this as its own openCombo).
function ZeD_MMOptions:openCombo(r, anchor)
    local c = r.control
    if c.disabled then return end
    local items = {}
    for i = 1, #(c.options or {}) do
        local t = comboText(c, i)
        items[#items + 1] = { text = (i == c.selected) and (t .. "  " .. string.char(171)) or t, fn = function() setCombo(c, i) end,
                              disabled = stepOff(c, i) or nil }   -- (UI scale: a step too big for this screen)
    end
    MM.openPopup("combo", items, anchor, false)
    -- (the live rows the controller walks: the steps too big for this screen come last and are skipped)
    local live = 0
    for i = 1, #items do if not items[i].disabled then live = live + 1 end end
    MM.ctx.dropFocus = math.max(1, math.min(c.selected or 1, live))
    -- a long list opens with its current value in view
    MM.ctx.dropScroll = math.max(0, ((c.selected or 1) - 4) * ZeD.T.px(26))
end

-- QUICK ACTION CHORDS (ZeD_QuickChords): a row per
-- chord; A opens the wheels' actions as a drop list, X clears it.
-- The wheels' actions, a drop list item each, under its wheel's name; None first
function ZeD_MMOptions:openChord(r, anchor)
    local Qc = ZeD.QuickChords
    local p = getSpecificPlayer(0)
    local items = { { text = ZeD.tr("UI_ZeD_Chord_None"), fn = function() Qc.clear(r.chord); MM.clickSound() end } }
    local cur = Qc.get(r.chord)
    local focus = 1
    if not p then
        items[#items + 1] = "-"
        items[#items + 1] = { text = ZeD.tr("UI_ZeD_Chord_LoadGame"), disabled = true }
    else
        for _, wheel in ipairs(Qc.catalog(p, 0)) do
            items[#items + 1] = "-"
            items[#items + 1] = { text = ZeD.textCase(wheel.title), disabled = true }
            for _, a in ipairs(wheel.actions) do
                local t = a.text
                if a.path == cur then t = t .. "  " .. string.char(171); focus = #items + 1 end
                items[#items + 1] = { text = t, fn = function() Qc.set(r.chord, a.path, a.words); MM.clickSound() end }
            end
        end
    end
    MM.openPopup("combo", items, anchor, false)
    -- (the live rows the controller walks: None and the actions; the one in use in view)
    local live = 0
    for i = 1, focus do local it = items[i]; if type(it) == "table" and not it.disabled then live = live + 1 end end
    MM.ctx.dropFocus = math.max(1, live)
    MM.ctx.dropScroll = math.max(0, (focus - 5) * ZeD.T.px(26))
end

-- vanilla's palette as a pop-up of swatches (a ZeD drop with colour rows would not read)
function ZeD_MMOptions:openPalette(r, anchor)
    -- (Nov 15 2026, punch list 238: the controller's cursor in the palette starts on the color in use)
    -- (QA OP33, Nov 27 2026: a stored color off the 84 swatches left the cursor on swatch 1 and no frame drawn: the
    -- nearest swatch takes both, so the pad starts beside the color in use)
    local at = 1
    local cur = r and r.control and r.control.backgroundColor
    if cur then
        local best = nil
        for i, code in ipairs(PALETTE) do
            local col = paletteColor(code)
            local dr, dg, db = (cur.r or 0) - col.r, (cur.g or 0) - col.g, (cur.b or 0) - col.b
            local d = dr * dr + dg * dg + db * db
            if not best or d < best then best = d; at = i end
        end
    end
    self._palette = { row = r, anchor = anchor, at = at, near = at }
    MM.clickSound()
end

-- the palette's grid: 14 swatches to a line (render draws it so)
local PAL_COLS = 14

-- Nov 15 2026, punch list 238: the D-pad walks the open palette as a grid, a swatch at a time
-- left and right, a line at a time up and down; it stops at the edges
function ZeD_MMOptions:paletteDir(dir)
    local p = self._palette
    local n = #PALETTE
    local i = p.at or 1
    local j = i
    if dir == "left" then j = math.max(1, i - 1)
    elseif dir == "right" then j = math.min(n, i + 1)
    elseif dir == "up" then if i - PAL_COLS >= 1 then j = i - PAL_COLS end
    elseif i + PAL_COLS <= n then j = i + PAL_COLS end
    if j ~= i then p.at = j; MM.hoverSound() end
end

-- A with the palette open picks the swatch under the controller's cursor; else the focused stop
function ZeD_MMOptions:joyA()
    local p = self._palette
    if p then
        local code = PALETTE[p.at or 1]
        if code then self:pickColor(paletteColor(code)) end
        return
    end
    -- (punch list 261: while "Keep these display settings?" is up only its answers take A)
    -- (QA OP43, Nov 27 2026: so for every question of the Options window: A off an answer lands on its safe one)
    -- (written out here, not through the helpers above: pad_type_sim reads this function on its own)
    local fA = tostring(self.focusId or "")
    local onA = string.find(fA, "^confirm:") ~= nil or fA == "field:band"
    if (self.confirm == "monitor" or (self.confirm and (self.kind == "options" or self.kind == "options_ig" or self.kind == "sandbox_ig"))) and not onA then
        self.focusId = SAFE_ANSWER[self.confirm] or "confirm:yes"
        return
    end
    ZeD_MMWindow.joyA(self)
end

function ZeD_MMOptions:pickColor(col)
    local p = self._palette
    self._palette = nil
    if not p then return end
    local c = p.row.control
    c.backgroundColor = { r = col.r, g = col.g, b = col.b, a = 1 }
    local o = mo()
    if o and p.row.opt then o.gameOptions:onChange(p.row.opt) end
    MM.clickSound()
end

-- the palette draws over the window (in render, after the rows)
local _render = ZeD_MMOptions.render
function ZeD_MMOptions:render()
    _render(self)
    if MM.debugHits and self.inGame then MM.drawHitOverlay(self, { self }) end   -- (the click-audit overlay; at the menu the desk's glass draws it)
    local p = self._palette
    if not p then return end
    local T = ZeD.T
    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
    local cell, pad = T.px(20), T.px(7)   -- (pad: the swatches 6u clear of the frame)
    local cols, rowsN = 14, 6
    local pw, ph = cols * cell + 2 * pad, rowsN * cell + 2 * pad
    local px = math.min(p.anchor.x - ax, self.width - pw - T.px(8))
    local py = p.anchor.y - ay + p.anchor.h + T.px(4)
    if py + ph > self.height - T.px(8) then py = p.anchor.y - ay - ph - T.px(4) end
    local s1, bs = T.surf1, T.borderS
    ZeD.Atoms.drawHardShadow(self, px, py, pw, ph)
    self:drawRect(px, py, pw, ph, 1, s1.r, s1.g, s1.b)
    ZeD.Atoms.frame(self, px, py, pw, ph, bs)
    local cur = p.row.control.backgroundColor or {}
    -- the pop-up's frame takes a click itself (nothing happens), so it never reaches the row under it
    self._hits[#self._hits + 1] = { id = self.kind .. ":pal", x = ax + px, y = ay + py, w = pw, h = ph }
    for i, code in ipairs(PALETTE) do
        local col = paletteColor(code)
        local cx = px + pad + ((i - 1) % cols) * cell
        local cy = py + pad + math.floor((i - 1) / cols) * cell
        self:drawRect(cx + T.px(1), cy + T.px(1), cell - 2 * T.px(1), cell - 2 * T.px(1), 1, col.r, col.g, col.b)
        local isCur = i == p.near   -- (the swatch in use, or the nearest one to it: QA OP33, Nov 27 2026)
        if isCur or self:pctx().hot == self.kind .. ":pal:" .. i then
            ZeD.Atoms.frame(self, cx, cy, cell, cell, T.text)
        end
        -- (Nov 15 2026, punch list 238: the controller's cursor, a 2u frame)
        if MM.gamepad() and i == (p.at or 1) then ZeD.Atoms.frame(self, cx, cy, cell, cell, T.textHead, 1, T.px(2)) end
        self._hits[#self._hits + 1] = { id = self.kind .. ":pal:" .. i, x = ax + cx, y = ay + cy, w = cell, h = cell, fn = function() self:pickColor(col) end }
    end
    -- anywhere else closes it
    self._paletteRect = { x = ax + px, y = ay + py, w = pw, h = ph }
    MM.palShown(self, "palette:" .. tostring(self.kind))   -- (ZeD.Popups: not drawn, it shuts)
end

-- ACTIVATING A ROW (A on a controller; on the keyboard Return is Apply, see keyOther) ---------------
--- A row's main action: ZeD setup's controls step to their next choice, a drop-down or the
--- palette opens, a tick flips, a key starts binding, a chord opens its list. A moot row, or one
--- waiting on another switch, does nothing.
function ZeD_MMOptions:activateRow(r)
    if r.moot or needsOff(r) then return end   -- does nothing with ZeD active, or waits on another switch: inert here too
    local c = r.control
    if r.kind == "combo" and r.zedStyle then
        -- ZeD setup's switches, swatches and slider: the next choice (an on/off flips)
        local n = #(c.options or {})
        if n > 0 and not c.disabled then
            -- (UI scale: off steps are skipped, so past the last step that fits it wraps to Auto)
            local nx = nextOn(c, c.selected or 1, 1, true) or 1
            setCombo(c, nx); MM.clickSound()
        end
    elseif r.kind == "combo" then
        local anchor = { x = self:getAbsoluteX() + self.width / 2, y = self:getAbsoluteY() + self.height / 3, w = ZeD.T.px(COMBO_W), h = ZeD.T.px(24) }
        self:openCombo(r, anchor)
    elseif r.kind == "tick" then
        local i = self._tickCol or 1
        setTick(c, i, not (c.selected[i] == true)); MM.clickSound()
    elseif r.kind == "key" then self:startCapture(r.entry)
    elseif r.kind == "button" then if c.onclick then c.onclick(c.target, c) end
    elseif r.kind == "color" then self:openPalette(r, { x = self:getAbsoluteX() + self.width / 2, y = self:getAbsoluteY() + self.height / 3, w = 10, h = 10 })
    elseif r.kind == "text" then self:editText(r)
    elseif r.kind == "special" then self:openVanillaController(self:pages()[self.pageIdx])
    elseif r.kind == "custom" then if r.activate then r.activate() end
    elseif r.kind == "chord" then
        self:openChord(r, { x = self:getAbsoluteX() + self.width / 2, y = self:getAbsoluteY() + self.height / 4, w = math.floor(ZeD.T.px(COMBO_W) * 1.6), h = ZeD.T.px(24) })
    end
end

--- Left / right change a value in place (combo: previous / next; volume / slider: a step; a
--- row of ticks: which tick). True when the row took the press, so the D-pad does not move on.
function ZeD_MMOptions:nudge(r, dir)
    if r.moot or needsOff(r) then return true end
    local c = r.control
    if r.kind == "combo" then
        local n = #(c.options or {})
        local i = nextOn(c, c.selected or 1, dir, false)   -- (off steps skipped; stops at the ends)
        if i and i ~= c.selected then setCombo(c, i); MM.hoverSound() end
        return true
    elseif r.kind == "volume" then
        local v = math.max(0, math.min(volumeMax(c), (c.volume or 0) + dir))
        if v ~= c.volume then c:setVolume(v); MM.hoverSound() end
        return true
    elseif r.kind == "slider" then
        c:setCurrentValue((c.currentValue or 0) + dir * (c.stepValue or 1)); MM.hoverSound()
        return true
    elseif r.kind == "tick" and #(c.options or {}) > 1 then
        self._tickCol = math.max(1, math.min(#c.options, (self._tickCol or 1) + dir))
        return true
    elseif r.kind == "stepper" then
        local b = (dir < 0) and r.minus or r.plus
        if b.enable ~= false and b.onclick then b.onclick(b.target, b); MM.hoverSound() end
        return true
    end
    return false
end

-- ZeD setup's DEFAULTS: every one of ZeD's own options back on the item it starts on (the game
-- settings below them are the game's, left alone). Like any change here it waits for Apply.
function ZeD_MMOptions:zedSetupRows()
    for _, p in ipairs(self:pages()) do if p.setup then return self:rowsFor(p) end end
    return {}
end
-- (QA's visual noise audit, Nov 20 2026) ZeD's options with no row on ZeD setup now (ZeD_MainMenuOptionGroups'
-- G.SETUP_HIDDEN and the rows hidden for now): Defaults puts them back too, as it did while they had rows
function ZeD_MMOptions:zedHiddenOpts()
    self:zedSetupRows()   -- (builds the groups when they are stale)
    local gc = self._groupCache
    return (gc and gc.rows and gc.rows.zedHidden) or {}
end
local function hiddenOff(o)
    local el = o and o.element
    return el ~= nil and o.zedDefault ~= nil and not el.disabled and el.selected ~= o.zedDefault
end
function ZeD_MMOptions:zedOffDefault()
    for _, r in ipairs(self:zedSetupRows()) do
        if r.zedDefault and not r.zedNoReset and r.control and r.control.selected ~= r.zedDefault then return true end   -- (Style is left out)
        if r.kind == "chord" and not ZeD.QuickChords.isDefault(r.chord) then return true end
        if r.control and r.control.zedOffDefault and r.control.zedOffDefault() then return true end   -- (the screens' check boxes, See-through)
    end
    for _, o in ipairs(self:zedHiddenOpts()) do if hiddenOff(o) then return true end end
    return false
end
function ZeD_MMOptions:zedDefaults()
    -- (QA B10-1) a Style pick this visit kept picks for Full to bring back: Defaults sets every addition to its default,
    -- so those picks must not come back later
    if ZeD.Settings and ZeD.Settings.forgetLiteFrom then ZeD.Settings.forgetLiteFrom() end
    for _, r in ipairs(self:zedSetupRows()) do
        local c = r.control
        if r.zedDefault and not r.zedNoReset and c and not c.disabled and c.selected ~= r.zedDefault then setCombo(c, r.zedDefault) end   -- (Style is left out: Lite stays Lite)
        if c and c.zedResetDefault then c.zedResetDefault() end   -- (the screens' check boxes: every one ZeD's; See-through: every theme's)
        if r.kind == "chord" then ZeD.QuickChords.reset(r.chord) end   -- (OP24, Nov 27 2026: like the rows, it waits for Apply)
    end
    for _, o in ipairs(self:zedHiddenOpts()) do
        if hiddenOff(o) then setCombo(o.element, o.zedDefault) end
    end
end

-- A MOD'S DEFAULTS (punch 303) ------------------------------------------------------
-- The game keeps no mod setting's default (only a key's), so each option's value is noted
-- the first time it is seen before the game reads ModOptions.ini (PZAPI.ModOptions:load),
-- that is, before the file's values go in. Keys are left alone (the key row's own question
-- has Default); an option the mod turned off is left as it is.
local function noteOne(opt)
    local t = opt.type
    if t == "multipletickbox" then
        local v = {}
        for i, e in ipairs(opt.values or {}) do v[i] = (type(e) == "table" and e.value) and true or false end
        return v
    elseif t == "combobox" then return opt.selected
    elseif t == "tickbox" or t == "slider" or t == "textentry" then return opt.value
    elseif t == "colorpicker" and type(opt.color) == "table" then
        local c = opt.color
        return { r = c.r, g = c.g, b = c.b, a = c.a }
    end
    return nil
end
local function noteModDefaults()
    local MO = PZAPI and PZAPI.ModOptions
    if not (MO and type(MO.load) == "function") or MO._zedDefWrap then return end
    MO._zedDefWrap = true
    local orig = MO.load
    MO.load = function(...)
        -- (each option once: one a mod adds later is noted at the next load, still before the file's value)
        for _, o in ipairs(MO.Data or {}) do
            for _, opt in ipairs(o.data or {}) do
                if not opt.zedDefSeen then opt.zedDefSeen = true; opt.zedDef = noteOne(opt) end
            end
        end
        return orig(...)
    end
end
noteModDefaults()
ZeD_MMOptions.noteModDefaults = noteModDefaults

-- is this option off its default (zedDef), as its control stands now?
local function modOptOff(o)
    local el, d, t = o.element, o.zedDef, o.type
    if el == nil or d == nil or el.disabled then return false end
    if t == "tickbox" then return ((el.selected and el.selected[1]) and true or false) ~= (d and true or false)
    elseif t == "multipletickbox" then
        for i, v in ipairs(d) do if ((el.selected and el.selected[i]) and true or false) ~= v then return true end end
        return false
    elseif t == "combobox" then return el.selected ~= d
    elseif t == "slider" then return el.getCurrentValue and el:getCurrentValue() ~= d
    elseif t == "textentry" then return el.getText and el:getText() ~= tostring(d)
    elseif t == "colorpicker" then
        local c = el.backgroundColor
        return c ~= nil and (c.r ~= d.r or c.g ~= d.g or c.b ~= d.b)
    end
    return false
end
local function modOptReset(self, r, o)
    local el, d, t = o.element, o.zedDef, o.type
    if t == "tickbox" then setTick(el, 1, d and true or false)
    elseif t == "multipletickbox" then for i, v in ipairs(d) do if ((el.selected and el.selected[i]) and true or false) ~= v then setTick(el, i, v) end end
    elseif t == "combobox" then setCombo(el, d)
    elseif t == "slider" then el:setCurrentValue(d)
    elseif t == "textentry" then
        el:setText(tostring(d))
        if el.onTextChange then el.onTextChange(el) end   -- (as the band's Set: the game marks it changed)
    elseif t == "colorpicker" then
        local c = el.backgroundColor
        c.r, c.g, c.b = d.r, d.g, d.b
        local mo0 = mo()
        if mo0 and mo0.gameOptions and r.opt then mo0.gameOptions:onChange(r.opt) end
    end
end
--- Any of this mod's settings off what the mod first gave it?
function ZeD_MMOptions:modOffDefault(m)
    for _, e in ipairs((m and m.opts) or {}) do if modOptOff(e.o) then return true end end
    return false
end
--- This mod's settings back to their defaults (they wait for Apply, as every change does).
function ZeD_MMOptions:modDefaults(m)
    for _, e in ipairs((m and m.opts) or {}) do
        if modOptOff(e.o) then pcall(modOptReset, self, e.r, e.o) end
    end
end
--- Any of this mod's settings changed since the window opened? (the page list's dot)
function ZeD_MMOptions:modChanged(m)
    for _, r in ipairs((m and m.rows) or {}) do if self:isChanged(r) then return true end end
    return false
end

-- THE STRIP -----------------------------------------------------------------------
function ZeD_MMOptions:buildStrip(stripY, stripH, w)
    local T = ZeD.T
    local row = 1000
    local discardWord = ZeD.tr("UI_ZeD_MMWord_DiscardChanges")   -- (one wording everywhere, and it is the danger answer)
    if self.confirm == "back" or self.confirm == "discard" then
        -- (Back with changes asks: Keep editing, Discard changes or Apply, which applies and closes; KISS #33)
        local n = self:changedCount()
        local ask = (n == 1) and ZeD.tr("UI_ZeD_Options_AskDiscardOne") or ZeD.tr("UI_ZeD_Options_AskDiscardMany", math.max(n, 1))
        local go = (self.confirm == "back") and function() self:discard() end or function() self:discardStay() end
        local answers = {
            { "confirm:no", ZeD.tr("UI_ZeD_MMWord_KeepEditing"), function() self:setConfirm(false) end, "default", false, ZeD.tr("UI_ZeD_MMHelp_KeepEditing") },
            { "confirm:yes", discardWord, go, "danger", false, ZeD.tr("UI_ZeD_MMHelp_DiscardChanges") } }
        -- (KISS #33: Back's question offers Apply as its main answer, as the Mods screen offers Keep: it applies and
        -- closes. The footer's Discard question stays two answers: Apply is right there beside it.)
        if self.confirm == "back" then
            answers[#answers + 1] = { "confirm:apply", getText("UI_btn_apply"), function() self:apply(true) end, "primary", false, ZeD.tr("UI_ZeD_MMHelp_Apply") }
        end
        UI.stripSpecs(self, stripY, w, row, {}, answers, ask)
    elseif self.confirm == "monitor" then
        local left = math.max(0, math.ceil(((self._monitorUntil or 0) - MM.now()) / 1000))
        if left <= 0 then self:answerMonitor(false, true); return self:buildStrip(stripY, stripH, w) end
        local ask = (left == 1) and ZeD.tr("UI_ZeD_Options_AskMonitorOne") or ZeD.tr("UI_ZeD_Options_AskMonitorMany", left)
        UI.stripSpecs(self, stripY, w, row, {}, {
            { "confirm:no", getText("UI_btn_cancel"), function() self:answerMonitor(false) end, "default", false, ZeD.tr("UI_ZeD_MMHelp_MonitorBack") },
            { "confirm:yes", getText("ContextMenu_Keep"), function() self:answerMonitor(true) end, "primary", false, ZeD.tr("UI_ZeD_MMHelp_MonitorKeep") } }, ask)
    elseif self.confirm == "restart" then
        UI.stripSpecs(self, stripY, w, row, {}, { { "confirm:yes", ZeD.tr("UI_Ok"), function() self:answerRestart() end, "primary" } },
            MM.ui.plain(getText("UI_restart_game_to_apply")), true, T.warning)
    elseif self.confirm == "key" then
        local e = self._keyEntry
        local ask = ZeD.tr("UI_ZeD_Options_AskKey", (e and e.txt and labelText(e.txt) or ZeD.tr("UI_ZeD_Options_AskKeyIt")))
        UI.stripSpecs(self, stripY, w, row, {}, {
            { "confirm:clear", ZeD.tr("UI_ZeD_Options_NoKey"), function() self:clearKey() end },
            { "confirm:default", ZeD.tr("UI_ZeD_Options_KeyDefault"), function() self:defaultKey() end },
            { "confirm:no", getText("UI_btn_cancel"), function() self:stopCapture(); self:setConfirm(false) end } }, ask, true)
    elseif self.confirm == "dup" then
        local d = self._dup
        local other = d and d.others[1] and d.others[1].txt and labelText(d.others[1].txt) or ""
        local fake = d and { keyCode = d.key, shift = d.shift, ctrl = d.ctrl, alt = d.alt } or nil
        UI.stripSpecs(self, stripY, w, row, {}, {
            { "confirm:no", getText("UI_btn_cancel"), function() self._dup = nil; self:setConfirm(false) end },
            { "confirm:both", getText("UI_optionscreen_KeybindKeep"), function() self:answerDup(false) end },
            { "confirm:yes", ZeD.tr("UI_ZeD_Options_TakeIt"), function() self:answerDup(true) end, "primary" } },
            ZeD.tr("UI_ZeD_Options_AskDup", keyLabel(fake), other))
    elseif self.confirm == "text" then
        local ask = ZeD.tr("UI_ZeD_Options_AskValue")
        local fx = UI.stripSpecs(self, stripY, w, row, {}, {
            { "confirm:no", getText("UI_btn_cancel"), function() self:setConfirm(false) end },
            { "confirm:yes", ZeD.tr("UI_ZeD_Options_Set"), function() self:commitText() end, "primary" } }, ask, true)
        local firstBtn = w
        for _, b in ipairs(self._specs) do if b.row == row then firstBtn = math.min(firstBtn, b.x) end end
        local fh = T.px(24)
        local fy, fw = stripY + math.floor((stripH - fh) / 2), math.max(T.px(80), firstBtn - T.px(12) - fx)
        UI.styleEntry(self.field, fx, fy, fw, fh)
        -- the controller's stop on it, left of the buttons: A opens the pad keyboard (punch list 252)
        if UI.fieldStop then UI.fieldStop(self, self.field, "field:band", fx, fy, fw, fh, row, 0) end
    else
        -- Back (| Defaults on ZeD setup) | Discard changes, Apply (Apply keeps the window open)
        local changed = self:anyChanged()
        local lefts = { { "back", getText("UI_btn_back"), function() self:back() end } }
        local pg = self:pages()[self.pageIdx]
        if pg and pg.setup and tostring(self.find:getInternalText() or "") == "" then
            lefts[2] = { "defaults", ZeD.tr("UI_ZeD_Options_Defaults"), function() self:zedDefaults() end, "default", not self:zedOffDefault() }
        elseif pg and pg.sub and tostring(self.find:getInternalText() or "") == "" then
            -- (punch 303) a mod's own Defaults: that mod's settings back to what the mod first gave them
            local m = pg.mod
            lefts[2] = { "defaults", ZeD.tr("UI_ZeD_Options_Defaults"), function() self:modDefaults(m) end, "default", not self:modOffDefault(m) }
        end
        UI.stripSpecs(self, stripY, w, row, lefts,
            { { "discard", discardWord, function() self:askDiscard() end, "default", not changed },
              { "apply", getText("UI_btn_apply"), function() self:apply(false) end, "primary", not changed } })
    end
end

-- POINTER (in game the window has its own; at the menu the desk's) ---------------------
--- Each update: a press outside the open palette closes it; in game the window runs its own pointer.
function ZeD_MMOptions:update()
    -- (punch list 261: the 20-second revert runs here too, not only while the band draws, so a window hidden or
    -- covered meanwhile still puts the old display settings back on time)
    if self.confirm == "monitor" and MM.now() >= (self._monitorUntil or 0) then self:answerMonitor(false, true) end
    -- a click outside the open palette closes it
    local down = ZeD.MouseTick.down()   -- (update() runs every 100 ms: ZeD_MouseTick.lua)
    if self._palette and down and not self._palDown then
        local r = self._paletteRect
        local mx, my = getMouseX(), getMouseY()
        if r and not (mx >= r.x and mx < r.x + r.w and my >= r.y and my < r.y + r.h) then self._palette = nil end
    end
    self._palDown = down
    ZeD_MMWindow.update(self)
    -- The game runs update() on hidden children too (UIElement.update checks only enabled). The in-game
    -- Options and Sandbox windows share MM.ctx, so a hidden one would take each press before the shown one.
    if self.inGame and self:isVisible() then
        local drop = MM.igDrop
        MM.pointer(MM.ctx, drop and { drop, self } or { self })
        local open = MM.ctx.open ~= nil
        if drop and drop:isVisible() ~= open then drop:setVisible(open) end
    end
end

-- CONTROLLER + KEYS ------------------------------------------------------------------
function ZeD_MMOptions:focusedRow()
    for _, b in ipairs(self._specs or {}) do if b.id == self.focusId and b.rowRef then return b.rowRef, b end end
    return nil
end

function ZeD_MMOptions:joyDir(dir)
    if self._palette then self:paletteDir(dir); return end
    -- (punch list 261: while "Keep these display settings?" is up the D-pad stays on its answers: it can't wander to
    -- an option, the menu bar or the desk and leave the 20-second revert behind)
    -- (QA OP43, Nov 27 2026: every question of the Options window keeps the D-pad on its answers, not only this one)
    -- (written out here, not through the helpers above: pad_type_sim reads this function on its own)
    if self.confirm == "monitor" or (self.confirm and (self.kind == "options" or self.kind == "options_ig" or self.kind == "sandbox_ig")) then
        local function onA() local f = tostring(self.focusId or ""); return string.find(f, "^confirm:") ~= nil or f == "field:band" end
        local was = self.focusId
        local wasOn = onA()
        if dir == "left" or dir == "right" then ZeD_MMWindow.joyDir(self, dir) end
        if not onA() then
            self.focusId = wasOn and was or (SAFE_ANSWER[self.confirm] or "confirm:yes")
        end
        self._edge = nil
        return
    end
    if dir == "left" or dir == "right" then
        local r = self:focusedRow()
        if r and self:nudge(r, dir == "left" and -1 or 1) then return end
    end
    ZeD_MMWindow.joyDir(self, dir)
    self._tickCol = 1
    local _, b = self:focusedRow()
    if b then
        local vh = self._list and self._list.h or 0
        if b.ry < self.scroll then self.scroll = b.ry
        elseif b.ry + b.rh > self.scroll + vh then self.scroll = b.ry + b.rh - vh end
    end
end
function ZeD_MMOptions:joyB()
    if self._palette then self._palette = nil; return end
    if self.confirm == "key" then self:stopCapture(); self:setConfirm(false); return end
    -- (punch list 261: B answers "Keep these display settings?" No, as Escape does: the old settings come back.
    -- It used to fall through to Back, which skipped the question and kept the new ones.)
    if self.confirm == "monitor" then MM.clickSound(); self:answerMonitor(false); return end
    if self.confirm == "restart" then MM.clickSound(); self:answerRestart(); return end
    if self.confirm then self:setConfirm(false); return end
    self:back()
end
-- X: on a quick action chord, clears it (ZeD_QuickChords); else Discard, when there is something to discard
function ZeD_MMOptions:joyX()
    local r = (not self.confirm) and self:focusedRow()
    if r and r.kind == "chord" then ZeD.QuickChords.clear(r.chord); MM.clickSound(); return end
    if not self.confirm and self:anyChanged() then self:askDiscard() end
end
function ZeD_MMOptions:joyY() if not self.confirm and self:anyChanged() then self:apply(false) end end
--- LB / RB: the previous or next page, wrapping round; Find's words are cleared.
function ZeD_MMOptions:joyBumper(dir)
    if self.confirm then return end
    local pages = self:pages()
    local n = #pages
    local i = self.pageIdx
    for _ = 1, 2 do   -- (Mods' heading is passed over: LB and RB walk the mods themselves)
        i = i + dir
        if i < 1 then i = n elseif i > n then i = 1 end
        if not (pages[i] and pages[i].heading) then break end
    end
    self.pageIdx = i
    self.scroll = 0
    self.focusId = nil
    if self.find:getInternalText() ~= "" then self.find:setText("") end
    MM.clickSound()
end

function ZeD_MMOptions:getFooterPrompts()
    if not MM.gamepad() then return nil end
    if self.confirm or self._palette then return { { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") }, { glyph = "B", label = getText("UI_Cancel") } } end
    local r = self:focusedRow()
    local t = {}
    if r then
        if r.kind == "combo" or r.kind == "volume" or r.kind == "slider" or r.kind == "stepper" then t[#t + 1] = { glyph = "<>", label = ZeD.tr("UI_ZeD_Options_PromptChange") } end
        local toggles = (r.kind == "tick") or (r.zedStyle == "onoff")
        if r.kind == "chord" then
            t[#t + 1] = { glyph = "A", label = ZeD.tr("UI_ZeD_Options_PromptChange") }
            t[#t + 1] = { glyph = "X", label = ZeD.tr("UI_ZeD_Chord_PromptClear") }
        else
            t[#t + 1] = { glyph = "A", label = ZeD.tr(toggles and "UI_ZeD_Options_PromptToggle" or "UI_ZeD_MainMenu_PromptSelect") }
        end
    end
    t[#t + 1] = { glyph = "LB", label = "" }
    t[#t + 1] = { glyph = "RB", label = ZeD.tr("UI_ZeD_Options_PromptPage") }
    if self:anyChanged() then
        if not (r and r.kind == "chord") then t[#t + 1] = { glyph = "X", label = ZeD.tr("UI_ZeD_MMWord_DiscardChanges") } end
        t[#t + 1] = { glyph = "Y", label = ZeD.btnCase(getText("UI_btn_apply")) }
    end
    t[#t + 1] = { glyph = "B", label = ZeD.btnCase(getText("UI_btn_back")) }
    return t
end

function ZeD_MMOptions:keyEscape()
    if self._palette then self._palette = nil; return true end
    if self.confirm == "monitor" then self:answerMonitor(false); return true end
    -- ("Restart the game to apply" has one answer. Dec 23 2026: Escape, B and the close box only took the note away: the
    -- window stayed though it was to close, with its rows marked changed. QA's leave-2)
    if self.confirm == "restart" then self:answerRestart(); return true end
    if self.confirm then self:setConfirm(false); return true end
    if self.find:isFocused() then self.find:unfocus(); return true end
    self:back()
    return true
end

function ZeD_MMOptions:keyOther(key)
    if key == Keyboard.KEY_RETURN and self._enterAt and MM.now() - self._enterAt < 400 then return true end
    if self.find:isFocused() or self.field:isFocused() then return false end
    if self.confirm then return false end
    if key == Keyboard.KEY_RETURN then if self:anyChanged() then self:apply(false) end; return true end
    return false
end

-- (Dec 22 2026: the close box under a question closes the question, as Escape and B do)
function ZeD_MMOptions:close()
    if self.confirm == "restart" then MM.clickSound(); self:answerRestart(); return end
    if self.confirm and self.confirm ~= "monitor" then MM.clickSound(); self:setConfirm(false); return end
    self:back()
end

--- The mouse wheel: over the page list it scrolls the pages, over the rows the rows; true when it scrolled.
function ZeD_MMOptions:wheel(del)
    local mx, my = getMouseX() - self:getAbsoluteX(), getMouseY() - self:getAbsoluteY()
    local pb = self._pagesBox   -- (over the page list: it scrolls; a row at a time, two per notch)
    if pb and mx >= pb.x and mx < pb.x + pb.w and my >= pb.y and my < pb.y + pb.h then
        self.pagesScroll = (self.pagesScroll or 0) + del * ZeD.T.px(PAGE_ROW_H) * 2
        return true
    end
    local l = self._list
    if not l then return false end
    if mx < l.x or mx > l.x + l.w or my < l.y or my > l.y + l.h then return false end
    self.scroll = self.scroll + del * ZeD.T.px(ROW_H) * 2
    return true
end
function ZeD_MMOptions:onMouseWheel(del)
    if MM.dropWheel(del) then return true end
    return self:wheel(del)
end

-- ============================================================================
-- ENTRY POINTS + VANILLA HOOKS
-- ============================================================================

--- Opens Options: vanilla's toUI (MainScreen's OPTIONS item does the same), our window.
function MM.openOptions()
    local m = ms()
    if not m or (not m.inGame and m.delay > 0) then return end
    MM.ctx.open = nil
    if m.inGame then
        if not MM.pauseOpts then return end
        MM.pauseView = "options"
        MM.pauseOpts:onShow()
    else
        -- (Dec 22 2026: Options picked again while it is up with changes waiting: they stay, as the Mods screen's do. It
        -- read the game's values afresh and the changes were gone)
        local up = MM.view == "options" and MM.root and MM.root.optsWin
        -- (the restart note is answered: the reload it held back comes. "Keep these display settings?" stays, its time running)
        if up and MM.isUp(m) and up.confirm == "restart" then up:answerRestart(); return end
        if up and MM.isUp(m) and up.confirm == "monitor" then return end
        if up and MM.isUp(m) and up:anyChanged() then return end
        MM.showView("options")
    end
end

--- MainOptions keeps running underneath: its close, its two dialogs and its "show me"
--- (the Advanced sounds screen returns with setVisible(true)) come to the window.
function MM.hookOptions(m)
    local o = m and m.mainOptions
    if not o or o._zedHooked then return end
    o._zedHooked = true
    local win = function() if m.inGame then return MM.pauseOpts end; return MM.root and MM.root.optsWin end
    local origClose = o.close
    o.close = function(self)
        if MM._vanillaOptions then
            -- back from vanilla's controller page: our Options again
            MM._vanillaOptions = nil
            JoypadState.controllerTest = nil
            self:setVisible(false)
            if m.inGame then MM.pauseView = "options"; if MM.pauseOpts then MM.pauseOpts:onShow() end
            else MM.showView("options") end
            return
        end
        local w = win()
        -- the game's own screen was the one up (opened in safe mode, and Apply turned safe mode off under it, so
        -- these hooks came back while it stood): its own close, which shows the pause menu again. ZeD's window
        -- never shows this screen (setVisible below sends it to ZeD's). Was: ZeD's finish, and Escape showed an
        -- empty pause screen from then on (a player's report, Lark, Dec 5 2026; QA found why)
        if self:isVisible() then return origClose(self) end
        JoypadState.controllerTest = nil
        self:setVisible(false)
        if w then w:finish() else origClose(self) end
    end
    o.showConfirmMonitorSettingsDialog = function(self, closeAfter)
        local w = win()
        if w and w:isVisible() then w:askMonitor(closeAfter); return true end
        return MainOptions.showConfirmMonitorSettingsDialog(self, closeAfter)
    end
    o.showRestartRequiredDialog = function(self, closeAfter)
        local w = win()
        if w and w:isVisible() then w:askRestart(closeAfter); return end
        return MainOptions.showRestartRequiredDialog(self, closeAfter)
    end
    local origVis = o.setVisible
    o.setVisible = function(self, visible, joypadData)
        if visible and not MM._vanillaOptions then
            origVis(self, false, joypadData)
            MM.openOptions()
            return
        end
        return origVis(self, visible, joypadData)
    end
end

-- vanilla's OPTIONS item (also how a Lua reset after "Apply" reopens Options). Keep the vanilla
-- function once, so a Lua reload never wraps the wrapper.
MainScreen._zedItemOrig = MainScreen._zedItemOrig or MainScreen.onMenuItemMouseDownMainMenu
MainScreen.onMenuItemMouseDownMainMenu = function(item, x, y)
    -- vanilla's CREDITS item hides the menu after its screen shows: the credits view opens straight
    if item and item.internal == "CREDITS" and ms() and not ms().inGame and MM.root and ms().delay <= 0 then
        pcall(function() ZeD.uiSound("UIActivateMainMenuItem") end)
        MM.showView("credits")
        return
    end
    if item and item.internal == "OPTIONS" and ms() then
        local m = ms()
        if m and (m.inGame or m.delay <= 0) then
            pcall(function() ZeD.uiSound("UIActivateMainMenuItem") end)
            MM.openOptions()
            return
        end
    end
    -- (Dec 9 2026, 42.23 RC3: run by the game, so the save calls under it are the game's alone; ZeD_GameCall.lua)
    return ZeD.GameCall.item(item)
end

-- the wheel goes to whichever list view is up
local _wheel = MM.wheel
function MM.wheel(del)
    if MM.dropWheel and MM.dropWheel(del) then return true end   -- an open pull-down first
    if MM.view == "options" and MM.root and MM.root.optsWin then return MM.root.optsWin:wheel(del) end
    return _wheel(del)
end
