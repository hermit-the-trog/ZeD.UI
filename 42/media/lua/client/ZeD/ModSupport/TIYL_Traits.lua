-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/TIYL_Traits.lua
-- ============================================================================
-- THIS IS YOUR LIFE: THE TRAIT ASSESSMENT FORM. Client; an organism, the "tiylTraits" view of the desk, full screen
-- (TIYL_Screen.lua). It stands in for the mod's TIYLTraitSelect, after a job is taken on the newspaper.
--
-- The mod's:  the diner table, the newspaper under the form and the form at the mod's place and size, and the form's
--             boxes: the good traits, the bad traits, the traits taken, the major skills, the job, the points left, the
--             form's status; its rules (a free trait stays, a trait the sandbox turns off or one that clashes with a
--             taken one cannot be taken, the saved builds); its words (UI_TIYL_Trait_*, UI_TIYL_Common_*).
-- ZeD's:      each box is ZeD's list (rows, the selection wash, a status dot for the cost, the scroll bar) on the
--             form's paper with no well of its own, in ZeD's Light colors (the director, Dec 1 2026), the
--             skills ZeD's level bars, the print, the band at the foot (in the player's theme) (Back to jobs, Filed assessments, File, Remove,
--             Clear form, Randomise, Approve and continue) with ZeD's questions for naming and removing a build.
-- Gone:       the see-through row tints, the mod's own pop-up dialogs (the questions are asked in the band).
-- The game's occupation screen stays the engine: its addTrait / removeTrait / PointToSpend keep the points, as on
-- ZeD's own Traits window.
--
-- Controller: the D-pad walks the rows of the four boxes and the band; A takes or gives back a trait (or presses);
-- X Randomise; Y the filed assessments; B Back to jobs (or Cancel on a question).
-- ============================================================================
require "ZeD/ModSupport/TIYL_Screen"
require "OptionScreens/CharacterCreationProfession"

local Z = ZeD and ZeD.TIYL
if not (Z and Z.modOn and Z.modOn() and ZeD_TIYLScreen) then return end

local MM = ZeD.MainMenu
local UI = MM.ui

local ART = "media/textures/ui/TIYL_Trait_Assessment_Tabled.png"
local TABLE = "media/textures/ui/TIYL_Diner_Table.png"
local PAPER = "media/textures/ui/TIYL_Profession_Spread_Tabled.png"
local ART_W, ART_H = 2048, 1208
local PAPER_W, PAPER_H = 1706, 975
-- the form's boxes on its art, x y w h (the mod's layoutUI and prerender)
local BOX = { good = { 195, 262, 805, 680 }, bad = { 1057, 262, 820, 680 }, chosen = { 195, 1008, 805, 106 },
              skills = { 1057, 1008, 820, 106 }, job = { 1320, 109, 165, 48 }, points = { 1320, 157, 165, 45 },
              status = { 1568, 158, 218, 44 } }
