-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_Looks.lua
-- ============================================================================
-- LIFESTYLE: HOBBIES' LOOKS IN ZeD's OWN UI (punch 284, piece 4). Client.
--
-- (Hermit, Dec 3 2026: Looks in the Character window.) Built so far:
--   * Beauty. The mod's bottom-right icon (LSBeautyScoreIcon: the floor scores while the pointer is on it, its
--     help on a double-click) is gone while ZeD's Character window is in use. The Identity page has a Beauty
--     section instead (IdentityTab.addSection), under Hair and beard: the beauty moodle lit now (its picture, name
--     and line) or a line saying the place does nothing to the character, Show scores (each nearby floor's score,
--     the mod's own overlay LSBeautyScore, while the page is open) and the mod's help folded under How beauty
--     works. The pointer on ZeD's Beauty moodle shows the scores again, as on the mod's own moodle (piece 1 lost
--     that: the mod's moodle element does it, and it hides while ZeD draws the moodles).
--   * The wardrobe's question. A wardrobe's Set ... Clothes (LSWardrobeContextMenu.onSetAction) asked in the mod's
--     own panel (WardrobeConfirm: three lines, Confirm and Cancel, dark grey). It is the game's question now, which
--     ZeD draws as its own (Overrides/Prompts.lua: ISModalDialog:new is a ZeD prompt, the game's in safe mode): the
--     mod's three lines, Yes and No. Yes does what the mod's Confirm does (LSWardrobeContextMenu.setClothes: the
--     outfit kept for that set is what the character wears now); No leaves it.
-- ============================================================================

local MOD_ID = "LifestyleHobbies"

-- Is the mod on? An id from getActivatedMods() can carry a leading backslash.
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

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local LK = {}
ZeD.ModSupport.LifestyleLooks = LK

-- ZeD's own words (the rest are the mod's, in its languages)
if ZeD.trDefaults then
    ZeD.trDefaults({
        UI_ZeD_Beauty_Show = "Show scores",
        UI_ZeD_Beauty_Hide = "Hide scores",
        UI_ZeD_Beauty_HelpShow = "Show each nearby floor's beauty score while this page is open.",
        UI_ZeD_Beauty_HelpHide = "Hide the floor scores.",
        UI_ZeD_Beauty_None = "Your surroundings are doing nothing to you right now.",
        UI_ZeD_Beauty_About = "How beauty works",
        UI_ZeD_Beauty_HelpAbout = "What the beauty need is and what changes it.",
    })
end

local function tr(key, ...) return ZeD.tr and ZeD.tr(key, ...) or key end
local function nowMs() return getTimestampMs and getTimestampMs() or 0 end
local function fh(f) return ZeD.TM:getFontHeight(f) end
local function inRect(r, x, y) return r and x >= r.x and x < r.x + r.w and y >= r.y and y < r.y + r.h end
local function sound(n) pcall(function() ZeD.uiSound(n or "UIActivateButton") end) end
local function wrap(text, font, w) return ZeD.Atoms.wrapText(text or "", font, math.max(1, w)) end
-- the window's player number (the Character window keeps its player, not the number)
function LK.pnOf(win)
    local p = win and win._playerObj
    return (p and p.getPlayerNum and p:getPlayerNum()) or (win and win.playerNum) or 0
end

-- ---------------------------------------------------------------------------
-- BEAUTY: the data
-- ---------------------------------------------------------------------------
--- Beauty on in this game: the mod's own switch for its icon (the sandbox's Art) and its overlay there
function LK.beautyOn()
    local sv = SandboxVars and SandboxVars.Text
    return (sv and sv.DividerArt and LSBeautyScore ~= nil) and true or false
end

--- The beauty moodle lit now, as ZeD's moodle column has it: { name, desc, tex, good, level }, or nil
function LK.beautyNow(p)
    local L = ZeD.ModSupport.Lifestyle
    if not (p and L and L.listMoodles) then return nil end
    local out = {}
    pcall(L.listMoodles, p, 0, 32, out)
    for _, m in ipairs(out) do
        if m.key == "LS:BeautyGood" or m.key == "LS:BeautyNeg" then
            return { name = m.name, desc = m.desc, tex = m.tex, good = m.key == "LS:BeautyGood", level = m.level }
        end
    end
    return nil
end

--- The mod's help (its icon's double-click window), as parts: { head, lines = { { text, gap } } }. Its rich text
--- loses the pictures; a part's <H1> words are its head (the first part's is the window's title); a blank line in
--- it is a gap before the next line.
function LK.aboutParts()
    if LK._about then return LK._about end
    local out = {}
    for i = 1, 6 do
        local k = "IGUI_T_Beauty_Body" .. (i > 1 and tostring(i) or "")
        local s = getText(k)
        if s and s ~= k and s ~= "" and s ~= " " then
            local head = s:match("<H1>%s*(.-)%s*<")
            local body = s
            if head then body = s:gsub("^.-<TEXT>", "", 1) else head = getText("IGUI_T_Beauty_Title") end
            body = body:gsub("<LINE>", "\n"):gsub("<[^<>]*>", "")
            local lines, gap = {}, false
            for ln in (body .. "\n"):gmatch("([^\n]*)\n") do
                ln = ln:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
                if ln == "" then
                    gap = #lines > 0
                else
                    lines[#lines + 1] = { text = ln, gap = gap }
                    gap = false
                end
            end
            out[#out + 1] = { head = head, lines = lines }
        end
    end
    LK._about = out
    return out
end

-- ---------------------------------------------------------------------------
-- BEAUTY: the floor scores (the mod's overlay, LSBeautyScore)
-- ---------------------------------------------------------------------------
-- The overlay closes itself once its panel is not under the pointer; it is handed a stand-in panel that says it is
-- while the scores are wanted: Show scores is on, or the pointer is on ZeD's Beauty moodle.
LK._show = false     -- Show scores (the first player's: the mod keeps beauty for them)
LK._seenAt = 0       -- when the Beauty section last drew (Show goes off once the page has not drawn for a moment)
LK._want = false
LK._triedAt = 0
LK.SEEN_MS = 700
LK._anchor = {
    isMouseOver = function() return LK._want end,
    getIsVisible = function() return LK._want end,
}

function LK.scoresWanted(t)
    if not LK.beautyOn() then return false end
    if LK._show and t - LK._seenAt < LK.SEEN_MS then return true end
    local M = ZeD.Moodles
    local k = M and M.hoveredKey and M.hoveredKey(0)
    return k == "LS:BeautyGood" or k == "LS:BeautyNeg"
end

function LK.beautyTick()
    local t = nowMs()
    if LK._show and t - LK._seenAt >= LK.SEEN_MS then LK._show = false end
    LK._want = LK.scoresWanted(t)
    if not LK._want or not LSMoodleManager or LSMoodleManager.BUIInstance then return end
    if t - LK._triedAt < 250 then return end       -- (a square with no floor to score is not asked every frame)
    LK._triedAt = t
    local p = getSpecificPlayer and getSpecificPlayer(0)
    if not p or p:isDead() then return end
    local o = LSBeautyScore:new(LK._anchor, p, false)
    local ok = pcall(o.initialise, o)
    if not (ok and o.floorList) then
        pcall(o.close, o)
        return
    end
    o:addToUIManager()
    LSMoodleManager.BUIInstance = o
end

function LK.toggleShow()
    LK._show = not LK._show
    LK._seenAt = nowMs()
    sound()
end

-- ---------------------------------------------------------------------------
-- BEAUTY: the Identity page's section
-- ---------------------------------------------------------------------------
local PIC = 24   -- design units: the moodle's picture

local function bst(win)
    win._lkb = win._lkb or { open = false, zones = {} }
    return win._lkb
end

local function focusOf(win, id)
    local F = ZeD.Input and ZeD.Input.Focus
    if F and F.isFocused and F.isFocused(win, nil, id) then return { win = win } end
    return nil
end
local function help(win, text)
    if text and ZeD.Help and ZeD.Help.set then ZeD.Help.set(win, text) end
end

-- the section's rows at width w: L = { h, head, state, btn, about, rows = { { s, x, y, c } } } (y from its top)
local function lay(win, w, now)
    local T, Mo = ZeD.T, ZeD.Molecules
    local s = bst(win)
    local pad = T.sp.sm
    local cw = w - pad * 2
    local f2 = T.fontF2
    local step = fh(f2) + T.px(2)
    local L = { rows = {} }
    local y = T.px(12)
    L.head = { y = y }
    y = y + T.px(20) + T.sp.afterGroove
    local bw = math.max(Mo.buttonW(tr("UI_ZeD_Beauty_Show")), Mo.buttonW(tr("UI_ZeD_Beauty_Hide")))
    local bh = T.buttonH
    local lw = cw - bw - T.px(8)
    L.btn = { x = pad + cw - bw, y = y, w = bw, h = bh }
    local sh
    if now then
        local tx = T.px(PIC) + T.px(6)
        L.pic = { x = pad, y = y }
        local ry = y
        for _, ln in ipairs(wrap(now.name, f2, lw - tx)) do
            L.rows[#L.rows + 1] = { s = ln, x = pad + tx, y = ry, c = "text" }; ry = ry + step
        end
        for _, ln in ipairs(wrap(now.desc, f2, lw - tx)) do
            L.rows[#L.rows + 1] = { s = ln, x = pad + tx, y = ry, c = "dim" }; ry = ry + step
        end
        sh = math.max(T.px(PIC), ry - y - T.px(2))
    else
        local ry = y
        for _, ln in ipairs(wrap(tr("UI_ZeD_Beauty_None"), f2, lw)) do
            L.rows[#L.rows + 1] = { s = ln, x = pad, y = ry, c = "dim" }; ry = ry + step
        end
        sh = ry - y - T.px(2)
    end
    y = y + math.max(sh, bh) + T.px(8)
    L.about = { x = pad, y = y, w = cw, h = T.px(20) }
    y = y + T.px(20)
    if s.open then
        y = y + T.px(4)
        local ix = pad + T.px(6)
        local iw = cw - T.px(12)
        for i, part in ipairs(LK.aboutParts()) do
            if i > 1 then y = y + T.px(8) end
            for _, ln in ipairs(wrap(part.head, f2, iw)) do
                L.rows[#L.rows + 1] = { s = ln, x = ix, y = y, c = "text" }; y = y + step
            end
            for _, l in ipairs(part.lines) do
                if l.gap then y = y + T.px(4) end
                for _, ln in ipairs(wrap(l.text, f2, iw)) do
                    L.rows[#L.rows + 1] = { s = ln, x = ix, y = y, c = "dim" }; y = y + step
                end
            end
        end
    end
    L.h = y + T.px(6)
    return L
end

-- the section's height at width w (0 while the mod's beauty is off, or for a second player); lays it out
function LK.beautyHeight(win, w)
    if not LK.beautyOn() or LK.pnOf(win) ~= 0 then return 0 end
    local s = bst(win)
    local t = nowMs()
    if not s.nowAt or t - s.nowAt >= 500 then
        s.nowAt = t
        s.now = LK.beautyNow(win._playerObj)
    end
    local now = s.now
    local k = tostring(w) .. ":" .. tostring(s.open) .. ":" .. tostring(now and now.name) .. ":" .. tostring(now and now.desc)
    if s.lkey ~= k or not s.L then
        s.lkey = k
        s.L = lay(win, w, now)
    end
    return s.L.h
end

local _btnOpts, _rowOpts = {}, {}
function LK.beautyDraw(panel, win, x, top, w, viewY, viewH)
    local T, Mo, At = ZeD.T, ZeD.Molecules, ZeD.Atoms
    local s = bst(win)
    local L = s.L
    if not L then return end
    LK._seenAt = nowMs()
    s.top, s.x = top, x
    local pad = T.sp.sm
    local mx, my = panel:getMouseX(), panel:getMouseY()
    local Fo = ZeD.Input and ZeD.Input.Focus
    local live = mx >= x and mx < x + w and my >= viewY and my < viewY + viewH
        and not (Fo and Fo.cuesVisible and Fo.cuesVisible())
    -- the head: the mod's word, the one section style (Identity's Traits, Hair and beard)
    local ho = _rowOpts
    ho.noArrow, ho.inset, ho.h, ho.hover, ho.focus = true, 0, T.px(20), nil, nil
    Mo.drawCategoryRow(panel, x + pad, top + L.head.y, w - pad * 2, getText("IGUI_PaintingBeauty"), nil, true, ho)
    -- the moodle now (its picture, name and line) or the line for none
    if L.pic and s.now and s.now.tex then At.drawIcon(panel, s.now.tex, x + L.pic.x, top + L.pic.y, T.px(PIC), 1) end
    local tc, dc = T.text, T.textDim
    for _, r in ipairs(L.rows) do
        local ry = top + r.y
        if ry + fh(T.fontF2) >= viewY and ry <= viewY + viewH then
            local c = (r.c == "text") and tc or dc
            panel:drawText(r.s, x + r.x, ry, c.r, c.g, c.b, c.a or 1, T.fontF2)
        end
    end
    -- Show scores / Hide scores
    local zones = s.zones
    for i = #zones, 1, -1 do zones[i] = nil end
    local b = L.btn
    local bx, by = x + b.x, top + b.y
    local bo = _btnOpts
    bo.hover = live and mx >= bx and mx < bx + b.w and my >= by and my < by + b.h
    bo.focus, bo.win = focusOf(win, "lsb:show"), win
    bo.help = tr(LK._show and "UI_ZeD_Beauty_HelpHide" or "UI_ZeD_Beauty_HelpShow")
    bo.disabled = false
    Mo.drawButton(panel, bx, by, b.w, b.h, tr(LK._show and "UI_ZeD_Beauty_Hide" or "UI_ZeD_Beauty_Show"), "default", false, nil, bo)
    if bo.hover or bo.focus then help(win, bo.help) end
    local function zone(id, zx, zy, zw, zh)
        local y0, y1 = math.max(viewY, zy), math.min(viewY + viewH, zy + zh)
        if y1 > y0 then zones[#zones + 1] = { id = id, x = zx, y = y0, w = zw, h = y1 - y0 } end
    end
    zone("show", bx, by, b.w, b.h)
    -- How beauty works, folded
    local a = L.about
    local ax, ay = x + a.x, top + a.y
    ho.noArrow, ho.inset, ho.h = false, T.px(6), a.h
    ho.hover = live and mx >= ax and mx < ax + a.w and my >= ay and my < ay + a.h
    ho.focus = focusOf(win, "lsb:about")
    Mo.drawCategoryRow(panel, ax, ay, a.w, tr("UI_ZeD_Beauty_About"), nil, s.open, ho)
    if ho.hover or ho.focus then help(win, tr("UI_ZeD_Beauty_HelpAbout")) end
    zone("about", ax, ay, a.w, a.h)
    -- (QA, Dec 3 2026: the fold opened below the view) just opened and its foot out of view: the view moves down
    -- to show it, the fold's head kept in sight; the Identity page does it on its next frame (takeScroll)
    if s.reveal then
        s.reveal = nil
        local seen = viewY - top                     -- how far down the section the view's top is
        if s.open and L.h - seen > viewH then
            local t = math.min(L.about.y, L.h - viewH)
            if t > seen then s.scrollTo = t end
        end
    end
end

local function toggleAbout(win)
    local s = bst(win)
    s.open = not s.open
    s.reveal = s.open or nil
    s.L = nil
    sound()
end

-- once after the fold opened below the view: how far down the section the view's top goes
function LK.beautyTakeScroll(win)
    local s = win._lkb
    local t = s and s.scrollTo
    if not t then return nil end
    s.scrollTo = nil
    return t
end

function LK.beautyClick(win, x, y)
    local s = win._lkb
    if not s then return false end
    for _, z in ipairs(s.zones or {}) do
        if inRect(z, x, y) then
            if z.id == "show" then LK.toggleShow() else toggleAbout(win) end
            return true
        end
    end
    return false
end

-- the controller's stops: Show scores and How beauty works (laid out, in view or not)
function LK.beautyFocusables(win)
    local s = win._lkb
    local L = s and s.L
    if not (L and s.top) then return {} end
    local b, a = L.btn, L.about
    local noop = function() end
    return {
        { id = "lsb:show", x = s.x + b.x, y = s.top + b.y, w = b.w, h = b.h, onFocus = noop,
          onActivate = function() LK.toggleShow() end },
        { id = "lsb:about", x = s.x + a.x, y = s.top + a.y, w = a.w, h = a.h, onFocus = noop,
          onActivate = function(w) toggleAbout(w or win) end },
    }
end

function LK.beautyKey(win)
    local s = win._lkb
    return tostring(s and s.open) .. ":" .. tostring(s and s.L and s.L.h)
end

-- The mod's icon: hidden while ZeD's Character window is in use (its safe mode gives it back)
function LK.iconInZeD()
    return not (ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on("charinfo"))
end
local function wrapIcon()
    local C = LSBeautyScoreIcon
    if not (C and type(C.update) == "function") or C._zedLooks then return end
    local u = C.update
    C._zedLooks = u
    C.update = function(self, ...)
        if LK.iconInZeD() then
            if self:getIsVisible() then self:setVisible(false) end
            return
        end
        return u(self, ...)
    end
end
LK.wrapIcon = wrapIcon

local function registerBeauty()
    pcall(require, "ZeD/IdentityTab")
    if not (ZeD.IdentityTab and ZeD.IdentityTab.addSection) then return end
    ZeD.IdentityTab.addSection({ id = "lsbeauty", order = 20, height = LK.beautyHeight, draw = LK.beautyDraw,
        focusables = LK.beautyFocusables, onClick = LK.beautyClick, key = LK.beautyKey, takeScroll = LK.beautyTakeScroll })
end
registerBeauty()

-- ---------------------------------------------------------------------------
-- THE MIRROR: a section of the Identity page while the character stands at one
-- ---------------------------------------------------------------------------
-- A mirror's (or a medicine cabinet's) Change Appearance runs the mod's endless action (LSCheckYourselfAP), which
-- builds what can be tried (hairstyles, beard styles, hair dyes, make-up, tattoos with Ellie's Tattoo Parlor) and
-- opens its window, LSMirrorMenu. Here the window is made as the mod makes it (its data and its own Apply, Discard,
-- undo and Remove), but it never draws: the Character window opens on Identity with this section in view. A row
-- tries it on the character (as the mod's pictures do); Apply keeps what is on (the mod's Confirm, which uses the
-- dyes and the acid brush), Discard puts everything back (its close); walking away or closing the Character window
-- discards, as the mod's window does when the action stops.
LK.MCATS = {
    { id = "hair",     title = "UI_ZeD_Mirror_Hair",     slot = "resetHairChange" },
    { id = "beard",    title = "UI_ZeD_Mirror_Beard",    slot = "resetBeardChange" },
    { id = "hairdye",  title = "UI_ZeD_Mirror_HairDye",  slot = "resetHairColor" },
    { id = "bearddye", title = "UI_ZeD_Mirror_BeardDye", slot = "resetBeardColor" },
    { id = "FullFace",         list = "fullface",   slot = "resetMakeupFull",       mo = "FF" },
    { id = "Eyes",             list = "eyes",       slot = "resetMakeupEye",        mo = "E" },
    { id = "EyesShadow",       list = "eyesshadow", slot = "resetMakeupEyeShadow",  mo = "ES" },
    { id = "Lips",             list = "lips",       slot = "resetMakeupLipstick",   mo = "L" },
    { id = "Face_Tattoo",      list = "tatFace",    slot = "resetMakeupTattooFace", mo = "FT",  tattoo = true },
    { id = "UpperBody_Tattoo", list = "tatUB",      slot = "resetMakeupTattooUB",   mo = "UBT", tattoo = true },
    { id = "LowerBody_Tattoo", list = "tatLB",      slot = "resetMakeupTattooLB",   mo = "LBT", tattoo = true },
    { id = "Back_Tattoo",      list = "tatBack",    slot = "resetMakeupTattooBack", mo = "BT",  tattoo = true },
    { id = "LeftArm_Tattoo",   list = "tatLA",      slot = "resetMakeupTattooLA",   mo = "LAT", tattoo = true },
    { id = "RightArm_Tattoo",  list = "tatRA",      slot = "resetMakeupTattooRA",   mo = "RAT", tattoo = true },
    { id = "LeftLeg_Tattoo",   list = "tatLL",      slot = "resetMakeupTattooLL",   mo = "LLT", tattoo = true },
    { id = "RightLeg_Tattoo",  list = "tatRL",      slot = "resetMakeupTattooRL",   mo = "RLT", tattoo = true },
}
-- what the mod looks for nearby (its window's seven little icons), by its own list's keys
LK.MTOOLS = {
    { key = "Scissors", item = "Base.Scissors" }, { key = "Razor", item = "Base.Razor", male = true },
    { key = "Hairgel", item = "Base.Hairgel" }, { key = "Makeup", item = "Base.MakeupFoundation" },
    { key = "MakeupEye", item = "Base.MakeupEyeshadow" }, { key = "MakeupLipstick", item = "Base.Lipstick" },
    { key = "MakeupTattooNeedle", item = "Base.FilledTattooNeedle", tattoo = true },
}

if ZeD.trDefaults then
    ZeD.trDefaults({
        UI_ZeD_Mirror_Hair = "Hairstyle",
        UI_ZeD_Mirror_Beard = "Beard style",
        UI_ZeD_Mirror_HairDye = "Hair color",
        UI_ZeD_Mirror_BeardDye = "Beard color",
        UI_ZeD_Mirror_Cat_Face_Tattoo = "Face tattoo",
        UI_ZeD_Mirror_Cat_UpperBody_Tattoo = "Upper body tattoo",
        UI_ZeD_Mirror_Cat_LowerBody_Tattoo = "Lower body tattoo",
        UI_ZeD_Mirror_Cat_Back_Tattoo = "Back tattoo",
        UI_ZeD_Mirror_Cat_LeftArm_Tattoo = "Left arm tattoo",
        UI_ZeD_Mirror_Cat_RightArm_Tattoo = "Right arm tattoo",
        UI_ZeD_Mirror_Cat_LeftLeg_Tattoo = "Left leg tattoo",
        UI_ZeD_Mirror_Cat_RightLeg_Tattoo = "Right leg tattoo",
        UI_ZeD_Mirror_Missing = "Not found nearby: %1.",
        UI_ZeD_Mirror_Changed = "Changed",
        UI_ZeD_Mirror_Undo = "Undo this change",
        UI_ZeD_Mirror_Remove = "Remove",
        UI_ZeD_Mirror_NeedBrush = "Removing a tattoo needs an acid brush.",
        UI_ZeD_Mirror_HelpRow = "Try it on. Nothing is kept until you apply.",
        UI_ZeD_Mirror_UndoAll = "Undo all",
        UI_ZeD_Mirror_Discard = "Discard",
        UI_ZeD_Mirror_Apply = "Apply",
    })
end

LK.mirror = nil          -- the mod's mirror window made now (never drawn), while the action runs
LK._mirrorAt = 0         -- when it was handed over (the Character window has a moment to open)
LK._mirrorScroll = false -- the section asks once to be scrolled into view

local function noop() end
local _stubBtn = { setEnable = noop, internal = "resetNone" }
local _stubModel = { setCharacter = noop, setDirection = noop, setZoom = noop, setYOffset = noop }

--- Does ZeD take the mirror for this player? (its Character window, not in safe mode)
function LK.mirrorInZeD(pn)
    if ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on("charinfo") then return false end
    if ZeD.windowsFor and not ZeD.windowsFor(pn or 0) then return false end
    return ZeD_CharacterWindow ~= nil and ZeD_CharacterWindow.openTab ~= nil and ZeD.IdentityTab ~= nil
        and ZeD.IdentityTab.addSection ~= nil
end

-- the body location a make-up category is worn at (the first of the game's make-up of that category), kept
local _locOf = {}
local function locOf(cat)
    if _locOf[cat] ~= nil then return _locOf[cat] or nil end
    _locOf[cat] = false
    for _, v in ipairs((MakeUpDefinitions and MakeUpDefinitions.makeup) or {}) do
        if v.category == cat then
            local it = instanceItem and instanceItem(v.item)
            if it then _locOf[cat] = it:getBodyLocation(); break end
        end
    end
    return _locOf[cat] or nil
end
--- What the character wears for a make-up category now (the mod's MMgetMakeupBodyLocationItem)
function LK.wornFor(p, cat)
    local loc = locOf(cat)
    return loc and p:getWornItem(loc) or nil
end

local function hairWord(name)
    if not name or name == "" then return getText("IGUI_Hair_Bald") end
    local k = "IGUI_Hair_" .. name
    local s = getText(k)
    return (s ~= k) and s or name
end
local function beardWord(name)
    if not name or name == "" then return getText("IGUI_Beard_None") end
    local k = "IGUI_Beard_" .. name
    local s = getText(k)
    return (s ~= k) and s or name
end
function LK.catName(c)
    if c.title then return tr(c.title) end
    local k = "MakeUpCategory_" .. c.id
    local s = getText(k)
    if s ~= k then return s end
    return tr("UI_ZeD_Mirror_Cat_" .. c.id)
end
local function dyeColor(item)
    local fc = item and item.getFluidContainer and item:getFluidContainer()
    local c = fc and fc:getColor()
    if not c then return nil end
    return { r = c:getR(), g = c:getG(), b = c:getB() }
end
local function styleName(st)
    if type(st) == "string" then return st end
    return st and st.getName and st:getName() or ""
end
local function beardLevel(p)
    local hv = p:getHumanVisual()
    local bs = getBeardStylesInstance and getBeardStylesInstance():FindStyle(hv:getBeardModel())
    return bs and bs:getLevel() or 0
end

--- A category's rows for the mirror o: { key, label, name / item / def, color }. Kept per mirror.
function LK.mirrorRows(o, c)
    o._zedRows = o._zedRows or {}
    if o._zedRows[c.id] then return o._zedRows[c.id] end
    local rows, p = {}, o.character
    if c.id == "hair" then
        for _, st in ipairs(o.hairList or {}) do
            local n = styleName(st)
            rows[#rows + 1] = { key = "h:" .. n, label = hairWord(n), name = n }
        end
    elseif c.id == "beard" then
        for _, st in ipairs(o.beardList or {}) do
            local n = styleName(st)
            rows[#rows + 1] = { key = "b:" .. n, label = beardWord(n), name = n }
        end
    elseif c.id == "hairdye" or c.id == "bearddye" then
        local ok = c.id == "hairdye" or (p and not p:isFemale() and beardLevel(p) >= 1)
        if ok and type(o.itemsDyeList) == "table" then
            for _, it in ipairs(o.itemsDyeList) do
                rows[#rows + 1] = { key = "d:" .. tostring(it:getFullType()), label = it:getDisplayName(), item = it,
                    color = dyeColor(it) }
            end
        end
    else
        local list = o.makeupList and o.makeupList[c.list]
        for _, def in ipairs(type(list) == "table" and list or {}) do
            local label
            if def.name then
                local k = "MakeUpType_" .. tostring(def.name)
                label = getText(k)
                if label == k then label = nil end
            end
            if not label then
                local it = instanceItem and instanceItem(def.item)
                label = it and it:getDisplayName() or tostring(def.item)
            end
            rows[#rows + 1] = { key = "m:" .. tostring(def.name or def.item), label = label, def = def }
        end
    end
    o._zedRows[c.id] = rows
    return rows
end

--- The categories shown for the mirror o: those with rows, and the make-up worn now (it can be removed)
function LK.mirrorCats(o)
    local out = {}
    local tat = LS_AMcache and LS_AMcache['tattoo']
    for _, c in ipairs(LK.MCATS) do
        if not c.tattoo or tat then
            local rows = LK.mirrorRows(o, c)
            if #rows > 0 or (c.list and o.character and LK.wornFor(o.character, c.id)) then out[#out + 1] = c end
        end
    end
    return out
end

--- Has the category been changed since the mirror opened (the mod's undo slot is set, or it was removed here)
function LK.mirrorChanged(o, c, s)
    if s and s.pick and s.pick[c.id] == "__remove" then return true end
    local v = o[c.slot]
    if c.list then return v ~= 0 end
    return v ~= false and v ~= nil
end

--- Try a row on (the mod's previews, without its window's pictures)
function LK.mirrorTry(o, c, row, s)
    local p = o.character
    if not p then return end
    local hv = p:getHumanVisual()
    if c.id == "hair" then
        if not o.resetHairChange then o.resetHairChange = hv:getHairModel() end
        hv:setHairModel(row.name)
    elseif c.id == "beard" then
        if not o.resetBeardChange then o.resetBeardChange = hv:getBeardModel() end
        hv:setBeardModel(row.name)
    elseif c.id == "hairdye" or c.id == "bearddye" then
        local col = row.color
        if not col then return end
        if c.id == "hairdye" then
            if not o.resetHairColor then o.resetHairColor = hv:getHairColor() end
            hv:setHairColor(ImmutableColor.new(col.r, col.g, col.b, 1))
            o.hairDyeItem = row.item
        else
            if not o.resetBeardColor then o.resetBeardColor = hv:getBeardColor() end
            hv:setBeardColor(ImmutableColor.new(col.r, col.g, col.b, 1))
            o.beardDyeItem = row.item
        end
    else
        if o[c.slot] == 0 then o[c.slot] = LK.wornFor(p, c.id) end
        local cur = LK.wornFor(p, c.id)
        if cur then p:removeWornItem(cur) end
        local it = instanceItem and instanceItem(row.def.item)
        if it then p:setWornItem(it:getBodyLocation(), it) end
    end
    if s then s.pick[c.id] = row.key end
    p:resetModel()
    if sendVisual then sendVisual(p) end
end

local function tattooRemoved(s)
    for _, c in ipairs(LK.MCATS) do
        if c.tattoo and s.pick[c.id] == "__remove" then return true end
    end
    return false
end

--- Undo one category (the mod's per-category reset; a removal done here is put back from the mod's own snapshot)
function LK.mirrorUndo(o, c, s)
    local p = o.character
    if not p then return end
    if s.pick[c.id] == "__remove" and c.list and o[c.slot] == 0 then
        local orig = o.mO and o.mO[c.mo]
        if orig and not LK.wornFor(p, c.id) then p:setWornItem(orig:getBodyLocation(), orig) end
        s.pick[c.id] = nil
        o.acidBrush = tattooRemoved(s)
        p:resetModel()
        if sendVisual then sendVisual(p) end
        return
    end
    o:onResetChange({ internal = c.slot })
    s.pick[c.id] = nil
end

--- Remove the make-up (or tattoo) worn for a category (the mod's Remove)
function LK.mirrorRemove(o, c, s)
    o:onRemoveMakeup({ internal = c.id })
    s.pick[c.id] = "__remove"
end

function LK.mirrorUndoAll(o, s)
    o:onResetChangeAll(_stubBtn)
    o.resetHairChange, o.resetBeardChange = false, false   -- (the mod's own leaves these set)
    for _, c in ipairs(LK.MCATS) do
        if s.pick[c.id] == "__remove" then LK.mirrorUndo(o, c, s) end
    end
    s.pick = {}
    o.acidBrush = false
end

function LK.mirrorApply(o) o:onConfirmChanges(nil) end
function LK.mirrorDiscard(o) o:close() end

-- the window's own steps, while ZeD has it: made as the mod makes it, never drawn
local function zedInit(o)
    o.resetSpecificButton, o.resetAllButton, o.playermodel = _stubBtn, _stubBtn, _stubModel
    o.mO = o.mO or {}
    local p = o.character
    if p then
        for _, c in ipairs(LK.MCATS) do
            if c.mo and (not c.tattoo or (LS_AMcache and LS_AMcache['tattoo'])) then o.mO[c.mo] = LK.wornFor(p, c.id) end
        end
    end
end
local function zedShow(o)
    LK.mirror = o
    LK._mirrorAt = nowMs()
    LK._mirrorScroll = true
    local pn = o.character and o.character:getPlayerNum() or 0
    pcall(ZeD_CharacterWindow.openTab, pn, "identity")
end
local function zedGone(o)
    if LK.mirror == o then LK.mirror = nil end
end

local function wrapMirror()
    local C = LSMirrorMenu
    if not (C and type(C.new) == "function") or C._zedLooks then return end
    local orig = C.new
    C._zedLooks = orig
    C.new = function(cls, X, Y, W, H, pn, ...)
        local o = orig(cls, X, Y, W, H, pn, ...)
        if o and LK.mirrorInZeD(pn) then
            o._zed = true
            o.initialise = zedInit
            o.addToUIManager = zedShow
            o.setVisible = noop
            o.removeFromUIManager = zedGone
            o.bringToTop = noop
        end
        return o
    end
end
LK.wrapMirror = wrapMirror

-- the Character window closed while the mirror is up: Discard, as the mod's window's close box
function LK.mirrorTick()
    local o = LK.mirror
    if not o then return end
    if nowMs() - LK._mirrorAt < 1500 then return end
    local pn = o.character and o.character:getPlayerNum() or 0
    if not (ZeD_CharacterWindow and ZeD_CharacterWindow.isOpen and ZeD_CharacterWindow.isOpen(pn)) then
        pcall(LK.mirrorDiscard, o)
        LK.mirror = nil
    end
end

-- the section ------------------------------------------------------------
local function mst(win)
    local s = win._lkm
    if not s or s.of ~= LK.mirror then
        s = { of = LK.mirror, open = {}, pick = {}, zones = {} }
        win._lkm = s
    end
    return s
end

local MROW = 22   -- design units: a row

-- the section's items at width w, y from its top: head, the missing line, each category's fold (its rows, Undo
-- and Remove when open), the foot's three buttons
local function mlay(win, w, o)
    local T, Mo = ZeD.T, ZeD.Molecules
    local s = mst(win)
    local pad = T.sp.sm
    local cw = w - pad * 2
    local f2 = T.fontF2
    local step = fh(f2) + T.px(2)
    local L = { items = {}, rows = {} }
    local function add(it) L.items[#L.items + 1] = it; return it end
    local y = T.px(12)
    L.head = { y = y }
    y = y + T.px(20) + T.sp.afterGroove
    -- what the mod looked for and did not find nearby
    local miss = {}
    local male = o.character and not o.character:isFemale()
    local tat = LS_AMcache and LS_AMcache['tattoo']
    for _, t in ipairs(LK.MTOOLS) do
        if (not t.male or male) and (not t.tattoo or tat) and not (o.itemsList and o.itemsList[t.key]) then
            local sc = getScriptManager and getScriptManager():FindItem(t.item)
            miss[#miss + 1] = sc and sc:getDisplayName() or t.key
        end
    end
    if #miss > 0 then
        for _, ln in ipairs(wrap(tr("UI_ZeD_Mirror_Missing", table.concat(miss, ", ")), f2, cw)) do
            L.rows[#L.rows + 1] = { s = ln, x = pad, y = y }; y = y + step
        end
        y = y + T.px(6)
    end
    local rh = math.max(T.px(MROW), fh(f2) + T.px(6))
    for _, c in ipairs(LK.mirrorCats(o)) do
        local rows = LK.mirrorRows(o, c)
        local open = s.open[c.id] == true
        add({ kind = "fold", id = "lsm:fold:" .. c.id, cat = c, x = pad, y = y, w = cw, h = T.px(20), n = #rows, open = open })
        y = y + T.px(20)
        if open then
            for i, r in ipairs(rows) do
                add({ kind = "row", id = "lsm:row:" .. c.id .. ":" .. tostring(i), cat = c, row = r, x = pad, y = y, w = cw, h = rh })
                y = y + rh
            end
            if c.list and o.character and LK.wornFor(o.character, c.id) then
                local brush = not c.tattoo or (o.itemsList and o.itemsList.MakeupTattooBrush ~= nil)
                add({ kind = "remove", id = "lsm:remove:" .. c.id, cat = c, x = pad, y = y, w = cw, h = rh, off = not brush })
                y = y + rh
            end
            if LK.mirrorChanged(o, c, s) then
                add({ kind = "undo", id = "lsm:undo:" .. c.id, cat = c, x = pad, y = y, w = cw, h = rh })
                y = y + rh
            end
            y = y + T.px(4)
        end
    end
    -- the foot: Undo all at the left, Discard and Apply at the right (the default rightmost)
    y = y + T.px(8)
    local bh = T.buttonH
    local wa, wd, wu = Mo.buttonW(tr("UI_ZeD_Mirror_Apply")), Mo.buttonW(tr("UI_ZeD_Mirror_Discard")), Mo.buttonW(tr("UI_ZeD_Mirror_UndoAll"))
    add({ kind = "btn", id = "lsm:undoall", x = pad, y = y, w = wu, h = bh })
    add({ kind = "btn", id = "lsm:apply", x = pad + cw - wa, y = y, w = wa, h = bh })
    add({ kind = "btn", id = "lsm:discard", x = pad + cw - wa - T.px(8) - wd, y = y, w = wd, h = bh })
    y = y + bh
    L.h = y + T.px(8)
    return L
end

local function anyChanged(o, s)
    for _, c in ipairs(LK.MCATS) do if LK.mirrorChanged(o, c, s) then return true end end
    return false
end

function LK.mirrorHeight(win, w)
    local o = LK.mirror
    if not (o and o.character) or o.character:getPlayerNum() ~= LK.pnOf(win) then
        if win._lkm then win._lkm.L = nil end
        return 0
    end
    local s = mst(win)
    s.L = mlay(win, w, o)
    return s.L.h
end

-- an item's action (click or A)
local function mAct(win, it)
    local o = LK.mirror
    if not o then return end
    local s = mst(win)
    local k = it.kind
    if k == "fold" then s.open[it.cat.id] = not s.open[it.cat.id]
    elseif k == "row" then LK.mirrorTry(o, it.cat, it.row, s)
    elseif k == "remove" then if it.off then return end LK.mirrorRemove(o, it.cat, s)
    elseif k == "undo" then LK.mirrorUndo(o, it.cat, s)
    elseif it.id == "lsm:undoall" then if not anyChanged(o, s) then return end LK.mirrorUndoAll(o, s)
    elseif it.id == "lsm:discard" then LK.mirrorDiscard(o)
    elseif it.id == "lsm:apply" then LK.mirrorApply(o)
    end
    sound()
end

local function mHelp(o, s, it)
    local k = it.kind
    if k == "row" then return tr("UI_ZeD_Mirror_HelpRow")
    elseif k == "remove" then return it.off and tr("UI_ZeD_Mirror_NeedBrush") or getText("Tooltip_H_RemoveMakeupCat")
    elseif k == "undo" then return getText("Tooltip_H_ResetSpecific")
    elseif it.id == "lsm:undoall" then return getText("Tooltip_H_ResetAll")
    elseif it.id == "lsm:discard" then return getText("Tooltip_H_CloseNoSave")
    elseif it.id == "lsm:apply" then return getText("Tooltip_H_CloseSave")
    end
    return nil
end

local _mRowOpts, _mBtnOpts = {}, {}
function LK.mirrorDraw(panel, win, x, top, w, viewY, viewH)
    local T, Mo, At = ZeD.T, ZeD.Molecules, ZeD.Atoms
    local o = LK.mirror
    local s = win._lkm
    local L = s and s.L
    if not (o and L) then return end
    s.top, s.x = top, x
    local pad = T.sp.sm
    local f2 = T.fontF2
    local mx, my = panel:getMouseX(), panel:getMouseY()
    local Fo = ZeD.Input and ZeD.Input.Focus
    local live = mx >= x and mx < x + w and my >= viewY and my < viewY + viewH
        and not (Fo and Fo.cuesVisible and Fo.cuesVisible())
    local ho = _mRowOpts
    ho.noArrow, ho.inset, ho.h, ho.hover, ho.focus = true, 0, T.px(20), nil, nil
    Mo.drawCategoryRow(panel, x + pad, top + L.head.y, w - pad * 2, getText("ContextMenu_H_Appearance"), nil, true, ho)
    local dc, tc, ac = T.textDim, T.text, T.accent
    for _, r in ipairs(L.rows) do
        panel:drawText(r.s, x + r.x, top + r.y, dc.r, dc.g, dc.b, dc.a or 1, f2)
    end
    local zones = s.zones
    for i = #zones, 1, -1 do zones[i] = nil end
    local changedAny = anyChanged(o, s)
    for _, it in ipairs(L.items) do
        local ix, iy = x + it.x, top + it.y
        local vis = iy + it.h >= viewY and iy <= viewY + viewH
        local hover = live and mx >= ix and mx < ix + it.w and my >= iy and my < iy + it.h
        local foc = focusOf(win, it.id)
        if vis then
            if it.kind == "fold" then
                ho.noArrow, ho.inset, ho.h, ho.hover, ho.focus = false, T.px(6), it.h, hover, foc
                Mo.drawCategoryRow(panel, ix, iy, it.w, LK.catName(it.cat), it.n, it.open, ho)
                if LK.mirrorChanged(o, it.cat, s) then
                    local cap = tr("UI_ZeD_Mirror_Changed")
                    local f1 = T.fontF1
                    At.drawTextRight(panel, cap, ix + it.w - T.px(6), iy + math.floor((it.h - fh(f1)) / 2), f1, ac)
                end
            elseif it.kind == "btn" then
                local bo = _mBtnOpts
                local label, variant, off
                if it.id == "lsm:apply" then label, variant = tr("UI_ZeD_Mirror_Apply"), "primary"
                elseif it.id == "lsm:discard" then label, variant = tr("UI_ZeD_Mirror_Discard"), "default"
                else label, variant, off = tr("UI_ZeD_Mirror_UndoAll"), "default", not changedAny end
                bo.hover, bo.focus, bo.win, bo.disabled = hover, foc, win, off and true or false
                bo.help = mHelp(o, s, it)
                Mo.drawButton(panel, ix, iy, it.w, it.h, label, variant, false, nil, bo)
            else
                -- a row: hover wash, a square mark (filled: worn now from here), its words; Remove and Undo in the
                -- same place, the words in the accent (dim while Remove cannot be done)
                if hover and not it.off then
                    local hc = T.hover or T.surf3
                    panel:drawRect(ix, iy, it.w, it.h, hc.a or 0.5, hc.r, hc.g, hc.b)
                end
                if foc and ZeD.Focus and ZeD.Focus.mark then ZeD.Focus.mark(panel, ix, iy, it.w, it.h, foc) end
                local ty = iy + math.floor((it.h - fh(f2)) / 2)
                local tx = ix + T.px(14)
                if it.kind == "row" then
                    local sq = T.px(6)
                    local sy = iy + math.floor((it.h - sq) / 2)
                    local picked = s.pick[it.cat.id] == it.row.key
                    if picked then panel:drawRect(ix + T.px(4), sy, sq, sq, 1, ac.r, ac.g, ac.b)
                    else panel:drawRectBorder(ix + T.px(4), sy, sq, sq, dc.a or 1, dc.r, dc.g, dc.b) end
                    local col = it.row.color
                    if col then
                        local sw = T.px(10)
                        panel:drawRect(tx, iy + math.floor((it.h - sw) / 2), sw, sw, 1, col.r, col.g, col.b)
                        tx = tx + sw + T.px(6)
                    end
                    local c = picked and ac or tc
                    panel:drawText(At.truncateText(it.row.label, f2, ix + it.w - tx), tx, ty, c.r, c.g, c.b, c.a or 1, f2)
                else
                    local label = tr(it.kind == "remove" and "UI_ZeD_Mirror_Remove" or "UI_ZeD_Mirror_Undo")
                    local c = it.off and dc or ac
                    panel:drawText(label, tx, ty, c.r, c.g, c.b, c.a or 1, f2)
                end
            end
            if (hover or foc) and it.kind ~= "fold" then help(win, mHelp(o, s, it)) end
        end
        local y0, y1 = math.max(viewY, iy), math.min(viewY + viewH, iy + it.h)
        if y1 > y0 then zones[#zones + 1] = { x = ix, y = y0, w = it.w, h = y1 - y0, it = it } end
    end
end

function LK.mirrorClick(win, x, y)
    local s = win._lkm
    if not (s and LK.mirror) then return false end
    for _, z in ipairs(s.zones or {}) do
        if inRect(z, x, y) then mAct(win, z.it); return true end
    end
    return false
end

function LK.mirrorFocusables(win)
    local s = win._lkm
    local L = s and s.L
    if not (L and s.top and LK.mirror) then return {} end
    local out = {}
    for _, it in ipairs(L.items) do
        local item = it
        local ends = it.id == "lsm:apply" or it.id == "lsm:discard"
        out[#out + 1] = { id = it.id, x = s.x + it.x, y = s.top + it.y, w = it.w, h = it.h, onFocus = noop,
            onActivate = function(w)
                mAct(w or win, item)
                if ends then LK.landAfterMirror(w or win) end
            end }
    end
    return out
end

--- Where the pad lands once Apply or Discard took the section away (QA, Dec 3 2026: it fell to the last trait at
--- the page's foot): Beauty's Show scores, now where the section was, else the photo.
function LK.landAfterMirror(win)
    local Fo = ZeD.Input and ZeD.Input.Focus
    if not (Fo and Fo.focusByIdSoon) then return end
    local id = (LK.beautyOn() and LK.pnOf(win) == 0) and "lsb:show" or "identity:photo"
    LK._landed = id
    Fo.focusByIdSoon(win, "charTabContent", id)
end

function LK.mirrorKey(win)
    local s = win._lkm
    local L = s and s.L
    return tostring(LK.mirror ~= nil) .. ":" .. tostring(L and #L.items) .. ":" .. tostring(L and L.h)
end

function LK.mirrorTakeScroll(win)
    if not LK._mirrorScroll or not LK.mirror then return false end
    LK._mirrorScroll = false
    return true
end

local function registerMirror()
    pcall(require, "ZeD/IdentityTab")
    if not (ZeD.IdentityTab and ZeD.IdentityTab.addSection) then return end
    ZeD.IdentityTab.addSection({ id = "lsmirror", order = 10, height = LK.mirrorHeight, draw = LK.mirrorDraw,
        focusables = LK.mirrorFocusables, onClick = LK.mirrorClick, key = LK.mirrorKey, takeScroll = LK.mirrorTakeScroll })
end
registerMirror()

-- ---------------------------------------------------------------------------
-- THE WARDROBE'S QUESTION
-- ---------------------------------------------------------------------------
-- the mod's three lines, one under the other (the ones it hides with " " left out)
function LK.wardrobeText()
    local out = {}
    for _, k in ipairs({ "UI_WardrobeText", "UI_WardrobeText2", "UI_WardrobeText3" }) do
        local s = getText(k)
        if s and s ~= "" and s ~= " " and s ~= k then out[#out + 1] = s end
    end
    return table.concat(out, "\n")
end

-- Yes: the mod's Confirm (its setClothes); No: nothing
function LK.onWardrobeAnswer(character, button, optionName)
    if not (button and button.internal == "YES") then return end
    if LSWardrobeContextMenu and LSWardrobeContextMenu.setClothes then
        LSWardrobeContextMenu.setClothes(character, optionName)
    end
end

--- Ask before a wardrobe set is replaced, as the game's question. True when it asked.
function LK.askWardrobe(character, optionName)
    if not (character and ISModalDialog and ISModalDialog.new) then return false end
    local pn = character.getPlayerNum and character:getPlayerNum() or 0
    local ok, dlg = pcall(ISModalDialog.new, ISModalDialog, 0, 0, 320, 160, LK.wardrobeText(), true, character,
        LK.onWardrobeAnswer, pn, optionName)
    if not (ok and dlg) then return false end
    dlg:initialise()
    dlg:addToUIManager()
    if JoypadState and JoypadState.players[pn + 1] and setJoypadFocus then setJoypadFocus(pn, dlg) end
    return true
end

local function wrapWardrobe()
    local W = LSWardrobeContextMenu
    if not (W and type(W.onSetAction) == "function") or W._zedLooks then return end
    local orig = W.onSetAction
    W._zedLooks = orig
    W.onSetAction = function(character, optiontype, ...)
        character = character or (getPlayer and getPlayer())
        if getSoundManager then pcall(function() getSoundManager():playUISound("UI_Button_SELECT") end) end
        if LK.askWardrobe(character, optiontype) then return end
        return orig(character, optiontype, ...)
    end
end
LK.wrapWardrobe = wrapWardrobe

local function onStart()
    wrapWardrobe()
    wrapIcon()
    wrapMirror()
end
pcall(wrapIcon)
pcall(wrapMirror)
if Events then
    if Events.OnGameStart then Events.OnGameStart.Add(onStart) end
    if Events.OnTick then
        Events.OnTick.Add(function()
            pcall(LK.beautyTick)
            pcall(LK.mirrorTick)
        end)
    end
end
