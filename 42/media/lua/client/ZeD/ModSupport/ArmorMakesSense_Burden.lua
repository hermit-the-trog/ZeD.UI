-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/ArmorMakesSense_Burden.lua
-- ============================================================================
-- SUPPORT FOR ARMOR MAKES SENSE: THE BURDEN TAB (mod id ArmorMakesSense, Workshop
-- 3677430162). Client. Added Dec 10 2026 for 1.1, on a player's request through
-- Hermit. What follows about the mod was read from its own code (2.0.4).
--
-- What the mod does: worn gear costs something. It works out a load from what
-- you wear and turns it into endurance, heat, breathing, melee and sleep costs.
-- It shows them on a Burden tab it adds to the game's Character window
-- (ArmorMakesSense_UI.lua): a verdict, a body map of where the weight sits, one
-- row a cost, the heaviest pieces, and Take Off Armor and Wear Armor buttons.
-- ZeD hides the game's Character window, so that tab was lost.
--
-- This file puts it back as a Burden fold on ZeD's Equip tab, under the doll and
-- the lists, through the tab's add-on point (ZeD.EquipmentTab.addSection, the one
-- the Loadouts add-on uses). Shut, its head shows the load in a few words (as the
-- Loadouts fold does). Open, it shows the mod's own view model
-- (ArmorMakesSense.Core.BurdenView.build, fed the way the mod's tab feeds it) in
-- ZeD's rows: the verdict, Load as a stat bar, Endurance and each cost the mod
-- shows as facts rows with the mod's tone as the square, the mod's detail lines
-- under them, and the heaviest pieces. Every word in those rows is the mod's own
-- (its translations). Pointing at a row, or the pad resting on it, puts the
-- mod's own explanation of it in the help line (BurdenView.info).
-- The body map is left out: ZeD has no molecule for weight by body part.
--
-- Take off armor and Wear armor are the mod's own calls (ArmorSet.takeOff and
-- ArmorSet.putOn): they queue the game's timed actions and remember the set,
-- exactly as the mod's buttons do. They show only when they would do something
-- and are dim while the character is busy (the mod's rule). The mod's Drop Armor
-- is left out (one of the two ways to take it off is enough here).
--
-- Nothing of the mod's is kept: the view is asked of the mod again about once a
-- second while the tab draws (or at once when the worn count changes or a button
-- is pressed), inside pcall, so a change in the mod hides the fold, never breaks
-- the tab. The mod's globals are read when used, never at load.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on. (Another file,
-- ModSupport/ArmorMakesSense.lua, carries the mod's item card rows.)
-- ============================================================================

local MOD_ID = "ArmorMakesSense"

-- is the mod in the game's list of active mods? (a mod id may come with a leading backslash)
local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        local id = tostring(list:get(i)):gsub("^\\", "")
        if id == MOD_ID then return true end
    end
    return false
end
if not modOn() then return end

require "ZeD/Tokens"
require "ZeD/Atoms"
require "ZeD/Molecules"
require "ZeD/ZeD_AddonAPI"
require "ZeD/EquipmentTab"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local B = ZeD.ModSupport.ArmorMakesSenseBurden or {}
ZeD.ModSupport.ArmorMakesSenseBurden = B

-- (Dec 10 2026, 1.1) the mod only adds a tab beside the game's own pages: never a reason to hand the window back
if ZeD.StepAside and ZeD.StepAside.support then ZeD.StepAside.support(MOD_ID) end

B.openFor = B.openFor or {}   -- per player number: the fold open (shut until opened, as the Loadouts fold)
local REFRESH_MS = 1000       -- how often the mod's view is asked again while the tab draws

-- ---------------------------------------------------------------------------
-- THE MOD: its tables, read when used (nil when missing)
-- ---------------------------------------------------------------------------
local function ams()
    local m = ArmorMakesSense   -- (an unset global reads as nil)
    if type(m) == "table" then return m end
    return nil
end
local function core(name)
    local m = ams()
    local c = m and m.Core
    local v = type(c) == "table" and c[name] or nil
    if type(v) == "table" then return v end
    return nil
end

--- True when the mod's view model is there to ask (the fold shows only then).
function B.on()
    local View = core("BurdenView")
    local LoadModel = core("LoadModel")
    return View ~= nil and type(View.build) == "function"
        and LoadModel ~= nil and type(LoadModel.analyzeWornGear) == "function"
end

-- The mod's options as its UI last saw them, else its own getter (the mod's currentOptions()).
local function options()
    local UI = core("UI")
    if UI and type(UI._lastOptions) == "table" then return UI._lastOptions end
    local m = ams()
    local O = m and m.Options
    if type(O) == "table" and type(O.get) == "function" then
        local ok, o = pcall(O.get)
        if ok and type(o) == "table" then return o end
    end
    return {}