local MARK = string.char(171)   -- the build in use, in the pop-up (a guillemet, as ZeD's Traits window marks it)

local function prof() return Z.prof() end

-- the taken trait's place in the game's list, or nil
local function takenAt(p, t)
    for i, e in ipairs(p.listboxTraitSelected.items) do if e.item == t then return i end end
    return nil
end
-- why a trait cannot be taken now (the mod's unavailableReason), or nil
local function whyNot(p, t)
    if not p:isTraitEnabled(t) then return getText("UI_TIYL_Trait_UnavailableSetting") end
    for _, e in ipairs(p.listboxTraitSelected.items) do
        local c = e.item
        if c ~= t and t:isMutuallyExclusive(c) then return getText("UI_TIYL_Trait_Incompatible", c:getLabel()) end
    end
    return nil
end

-- the saved builds' names (the game's file), as the mod sorts them
local function buildNames()
    local out = {}
    for name, b in pairs(BCRC.readSaveFile()) do if name and b then out[#out + 1] = name end end
    table.sort(out, function(a, b) return string.lower(a) < string.lower(b) end)
    return out
end
-- a build's name the mod accepts (its saveBuildValidate)
local function validName(t)
    t = tostring(t or "")
    return t ~= "" and not t:find("/", 1, true) and not t:find("\\", 1, true) and not t:find(":", 1, true)
        and not t:find(";", 1, true) and not t:find('"', 1, true)
end

-- ============================================================================
ZeD_TIYLTraits = ZeD_TIYLScreen:derive("ZeD_TIYLTraits")

function ZeD_TIYLTraits:new()
    local o = ZeD_TIYLScreen.new(self, "tiylTraits")
    o.build = nil     -- the filed assessment in use (its name)
    return o
end

function ZeD_TIYLTraits:createChildren()
    ISPanel.createChildren(self)
    self.field = UI.newEntry(self)
    self.field:setVisible(false)
    self.field.onCommandEntered = function() self._enterAt = MM.now(); self:saveBuild() end
    self.field.onEscape = function() self:setConfirm(false) end
end

function ZeD_TIYLTraits:onShow()
    ZeD_TIYLScreen.onShow(self)
    self.scrolls = {}
    self.field:setVisible(false)
    self:readTraits()
    self._rows = nil
    self.names = buildNames()
end

-- the traits the form lists (the mod's populate: every trait with a cost, good cheapest first, bad dearest first)
function ZeD_TIYLTraits:readTraits()
    local good, bad = {}, {}
    local all = CharacterTraitDefinition.getTraits()
    for i = 0, all:size() - 1 do
        local t = all:get(i)
        if not t:isFree() and t:getCost() ~= 0 then
            if t:getCost() > 0 then good[#good + 1] = t else bad[#bad + 1] = t end
        end
    end
    table.sort(good, function(a, b) if a:getCost() == b:getCost() then return a:getLabel() < b:getLabel() end; return a:getCost() < b:getCost() end)
    table.sort(bad, function(a, b) if a:getCost() == b:getCost() then return a:getLabel() < b:getLabel() end; return a:getCost() > b:getCost() end)
    self.good, self.bad = good, bad
end

-- ---------------------------------------------------------------------------
-- ACTIONS (the mod's, on the game's occupation screen)
-- ---------------------------------------------------------------------------
function ZeD_TIYLTraits:toggle(t)
    local p = prof()
    if not p then return end
    local i = takenAt(p, t)
    if i then
        if t:isFree() then return end
        p:removeTrait(i)
    elseif not whyNot(p, t) then
        p:addTrait(t)
    else
        return
    end
    MM.clickSound()
    p:checkXPBoost()
end

function ZeD_TIYLTraits:clear()
    local p = prof()
    if not p then return end
    MM.clickSound()
    p:resetTraits()
end

-- the mod's Randomise: the game's random traits, the job kept
function ZeD_TIYLTraits:random()
    local p = prof()
    if not p then return end
    MM.clickSound()
    local job = p.profession
    p:randomizeTraits()
    for i, e in ipairs(p.listboxProf.items) do
        if e.item == job then p.listboxProf.selected = i; p:onSelectProf(job); break end
    end
end

-- a filed assessment loaded (the mod's onLoadBuild: only one whose job the game has)
function ZeD_TIYLTraits:loadBuild(name)
    local p = prof()
    if not p then return end
    local b = BCRC.readSaveFile()[name]
    local fields = b and luautils.split(b, ";")
    local job = fields and fields[1]
    local known = false
    for _, e in ipairs(p.listboxProf.items) do if e.item:getType():getName() == job then known = true end end
    if not known then print("[ZeD] This Is Your Life: that assessment's job is not in the game: " .. tostring(job)); return end
    MM.clickSound()
    local names = buildNames()
    self.names = names
    local idx = 0
    for i, n in ipairs(names) do if n == name then idx = i end end
    -- (the game's loadBuild reads a combo box's options and selection: a stand-in with the names)
    CharacterCreationProfession.loadBuild(p, { options = names, selected = idx })
    if p.profession then TIYL.ProfessionChosen = p.profession:getType():getName() end
    p:checkXPBoost()
    self.build = name
end

function ZeD_TIYLTraits:openBuilds()
    local items = {}
    self.names = buildNames()
    for _, n in ipairs(self.names) do
        local text = n
        if n == self.build then text = text .. "  " .. MARK end
        items[#items + 1] = { text = text, fn = function() self:loadBuild(n) end }
    end
    if #items == 0 then return end
    for _, b in ipairs(self._specs) do
        if b.id == "builds" then
            MM.openPopup("tiylBuilds", items, { x = self:getAbsoluteX() + b.x, y = self:getAbsoluteY() + b.y, w = b.w, h = b.h }, true)
            return
        end
    end
end

-- File: the name asked in the band (the build in use, or the job's name numbered past the ones filed)
function ZeD_TIYLTraits:askName()
    local p = prof()
    if not (p and p.profession) then return end
    local text = self.build
    if not text then
        text = p.profession:getLabel()
        local filed = BCRC.readSaveFile()
        if filed[text] then
            local n = 1
            while filed[text .. " " .. n] do n = n + 1 end
            text = text .. " " .. n
        end
    end
    self:setConfirm("save")
    self.field:setText(tostring(text))
    if ZeD.selectDefault then ZeD.selectDefault(self.field) end
end

-- the build written to the game's file (the mod's onSaveBuildConfirmed); a name in use asks first
function ZeD_TIYLTraits:saveBuild(replace)
    local p = prof()
    local name = replace and (self._replace or "") or (self.field:getText() or "")
    if not (p and p.profession) or not validName(name) then return end
    local filed = BCRC.readSaveFile()
    if not replace and filed[name] and name ~= self.build then
        self._replace = name
        self:setConfirm("replace")
        return
    end
    local line = p.profession:getType():getName() .. ";"
    for _, e in ipairs(p.listboxTraitSelected.items) do
        if not e.item:isFree() then line = line .. e.item:getType():getName() .. ";" end
    end
    filed[name] = line
    BCRC.writeSaveFile(filed)
    self.names = buildNames()
    self.build = name
    self._replace = nil
    self:setConfirm(false)
    MM.clickSound()
end

function ZeD_TIYLTraits:removeBuild()
    if self.build then
        local filed = BCRC.readSaveFile()
        filed[self.build] = nil
        BCRC.writeSaveFile(filed)
        self.names = buildNames()
        self.build = nil
    end
    self:setConfirm(false)
end

-- a question in the band: "save" (the name), "replace", "delete"; the controller lands on the answer that keeps
local SAFE = { replace = "confirm:no", delete = "confirm:no" }
function ZeD_TIYLTraits:setConfirm(mode)
    if self.confirm == mode then return end
    if mode and not self.confirm then self._backFocus = self.focusId end
    self.confirm = mode
    MM.ctx.open = nil
    if mode == "save" then
        self.field:setVisible(true)
        self.field:focus()
    else
        self.field:setVisible(false)
        if self.field:isFocused() then self.field:unfocus() end
    end
    self.focusId = mode and (SAFE[mode] or "confirm:yes") or self._backFocus
    if not mode then self._backFocus = nil end
end

function ZeD_TIYLTraits:back()
    if self.confirm == "replace" then self:renameBuild(); return end   -- (one step back, as its Cancel)
    if self.confirm then self:setConfirm(false); return end
    Z.traitsBack()
end
function ZeD_TIYLTraits:continue() Z.traitsContinue() end
function ZeD_TIYLTraits:enter() if not self.confirm then self:continue() end end

-- ---------------------------------------------------------------------------
-- DRAWING
-- ---------------------------------------------------------------------------
-- the form's place and size (the mod's artLayout: 78 percent of the room above its footer, ZeD's foot here)
function ZeD_TIYLTraits:artLayout()
    local foot = self:footH()
    local s = math.min(self.width * 0.78 / ART_W, (self.height - foot) * 0.78 / ART_H)
    local w, h = ART_W * s, ART_H * s
    return { x = (self.width - w) / 2, y = (self.height - foot - h) / 2, w = w, h = h, s = s }
end
local function onArt(a, r) return { x = a.x + r[1] * a.s, y = a.y + r[2] * a.s, w = r[3] * a.s, h = r[4] * a.s } end

function ZeD_TIYLTraits:prerender()
    local W, H = self:beginFrame()
    self:drawRect(0, 0, W, H, 1, 0.015, 0.012, 0.01)
    Z.drawCover(self, Z.tex(TABLE), W, H)
    -- the newspaper under the form (the mod's newspaperLayout)
    local foot = self:footH()
    local ps = math.min((W - 30) * 0.82 / PAPER_W, (H - foot - 20) * 0.82 / PAPER_H)
    local pw, ph = PAPER_W * ps, PAPER_H * ps
    local paper = Z.tex(PAPER)
    if paper then self:drawTextureScaled(paper, (W - pw) / 2, 10 + ((H - foot - 20) - ph) / 2, pw, ph, 1, 1, 1, 1) end
    local a = self:artLayout()
    local art = Z.tex(ART)
    if art then self:drawTextureScaled(art, a.x, a.y, a.w, a.h, 1, 1, 1, 1) end
    local p = prof()
    if not p then return end
    self:drawBoxes(a, p)
    self:drawFormWords(a, p)
    -- (the band and its name field off the art, in the player's own theme)
    Z.inPlayer(self.drawBand, self, p)
end

-- The rows of the two lists and of the traits taken. Every trait is held against every one taken for its note (the
-- game's isMutuallyExclusive), about a thousand calls into the game, so they are kept while nothing they are made of
-- moves (Dec 22 2026): the traits taken, the job, the two lists and the rows' heights (the text's size).
function ZeD_TIYLTraits:rowsNow(p, twoLine, one)
    local taken = p.listboxTraitSelected.items
    local k = self._rows
    if k and k.p == p and k.job == p.profession and k.good == self.good and k.bad == self.bad
        and k.twoLine == twoLine and k.one == one and #k.taken == #taken then
        local same = true
        for i = 1, #taken do if k.taken[i] ~= taken[i].item then same = false; break end end
        if same then return k end
    end
    k = { p = p, job = p.profession, twoLine = twoLine, one = one, taken = {}, rows = {}, chosen = {} }
    for i = 1, #taken do k.taken[i] = taken[i].item end
    for _, side in ipairs({ "good", "bad" }) do
        local rows = {}
        k[side], k.rows[side] = self[side], rows
        for _, t in ipairs(self[side] or {}) do
            local at = takenAt(p, t)
            local why = (not at) and whyNot(p, t) or nil
            local note
            if at then note = getText(t:isFree() and "UI_TIYL_Trait_IncludedWithPosition" or "UI_TIYL_Trait_Selected")
            else note = why or tostring(t:getDescription() or "") end
            rows[#rows + 1] = { h = twoLine, trait = t, sel = at ~= nil, off = why ~= nil, note = UI.plain(note),
                help = UI.plain(t:getDescription()), fn = function() self:toggle(t) end }
        end
    end
    -- the traits taken (the job's own marked as the mod marks them; a click gives one back)
    local chosen = {}
    for _, e in ipairs(p.listboxTraitSelected.items) do chosen[#chosen + 1] = e.item end
    table.sort(chosen, function(x, y) if x:getCost() == y:getCost() then return x:getLabel() < y:getLabel() end; return x:getCost() < y:getCost() end)
    local rows = k.chosen
    for _, t in ipairs(chosen) do
        rows[#rows + 1] = { h = one, trait = t, compact = true, help = UI.plain(t:getDescription()),
            fn = (not t:isFree()) and function() self:toggle(t) end or nil }
    end
    if #rows == 0 then rows[1] = { h = one, empty = getText("UI_TIYL_Trait_NoneSelected") } end
    self._rows = k
    return k
end

-- the four lists
function ZeD_TIYLTraits:drawBoxes(a, p)
    local T = ZeD.T
    local f2, f3 = T.fontF2, T.fontF3
    local twoLine = MM.fontH(f2) + MM.fontH(f3) + T.px(12)
    local one = MM.fontH(f2) + T.px(8)
    local k = self:rowsNow(p, twoLine, one)
    local r = onArt(a, BOX.good)
    self:drawList("good", r.x, r.y, r.w, r.h, k.rows.good, ZeD_TIYLTraits.drawTraitRow)
    r = onArt(a, BOX.bad)
    self:drawList("bad", r.x, r.y, r.w, r.h, k.rows.bad, ZeD_TIYLTraits.drawTraitRow)
    r = onArt(a, BOX.chosen)
    self:drawList("chosen", r.x, r.y, r.w, r.h, k.chosen, ZeD_TIYLTraits.drawTraitRow)
    -- the major skills (the game's starting skills: a level bar and the XP boost)
    local rows = {}
    for _, it in ipairs(p.listboxXpBoost.items) do
        rows[#rows + 1] = { h = one, skill = it.text, perk = it.item.perk, level = it.item.level, stop = true }
    end
    r = onArt(a, BOX.skills)
    self:drawList("skills", r.x, r.y, r.w, r.h, rows, ZeD_TIYLTraits.drawSkillRow)
end

-- a trait's row: its picture, its name, what it costs or gives (a status dot for the kind), the mod's note under it
function ZeD_TIYLTraits.drawTraitRow(p, r, x, y, w, h, onFocus)
    local T = ZeD.T
    local f2, f3 = T.fontF2, T.fontF3
    local tc, d = T.text, T.textDim
    if r.off then tc = T.textDim end
    if onFocus then tc, d = T.textOnFocus, T.textOnFocus end
    if r.empty then
        ZeD.Molecules.drawEmptyLine(p, x + T.px(10), y + T.px(4), w - T.px(20), r.empty)
        return
    end
    local t = r.trait
    local top = r.compact and (y + math.floor((h - MM.fontH(f2)) / 2)) or (y + T.px(5))
    local isz = T.px(18)
    local tex = t:getTexture()
    if tex then p:drawTextureScaledAspect(tex, x + T.px(8), top + math.floor((MM.fontH(f2) - isz) / 2), isz, isz, r.off and T.disabledAlpha or 1, 1, 1, 1) end
    local cost = t:getCost()
    local right = (r.compact and t:isFree()) and getText("IGUI_GameStats_Free") or ((cost > 0) and ("-" .. cost) or ("+" .. math.abs(cost)))
    local rw = MM.textW(f2, right)
    local rx = x + w - T.px(10) - rw
    p:drawText(right, rx, top, d.r, d.g, d.b, d.a or 1, f2)
    local dsz = T.px(7)
    if cost ~= 0 then ZeD.Atoms.drawStatusDot(p, rx - T.px(8) - dsz, top + math.floor((MM.fontH(f2) - dsz) / 2), (cost > 0) and T.positive or T.danger, dsz) end
    local nx = x + T.px(8) + isz + T.px(8)
    p:drawText(ZeD.Atoms.truncateText(tostring(t:getLabel()), f2, rx - T.px(20) - dsz - nx), nx, top, tc.r, tc.g, tc.b, tc.a or 1, f2)
    if not r.compact and r.note and r.note ~= "" then
        p:drawText(ZeD.Atoms.truncateText(r.note, f3, x + w - T.px(10) - nx), nx, top + MM.fontH(f2) + T.px(2), d.r, d.g, d.b, d.a or 1, f3)
    end
end

-- a skill's row: its name, ZeD's ten-step level bar, the XP boost (the game's +75 / +100 / +125 percent)
function ZeD_TIYLTraits.drawSkillRow(p, r, x, y, w, h, onFocus)
    local T = ZeD.T
    local f2, f3 = T.fontF2, T.fontF3
    local tc, d = T.text, T.textDim
    if onFocus then tc, d = T.textOnFocus, T.textOnFocus end
    local mid = y + math.floor(h / 2)
    local lvl = math.max(0, math.min(10, r.level or 0))
    local pct = ""
    if r.perk ~= Perks.Fitness and r.perk ~= Perks.Strength then
        pct = (lvl >= 3) and "+125%" or ((lvl == 2) and "+100%" or "+75%")
    end
    local pctW = MM.textW(f3, "+125%")
    local px = x + w - T.px(10) - pctW
    if pct ~= "" then p:drawText(pct, px + pctW - MM.textW(f3, pct), mid - math.floor(MM.fontH(f3) / 2), d.r, d.g, d.b, d.a or 1, f3) end
    local lvX = px - T.px(10) - MM.textW(f2, "10")
    p:drawText(tostring(lvl), lvX, mid - math.floor(MM.fontH(f2) / 2), tc.r, tc.g, tc.b, tc.a or 1, f2)
    local barW = T.px(56)
    local bx = lvX - T.px(8) - barW
    local bh = ZeD.Atoms.fillBarCompactH()
    ZeD.Atoms.drawSegFill(p, bx, mid - math.floor(bh / 2), barW, bh, 10, lvl, T.accent)
    p:drawText(ZeD.Atoms.truncateText(tostring(r.skill), f2, bx - T.px(14) - x), x + T.px(10), mid - math.floor(MM.fontH(f2) / 2), tc.r, tc.g, tc.b, tc.a or 1, f2)
end

-- the form's three written boxes: the job, the points left, the form's status, in ZeD's print and the mod's ink
function ZeD_TIYLTraits:drawFormWords(a, p)
    local T = ZeD.T
    local pts = p:PointToSpend()
    local job = p.profession and Z.jobName(p.profession) or getText("UI_TIYL_Common_Unknown")
    local function centred(text, box, font, c)
        local r = onArt(a, box)
        -- (QA Dec 1, 1280x800: "Custom O..." and "ASSESSMENT B...": a word too wide steps down ZeD's faces first)
        local room = r.w - T.px(8)
        for _, f in ipairs({ font, T.fontF3, T.fontF5 }) do
            if f then font = f; if MM.textW(f, tostring(text)) <= room then break end end
        end
        local t = ZeD.Atoms.truncateText(tostring(text), font, room)
        self:drawText(t, r.x + (r.w - MM.textW(font, t)) / 2, r.y + (r.h - MM.fontH(font)) / 2, c.r, c.g, c.b, 1, font)
    end
    local ink = Z.INK
    centred(job, BOX.job, T.fontF1, ink)
    centred(tostring(pts), BOX.points, T.fontF1, (pts < 0) and { r = 0.65, g = 0.08, b = 0.06 } or { r = 0.13, g = 0.40, b = 0.06 })
    centred(getText(pts < 0 and "UI_TIYL_Trait_AssessmentIncomplete" or "UI_TIYL_Trait_AssessmentBalanced"), BOX.status, T.fontF2, Z.INK_RED)
end

function ZeD_TIYLTraits:drawBand(p)
    local T = ZeD.T
    local pts = p:PointToSpend()
    if self.confirm == "save" then
        local ask = ZeD.tr("UI_ZeD_Traits_AskName")
        local valid = validName(self.field:getText())
        self:drawFoot({ Z.btn("confirm:no", getText("UI_btn_cancel"), function() self:setConfirm(false) end),
                        Z.btn("confirm:yes", getText("UI_TIYL_Common_File"), function() self:saveBuild() end, "primary", not valid) }, ask, false)
        local first = self.width
        for _, b in ipairs(self._specs) do if b.row == 1000 then first = math.min(first, b.x) end end
        local fx = MM.bandFieldX(ask)
        local fh = T.px(24)
        local by = self.height - self:stripH() - MM.bandH()
        UI.styleEntry(self.field, fx, by + math.floor((MM.bandH() - fh) / 2), math.max(T.px(80), first - T.px(12) - fx), fh)
        UI.fieldStop(self, self.field, "field:band", fx, by, math.max(T.px(80), first - T.px(12) - fx), MM.bandH(), 1000, 0)
    elseif self.confirm == "replace" then
        self:drawFoot({ Z.btn("confirm:no", getText("UI_btn_cancel"), function() self:renameBuild() end),
                        Z.btn("confirm:yes", ZeD.tr("UI_ZeD_Traits_Replace"), function() self:saveBuild(true) end, "danger") },
                      ZeD.tr("UI_ZeD_Traits_AskReplace", tostring(self._replace or "")), false)
    elseif self.confirm == "delete" then
        self:drawFoot({ Z.btn("confirm:no", getText("UI_btn_cancel"), function() self:setConfirm(false) end),
                        Z.btn("confirm:yes", getText("UI_TIYL_Common_Remove"), function() self:removeBuild() end, "danger") },
                      ZeD.tr("UI_ZeD_Traits_AskDelete", tostring(self.build or "")), false)
    else
        local filed = getText("UI_TIYL_Trait_FiledAssessments")
        if self.build then filed = self.build end
        -- (the names are read from the disk when the form opens and when they change, not on every frame: Dec 22 2026)
        if not self.names then self.names = buildNames() end
        self:drawFoot({
            Z.btn("back", getText("UI_TIYL_Trait_BackToJobs"), function() self:back() end),
            Z.btn("builds", filed, function() self:openBuilds() end, nil, #self.names == 0),
            Z.btn("file", getText("UI_TIYL_Common_File"), function() self:askName() end),
            Z.btn("remove", getText("UI_TIYL_Common_Remove"), function() self:setConfirm("delete") end, nil, self.build == nil),
            Z.btn("clear", getText("UI_TIYL_Trait_ClearForm"), function() self:clear() end),
            Z.btn("random", getText("UI_TIYL_Trait_Randomise"), function() self:random() end),
            Z.btn("continue", getText("UI_TIYL_Trait_ApproveContinue"), function() self:continue() end, "primary", pts < 0,
                pts < 0 and getText("UI_TIYL_Trait_BalanceTooltip") or nil) }, nil)
    end
end

function ZeD_TIYLTraits:render() self:endFrame() end

-- ---------------------------------------------------------------------------
-- CONTROLLER AND KEYS
-- ---------------------------------------------------------------------------
-- (a question in the band keeps the D-pad on its answers and its field)
function ZeD_TIYLTraits:dirFirst(dir)
    if not self.confirm then return false end
    if dir == "left" or dir == "right" then ZeD_MMWindow.joyDir(self, dir) end
    local f = tostring(self.focusId or "")
    if not (f:find("^confirm:") or f == "field:band") then self.focusId = SAFE[self.confirm] or "confirm:yes" end
    self._edge = nil
    return true
end
function ZeD_TIYLTraits:joyX() if not self.confirm then self:random() end end
function ZeD_TIYLTraits:joyY() if not self.confirm then self:openBuilds() end end

function ZeD_TIYLTraits:getFooterPrompts()
    if self.confirm then return { { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") }, { glyph = "B", label = getText("UI_Cancel") } } end
    return { { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") }, { glyph = "X", label = ZeD.btnCase(getText("UI_TIYL_Trait_Randomise")) },
             { glyph = "Y", label = getText("UI_TIYL_Trait_FiledAssessments") }, { glyph = "B", label = ZeD.btnCase(getText("UI_btn_back")) } }
end

-- back from the question of a name already used to the name, still typed
function ZeD_TIYLTraits:renameBuild()
    local name = tostring(self._replace or "")
    self:setConfirm("save")
    self.field:setText(name)
end

function ZeD_TIYLTraits:keyEscape()
    if self.confirm == "replace" then self:renameBuild(); return true end
    if self.confirm then self:setConfirm(false); return true end
    self:back()
    return true
end
function ZeD_TIYLTraits:keyOther(key)
    -- (the Return that filed a name must not also approve the form)
    if key == Keyboard.KEY_RETURN and self._enterAt and MM.now() - self._enterAt < 400 then return true end
    if self.field:isFocused() then return false end
    return ZeD_TIYLScreen.keyOther(self, key)
end

-- (drawn in ZeD's Light colors over the mod's art, the foot in the player's theme: TIYL_Screen.lua's Z.inLight)
Z.lightPage(ZeD_TIYLTraits)

MM.addView("tiylTraits", "tiylTraitsWin", function() return ZeD_TIYLTraits:new() end)