end

-- The body part indices an item covers (the mod's coveredParts, kept per type as the mod keeps them).
local coveredCache = {}
local function coveredParts(row)
    local key = tostring(row and row.fullType) .. "|" .. tostring(row and row.bodyLocation)
    local cached = coveredCache[key]
    if cached then return cached end
    local out = {}
    pcall(function()
        local item = row.item
        if not item then return end
        if type(instanceof) == "function" and not instanceof(item, "Clothing") then return end
        local list = item:getCoveredParts()
        for i = 0, (list and list:size() or 0) - 1 do
            local part = list:get(i)
            local index = part and tonumber(part:index())
            if index then out[#out + 1] = index end
        end
    end)
    coveredCache[key] = out
    return out
end

--- The mod's Burden view for player p, built as the mod's own tab builds it (BurdenPanel.collectSnapshot):
--- the worn gear, the physiology projected (the server's heat in multiplayer), then BurdenView.build.
--- Nil when the mod's tables are missing. Call it in pcall.
function B.build(p)
    local m = ams()
    if not (m and p and B.on()) then return nil end
    local View, LoadModel, CR = core("BurdenView"), core("LoadModel"), core("ClientRuntime")
    local Phys = type(m.Models) == "table" and m.Models.Physiology or nil
    if not (type(Phys) == "table" and type(Phys.project) == "function" and CR and type(CR.ensureState) == "function") then
        return nil
    end
    local opts = options()
    local analysis = LoadModel.analyzeWornGear(p, opts)
    local profile = type(analysis) == "table" and analysis.profile or nil
    local state = CR.ensureState(p)
    local Utils = m.Utils
    local mp = type(Utils) == "table" and type(Utils.isMultiplayer) == "function" and Utils.isMultiplayer()
    local runtime, pending
    if mp and type(Phys.getUiRuntimeSnapshot) == "function" and type(Phys.projectWithServerThermal) == "function" then
        local mpr = m.MPClientRuntime
        if type(mpr) == "table" and type(mpr.requestSnapshot) == "function" then
            local MP = m.MP
            mpr.requestSnapshot(p, tonumber(type(MP) == "table" and MP.SNAPSHOT_UI_REFRESH_SECONDS) or 30)
        end
        -- (local gear keeps clothing changes instant; heat comes from the server, as the mod does)
        local server = Phys.getUiRuntimeSnapshot(state)
        runtime = Phys.projectWithServerThermal(p, opts, profile, server)
        pending = server == nil
    else
        runtime = Phys.project(p, state, opts, profile)
    end
    local v = View.build({ runtime = runtime, analysis = analysis, options = opts, heatPending = pending, covered = coveredParts })
    if type(v) == "table" then return v end
    return nil
end

--- The mod's armor set for player p: { worn, ready, missing } (ArmorSet.status), or nil.
function B.armor(p)
    local S = core("ArmorSet")
    if not (p and S and type(S.status) == "function") then return nil end
    local ok, a = pcall(S.status, p, options())
    if ok and type(a) == "table" then return a end
    return nil
end

--- True while the mod would not take armor off or put it on (asleep, or a timed action running).
function B.busy(p)
    local S = core("ArmorSet")
    if not (p and S and type(S.isBusy) == "function") then return false end
    local ok, b = pcall(S.isBusy, p)
    return ok and b == true
end

-- the mod's explanation of a row (BurdenView.info): its first line, the summary
local function infoOf(key)
    local View = core("BurdenView")
    if not (key and View and type(View.info) == "function") then return nil end
    local ok, lines = pcall(View.info, key)
    local first = ok and type(lines) == "table" and lines[1] or nil
    return type(first) == "table" and first.text or nil
end

-- ---------------------------------------------------------------------------
-- THE ROWS: the mod's view model as ZeD rows (no drawing; the sim reads these)
-- ---------------------------------------------------------------------------
-- the mod's tones as ZeD's facts classes (its color tones, "burden", "heat" and the like, read as plain)
local CLASS = { bad = "bad", warn = "warn", good = "good", dim = "dim" }
local function str(s) if s == nil then return "" end return tostring(s) end

local function names(list, pick)
    local out = {}
    for i, e in ipairs(list or {}) do out[i] = str(pick(e)) end
    return table.concat(out, ", ")
end

--- The rows the open fold draws, top to bottom, from the mod's view v and armor set a:
---   { kind = "verdict", text, class }                       the mod's verdict, a status dot before it
---   { kind = "bar", key, label, value, fill, class }        Load: a stat bar row
---   { kind = "fact", key, label, value, class }             Endurance and each cost the mod shows
---   { kind = "sub", label, value, class }                   a pace under Endurance, a piece under the gear head
---   { kind = "note", text, class }                          the mod's detail line under a row, its gear summary, its tip
---   { kind = "head", key, text }                            the gear head
---   { kind = "button", id, label, help, disabled }          Take off armor, Wear armor
--- An empty list when v is not a table.
function B.rows(v, a, busy)
    local out = {}
    if type(v) ~= "table" then return out end
    if v.verdict then out[#out + 1] = { kind = "verdict", text = str(v.verdict), class = CLASS[v.verdictTone] } end
    local l = v.load
    if type(l) == "table" then
        out[#out + 1] = { kind = "bar", key = "load", label = str(l.label) .. ": " .. str(l.state), value = str(l.value),
            fill = tonumber(l.fill) or 0, class = CLASS[l.tone] }
    end
    local e = v.endurance
    if type(e) == "table" then
        out[#out + 1] = { kind = "fact", key = "endurance", label = str(e.label), value = str(e.state), class = CLASS[e.tone] }
        for _, pace in ipairs(type(e.paces) == "table" and e.paces or {}) do
            out[#out + 1] = { kind = "sub", label = str(pace.label), value = str(pace.value), class = CLASS[pace.tone] }
        end
    end
    for _, c in ipairs(type(v.channelOrder) == "table" and v.channelOrder or {}) do
        if type(c) == "table" then
            out[#out + 1] = { kind = "fact", key = c.key, label = str(c.label), value = str(c.state), class = CLASS[c.tone] }
            if c.detail then out[#out + 1] = { kind = "note", text = str(c.detail) } end
        end
    end
    local items = type(v.items) == "table" and v.items or {}
    if #items > 0 or v.gearSummary then
        out[#out + 1] = { kind = "head", key = "gear", text = ZeD.tr("UI_ZeD_AMS_Gear") }
        for _, it in ipairs(items) do
            local label = str(it.label)
            if it.countText then label = label .. " " .. str(it.countText) end
            out[#out + 1] = { kind = "sub", label = label, value = str(it.value), class = CLASS[it.tone] }
        end
        if v.gearSummary then out[#out + 1] = { kind = "note", text = str(v.gearSummary) } end
    end
    if v.tip then out[#out + 1] = { kind = "note", text = str(v.tip) } end
    -- the mod's two buttons, each only when it would do something (its updateArmorButtons)
    if type(a) == "table" then
        local worn = type(a.worn) == "table" and a.worn or {}
        local ready = type(a.ready) == "table" and a.ready or {}
        if #ready > 0 then
            local help = ZeD.tr("UI_ZeD_AMS_WearHelp", names(ready, function(r) return type(r.piece) == "table" and r.piece.label or nil end))
            if type(a.missing) == "table" and #a.missing > 0 then
                help = help .. " " .. ZeD.tr("UI_ZeD_AMS_Missing", names(a.missing, function(r) return r.label end))
            end
            out[#out + 1] = { kind = "button", id = "wear", label = ZeD.tr("UI_ZeD_AMS_Wear", #ready), help = help, disabled = busy == true }
        end
        if #worn > 0 then
            out[#out + 1] = { kind = "button", id = "off", label = ZeD.tr("UI_ZeD_AMS_TakeOff"),
                help = ZeD.tr("UI_ZeD_AMS_TakeOffHelp", names(worn, function(r) return r.label end)), disabled = busy == true }
        end
    end
    return out
end

--- The shut fold's words on its right: the load's tier and weight ("Heavy | 12.4 kg"), or nil.
function B.summary(v)
    local l = type(v) == "table" and v.load or nil
    if type(l) ~= "table" or l.state == nil then return nil end
    if l.value then return str(l.state) .. " | " .. str(l.value) end
    return str(l.state)
end

-- ---------------------------------------------------------------------------
-- THE WINDOW'S STATE AND THE MOD'S BUTTONS
-- ---------------------------------------------------------------------------
local function player(win) return ZeD.API and ZeD.API.player(win) or nil end
local function pnum(win) return (ZeD.API and ZeD.API.playerNum(win)) or 0 end
local function st(win)
    local s = win._amsBurden
    if not s then
        s = { zones = {} }
        win._amsBurden = s
    end
    return s
end
local function open(win) return B.openFor[pnum(win)] == true end
local function sound(n) pcall(function() ZeD.uiSound(n or "UIActivateButton") end) end

-- the worn count (a cheap look every frame: a change asks the mod again at once)
local function wornCount(p)
    local ok, n = pcall(function() return p:getWornItems():size() end)
    return ok and n or -1
end

-- ask the mod again when due (about once a second), at once when forced or the worn count moved
local function refresh(win, p)
    local s = st(win)
    local n = wornCount(p)
    local force = s.force or s.p ~= p or s.worn ~= n
    local due = force
    if not due then
        local R = ZeD.Refresh
        if R and R.due then due = R.due(s, "_t", REFRESH_MS, false)
        else
            local now = getTimestampMs()
            due = not s._t or now - s._t >= REFRESH_MS
            if due then s._t = now end
        end
    elseif ZeD.Refresh and ZeD.Refresh.due then
        ZeD.Refresh.due(s, "_t", REFRESH_MS, true)
    end
    if not due then return end
    s.force, s.p, s.worn = false, p, n
    local ok, v = pcall(B.build, p)
    if not ok and ZeD.logOnce then ZeD.logOnce("ams burden build", v) end
    s.v = ok and v or nil
    s.armor = B.armor(p)
    s.busy = B.busy(p)
    -- the open fold's rows, made here once with the reading: every frame draws the same list (Dec 22 2026)
    local okR, rows = pcall(B.rows, s.v, s.armor, s.busy)
    if not okR and ZeD.logOnce then ZeD.logOnce("ams burden rows", rows) end
    s.rows = okR and rows or nil
end
local NO_ROWS = {}

-- the mod's own calls behind its buttons (ArmorMakesSense_BurdenPanel: onTakeOffClick, onWearClick)
function B.takeOff(win)
    local p, S = player(win), core("ArmorSet")
    if not (p and S and type(S.takeOff) == "function") or B.busy(p) then return false end
    local ok, err = pcall(S.takeOff, p, pnum(win), false, options())
    if not ok and ZeD.logOnce then ZeD.logOnce("ams burden take off", err) end
    st(win).force = true
    return ok
end
function B.wear(win)
    local p, S = player(win), core("ArmorSet")
    if not (p and S and type(S.putOn) == "function") or B.busy(p) then return false end
    local ok, err = pcall(S.putOn, p, options())
    if not ok and ZeD.logOnce then ZeD.logOnce("ams burden wear", err) end
    st(win).force = true
    return ok
end

-- ---------------------------------------------------------------------------
-- DRAWING: ZeD's molecules only (the category row, a stat bar row, facts rows, buttons)
-- ---------------------------------------------------------------------------
local function fh(f) return ZeD.TM:getFontHeight(f) end
local function zone(win, z)
    local s = st(win)
    s.zones[#s.zones + 1] = z
    return z
end

-- the controller's mark options for stop "ams:<id>" (the window focused, the pad in the tab), as Loadouts has them
local _focusOpts = {}
local function focusOf(win, id)
    local E = ZeD.EquipmentTab
    if not (E and E.focus) or E.focus(win) ~= "ams:" .. id then return nil end
    local F = ZeD.Input and ZeD.Input.Focus
    local z = F and F.liveZone and F.liveZone(win)
    if not (z and z.zone == "charTabContent") then return nil end
    _focusOpts.win, _focusOpts.zone = win, "charTabContent"
    return _focusOpts
end
local function help(win, text) if text and ZeD.Help and ZeD.Help.set then ZeD.Help.set(win, text) end end

-- wrapped words in F2 from x, w wide (the mod's sentences); returns the height
local function words(panel, x, y, w, text, c)
    local T = ZeD.T
    local f2 = T.fontF2
    local step = fh(f2) + T.px(2)
    local lines = ZeD.Atoms.wrapText(text or "", f2, math.max(1, w))
    for i, s in ipairs(lines) do
        panel:drawText(s, x, y + (i - 1) * step, c.r, c.g, c.b, c.a or 1, f2)
    end
    return math.max(0, #lines * step - T.px(2))
end

local CLASS_COLOR = { bad = "danger", warn = "warning", good = "positive" }
local function classColor(class, fallback)
    local T = ZeD.T
    local k = CLASS_COLOR[class or ""]
    return (k and T[k]) or fallback
end

local function headH() return ZeD.T.px(20) end
local _headOpts, _btnOpts = {}, {}

-- the open fold's rows from y; returns the height drawn
local function drawRows(panel, win, x, y, w, view, rows)
    local T, M, A = ZeD.T, ZeD.Molecules, ZeD.Atoms
    local pad = T.px(8)
    local gap = T.px(4)
    local cx, cw = x + pad, w - pad * 2
    local cy = y + T.px(6)
    local bx = cx   -- the buttons go side by side, a new line when one does not fit
    local btnY = nil
    for _, r in ipairs(rows) do
        if r.kind == "button" then
            local bw = M.buttonW(r.label)
            if not btnY then btnY = cy; cy = cy + T.buttonH + gap end
            if bx > cx and bx + bw > cx + cw then bx = cx; btnY = cy; cy = cy + T.buttonH + gap end
            local o = _btnOpts
            o.hover = A.mouseIn(panel, bx, btnY, bw, T.buttonH, view) and true or false
            o.disabled = r.disabled and true or false
            o.focus = focusOf(win, r.id)
            o.win = win
            o.help = r.help
            M.drawButton(panel, bx, btnY, bw, T.buttonH, r.label, "default", false, nil, o)
            if o.hover or o.focus then help(win, r.help) end
            local id = r.id
            zone(win, { id = id, x = bx, y = btnY, w = bw, h = T.buttonH,
                fn = (not r.disabled) and function() if id == "off" then B.takeOff(win) else B.wear(win) end end or nil,
                keep = r.disabled })
            bx = bx + bw + T.px(6)
        else
            local top = cy
            local rh = 0
            local fo = r.key and focusOf(win, "row:" .. r.key) or nil
            if fo and ZeD.Focus and ZeD.Focus.mark then
                -- (the mark under the row; its height is the last frame's, kept on the stop's zone)
                local last = st(win).rowH and st(win).rowH[r.key]
                ZeD.Focus.mark(panel, x, top - T.px(2), w, (last or fh(T.fontF2)) + T.px(4), fo)
            end
            if r.kind == "verdict" then
                local sq = T.px(6)
                A.drawStatusDot(panel, cx, cy + math.floor((fh(T.fontF2) - sq) / 2), classColor(r.class, T.textDim), sq)
                rh = words(panel, cx + sq + T.px(6), cy, cw - sq - T.px(6), r.text, T.text)
            elseif r.kind == "bar" then
                rh = M.drawStatBarRow(panel, cx, cy, cw, r.value, r.label, r.fill, classColor(r.class, T.accent), nil, true)
            elseif r.kind == "fact" then
                rh = M.drawFactsRow(panel, cx, cy, cw, r.label, r.value, r.class)
            elseif r.kind == "sub" then
                rh = M.drawFactsRow(panel, cx, cy, cw, r.label, r.value, r.class, true)
            elseif r.kind == "head" then
                rh = M.drawFactsRuleThin(panel, cx, cy, cw) + T.px(4)
                rh = rh + M.drawFactsTitle(panel, cx, cy + rh, cw, r.text, true)
            elseif r.kind == "note" then
                rh = words(panel, cx + T.px(14), cy, cw - T.px(14), r.text, T.textDim)
            end
            if r.key then
                local s = st(win)
                s.rowH = s.rowH or {}
                s.rowH[r.key] = rh
                zone(win, { id = "row:" .. r.key, x = x, y = top, w = w, h = math.max(rh, 1), info = true })
                if fo or A.mouseIn(panel, x, top, w, rh, view) then help(win, infoOf(r.key)) end
            end
            cy = cy + rh + gap
        end
    end
    return cy - y + T.px(2)
end

--- The fold at (x, y), w wide, inside the Equip tab's scroll (view: the scroll's rect, as the tab gives it).
--- Returns the height drawn.
function B.draw(panel, win, x, y, w, view)
    local T, M, A = ZeD.T, ZeD.Molecules, ZeD.Atoms
    local p = player(win)
    if not (p and B.on()) then return 0 end
    local s = st(win)
    refresh(win, p)
    local isOpen = open(win)
    local hh = headH()
    local title = ZeD.tr("UI_ZeD_AMS_Burden")
    local hover = A.mouseIn(panel, x, y, w, hh, view) and true or false
    local ho = _headOpts
    ho.hover, ho.focus, ho.h = hover, focusOf(win, "fold"), hh
    M.drawCategoryRow(panel, x, y, w, title, nil, isOpen, ho)
    if hover or ho.focus then help(win, ZeD.tr(isOpen and "UI_ZeD_Inv_CatFoldHelp" or "UI_ZeD_Inv_CatOpenHelp")) end
    local sm = (not isOpen) and B.summary(s.v)
    if sm then
        -- (past the row's inset, triangle and words: drawCategoryRow's own places, as the Loadouts fold measures them)
        local f1, d = T.fontF1, T.textDim
        local left = x + T.px(6) + T.px(8) + T.px(4) + ZeD.TM:MeasureStringX(f1, A.textCase(title)) + T.px(10)
        local right = x + w - T.px(10)
        local txt = A.truncateText(sm, f1, math.max(0, right - left))
        panel:drawText(txt, right - ZeD.TM:MeasureStringX(f1, txt), y + math.floor((hh - fh(f1)) / 2), d.r, d.g, d.b, d.a or 1, f1)
    end
    local pn = pnum(win)
    zone(win, { id = "fold", x = x, y = y, w = w, h = hh, fn = function() B.openFor[pn] = not (B.openFor[pn] == true) end })
    local h = hh
    if isOpen then h = h + drawRows(panel, win, x, y + hh, w, view, s.rows or NO_ROWS) end
    for _, z in ipairs(s.zones) do
        z.view = view
        if ZeD.EquipmentTab.followY then ZeD.EquipmentTab.followY(win, "ams:" .. z.id, z.y) end   -- (the pad's scroll-follow)
    end
    s.h, s.hw, s.hOpen = h, w, isOpen
    return h
end

--- Its height at width w: the last frame's at this width and fold state (the rows' words wrap), else the head
--- and a row a line until it has drawn once.
function B.h(win, w)
    local p = player(win)
    if not (p and B.on()) then return 0 end
    local s = st(win)
    local isOpen = open(win)
    if s.h and s.hw == w and s.hOpen == isOpen then return s.h end
    local n = isOpen and #(s.rows or NO_ROWS) or 0
    return headH() + n * (ZeD.T.rowH or ZeD.T.px(20))
end

-- ---------------------------------------------------------------------------
-- THE POINTER AND THE CONTROLLER
-- ---------------------------------------------------------------------------
local function inRect(r, x, y) return r and x >= r.x and x < r.x + r.w and y >= r.y and y < r.y + r.h end

function B.beginFrame(win)
    local s = st(win)
    s.zones = {}
end

--- A press in the drawer: true when it was the fold's head or one of the buttons.
function B.onClick(win, x, y)
    local s = win and win._amsBurden
    if not s then return false end
    for i = #s.zones, 1, -1 do
        local z = s.zones[i]
        if inRect(z, x, y) and (not z.view or inRect(z.view, x, y)) then
            if z.fn then z.fn(); sound("UISelectListItem"); return true end
            if z.keep then return true end
        end
    end
    return false
end

--- The fold's stops, after the Equip tab's own: its head, each row that has the mod's explanation (A does
--- nothing there; the help line reads it) and the buttons.
function B.focusables(win, elements)
    local s = win and win._amsBurden
    if not s then return end
    local E = ZeD.EquipmentTab
    for _, z in ipairs(s.zones) do
        if z.fn or z.info or z.keep then
            local el = { x = z.x, y = z.y, w = z.w, h = z.h, id = "ams:" .. z.id, slotType = "ams:" .. z.id,
                onFocus = function(w, e) if E and E.setFocus then E.setFocus(w, e.slotType) end end }
            local fn = z.fn
            if fn then el.onActivate = function() fn() end end
            elements[#elements + 1] = el
        end
    end
end

--- What moves the stops: the fold opened or shut, the rows' count and the buttons' state.
function B.scrollKey(win)
    local s = win and win._amsBurden
    if not s then return "" end
    local k = tostring(open(win)) .. ":" .. tostring(#s.zones)
    for _, z in ipairs(s.zones) do
        if z.fn or z.keep then k = k .. ":" .. z.id .. (z.fn and "+" or "-") end
    end
    return k
end

-- ---------------------------------------------------------------------------
-- REGISTERED WITH ZeD (the Equip tab's add-on point), once every file has loaded
-- ---------------------------------------------------------------------------
function B.register()
    if not (ZeD.API and (ZeD.API.VERSION or 0) >= 1) then return false end
    if not (ZeD.EquipmentTab and ZeD.EquipmentTab.addSection) then return false end
    -- (after Loadouts' fold, order 10)
    return ZeD.EquipmentTab.addSection("ams_burden", {
        order = 20,
        visible = function(win) return B.on() and player(win) ~= nil end,
        beginFrame = function(win) B.beginFrame(win) end,
        h = function(win, w) return B.h(win, w) end,
        draw = function(panel, win, x, y, w, view) return B.draw(panel, win, x, y, w, view) end,
        onClick = function(win, x, y) return B.onClick(win, x, y) end,
        focusables = function(win, elements) B.focusables(win, elements) end,
        scrollKey = function(win) return B.scrollKey(win) end,
    }) and true or false
end
if Events and Events.OnGameBoot then Events.OnGameBoot.Add(B.register) end
