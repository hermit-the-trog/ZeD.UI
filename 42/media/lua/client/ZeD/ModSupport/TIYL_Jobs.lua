-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/TIYL_Jobs.lua
-- ============================================================================
-- THIS IS YOUR LIFE: THE NEWSPAPER OF JOBS. Client; an organism, the "tiylJobs" view of the desk, full screen
-- (TIYL_Screen.lua). It stands in for the mod's TIYLProfessionSelect: it comes up where the game's occupation
-- screen would, while a hometown's character is made with the mod's Custom profession option on.
--
-- The mod's:  the diner table and the newspaper spread at the mod's place and size, the 25 jobs' cells on it (the
--             mod's own boxes on its art), its ink circle round the picked job, its clipping with the job's details,
--             the modded jobs' corner; its words (UI_TIYL_Profession_*; the details are the mod's lines: the points,
--             the description, the starting skills, the free traits, the ability, the known recipes).
-- ZeD's:      the details' print and scroll bar, the modded jobs' list (ZeD's list on the paper, no panel), the band
--             at the foot (Back; Return to classifieds, Accept position; Return to newspaper, View profession), the
--             controller's walk and mark. Over the art in ZeD's Light colors; the band in the player's theme.
-- Gone:       the ink circle drawn under the pointer as it moves (the circle marks only the picked job), the dark veil
--             over the page behind the clipping and the modded jobs.
--
-- Controller: the D-pad walks the cells (and the modded jobs' corner) and the band; A picks a job (its clipping) or
-- presses; on the clipping Up and Down read the details; B goes back one step (the clipping or the list to the
-- paper, the paper to the step before).
-- ============================================================================
require "ZeD/ModSupport/TIYL_Screen"

local Z = ZeD and ZeD.TIYL
if not (Z and Z.modOn and Z.modOn() and ZeD_TIYLScreen) then return end

local MM = ZeD.MainMenu

local ART = "media/textures/ui/TIYL_Profession_Spread_Tabled.png"
local TABLE = "media/textures/ui/TIYL_Diner_Table.png"
local CLIPPING = "media/textures/ui/TIYL_Job_Clipping.png"
local CIRCLES = { "media/textures/ui/Circle1.png", "media/textures/ui/Circle2.png", "media/textures/ui/Circle3.png",
                  "media/textures/ui/Circle4.png", "media/textures/ui/Circle5.png", "media/textures/ui/Circle6.png" }
local ART_W, ART_H = 2048, 1208
local CLIP_ASPECT = 2048 / 1208
-- the jobs the paper prints, and each one's box on the art (the mod's PROFESSION_IDS and PROFESSION_RECTS)
local JOB_IDS = { "burglar", "burgerflipper", "carpenter", "chef", "constructionworker", "doctor", "electrician",
    "engineer", "farmer", "fireofficer", "fisherman", "fitnessinstructor", "lumberjack", "mechanics", "metalworker",
    "nurse", "parkranger", "policeofficer", "rancher", "repairman", "securityguard", "smither", "tailor", "veteran",
    "unemployed" }
local JOB_RECTS = {
    farmer = { 80, 429, 430, 121 }, fisherman = { 80, 550, 430, 131 }, lumberjack = { 80, 681, 430, 163 },
    parkranger = { 80, 844, 430, 154 }, rancher = { 80, 998, 430, 182 },
    smither = { 530, 279, 435, 114 }, repairman = { 530, 393, 435, 147 }, tailor = { 530, 540, 435, 118 },
    burgerflipper = { 530, 848, 435, 192 }, chef = { 530, 1040, 435, 140 },
    fireofficer = { 1015, 100, 445, 160 }, policeofficer = { 1015, 260, 445, 137 }, doctor = { 1015, 420, 445, 141 },
    fitnessinstructor = { 1019, 561, 442, 91 }, nurse = { 1015, 652, 445, 168 }, burglar = { 1015, 857, 445, 116 },
    securityguard = { 1015, 973, 445, 177 },
    veteran = { 1470, 85, 480, 112 }, carpenter = { 1470, 245, 480, 92 }, constructionworker = { 1475, 331, 460, 142 },
    electrician = { 1475, 473, 460, 142 }, engineer = { 1475, 615, 460, 147 }, mechanics = { 1475, 762, 460, 125 },
    metalworker = { 1475, 887, 460, 65 }, unemployed = { 1490, 952, 440, 133 },
}
local MORE_RECT = { 1490, 1092, 440, 68 }   -- the modded jobs' corner (MODDED_TRIGGER_RECT)
local KNOWN = {}
for _, id in ipairs(JOB_IDS) do KNOWN[id] = true end

-- the game's occupation screen (its list of jobs is the one the mod reads)
local function prof() return Z.prof() end

local function signed(n) n = tonumber(n) or 0; if n > 0 then return "+" .. n end; return tostring(n) end

-- a Java list's names, read with fn
local function names(list, fn)
    local out = {}
    if not list then return out end
    for i = 0, list:size() - 1 do
        local ok, v = pcall(fn, list:get(i))
        if ok and v and v ~= "" then out[#out + 1] = tostring(v) end
    end
    return out
end

-- the clipping's lines for a job (the mod's professionDetails): { text, kind = "title" | "head" | "text" }
local function details(def)
    local L = {}
    local function add(t, k) L[#L + 1] = { text = tostring(t or ""), kind = k or "text" } end
    local none = getText("UI_TIYL_Profession_None")
    add(Z.jobName(def), "title")
    add(getText("UI_TIYL_Profession_TraitPointAdjustment", signed(def:getCost())))
    local desc = def:getDescription()
    if desc and desc ~= "" then add(desc) end
    local skills = {}
    local boosts = def:getXpBoosts()
    if boosts then
        for perk, level in pairs(transformIntoKahluaTable(boosts)) do
            skills[#skills + 1] = PerkFactory.getPerkName(perk) .. " +" .. tostring(level:intValue())
        end
        table.sort(skills)
    end
    add(getText("UI_TIYL_Profession_StartingSkills"), "head")
    add(#skills > 0 and table.concat(skills, ", ") or none)
    local traits = names(def:getGrantedTraits(), function(t)
        local d = CharacterTraitDefinition.getCharacterTraitDefinition(t)
        return d and d:getLabel()
    end)
    add(getText("UI_TIYL_Profession_GrantedTraits"), "head")
    add(#traits > 0 and table.concat(traits, ", ") or none)
    local abilities = false
    pcall(function() abilities = TIYL.Settings.abilitiesEnabled() end)
    if abilities and TIYL.Abilities then
        add(getText("UI_TIYL_Profession_Ability"), "head")
        local ab = TIYL.Abilities.definitions and TIYL.Abilities.definitions[def:getType():getName()]
        if ab then
            -- (the ability's key, as the game names the key bound to it)
            local key = ""
            pcall(function() key = " (" .. tostring(getKeyName(getCore():getKey(TIYL.Abilities.KEY_BINDING))) .. ")" end)
            add(tostring(TIYL.Abilities.getName(ab)) .. key)
            add(TIYL.Abilities.getDescription(ab))
            local charges = ab.charges and (" " .. getText("UI_TIYL_Profession_UsesPerActivation", tostring(ab.charges))) or ""
            add(getText("UI_TIYL_Profession_Cooldown", tostring(ab.cooldownHours)) .. charges)
        else
            add(getText("UI_TIYL_Profession_NoAbility"))
        end
    end
    local recipes = names(def:getGrantedRecipes(), function(r)
        local n = tostring(r)
        return getRecipeDisplayName(n) or n
    end)
    add(getText("UI_TIYL_Profession_KnownRecipes"), "head")
    add(#recipes > 0 and table.concat(recipes, ", ") or none)
    return L
end

-- ============================================================================
ZeD_TIYLJobs = ZeD_TIYLScreen:derive("ZeD_TIYLJobs")

function ZeD_TIYLJobs:new()
    local o = ZeD_TIYLScreen.new(self, "tiylJobs")
    o.def = nil        -- the job on the clipping
    o.cell = nil       -- its cell on the paper (nil: one of the modded jobs)
    o.circle = nil     -- its ink circle (one of the mod's six, picked as the job is picked)
    o.compat = false   -- the modded jobs' list is up
    o.fromCompat = false
    return o
end

function ZeD_TIYLJobs:onShow()
    ZeD_TIYLScreen.onShow(self)
    self.def, self.cell, self.circle, self.compat, self.fromCompat = nil, nil, nil, false, false
    self.scrolls = {}
    self:readExtra()
end

-- the jobs the paper does not print (another mod's), by name (refreshProfessionPages), and every job by its id
function ZeD_TIYLJobs:readExtra()
    local out, byId = {}, {}
    local p = prof()
    local items = p and p.listboxProf and p.listboxProf.items or nil
    if items then
        for _, e in ipairs(items) do
            local id = e.item:getType():getName()
            if byId[id] == nil then byId[id] = e.item end
            if not KNOWN[id] then out[#out + 1] = e.item end
        end
    end
    self._jobs, self._jobsOf, self._jobsN, self._cells = byId, items, items and #items or 0, nil
    table.sort(out, function(a, b) return string.lower(Z.jobName(a)) < string.lower(Z.jobName(b)) end)
    self.extra = out
end

-- A cell of the paper: its job (nil: the game has none by that id), its press and its help. The page asks for all 25 on
-- every frame (Dec 22 2026: each walked the game's whole list of jobs), so the list is read once, and again only when
-- it is another list or has another number of jobs; a cell is made again when its job is another one.
function ZeD_TIYLJobs:cellOf(i, id)
    local p = prof()
    local items = p and p.listboxProf and p.listboxProf.items or nil
    if not self._jobs or self._jobsOf ~= items or self._jobsN ~= (items and #items or 0) then self:readExtra() end
    local cells = self._cells
    if not cells then cells = {}; self._cells = cells end
    local c, def = cells[i], self._jobs[id]
    if not c or c.def ~= def then
        c = { def = def, fn = def and function() self:open(def, i) end or nil,
              opts = { row = 10, col = i, help = def and Z.jobName(def) or nil } }
        cells[i] = c
    end
    return c
end

-- the paper's place and size (the mod's artLayout, ZeD's foot for its footer)
function ZeD_TIYLJobs:artLayout()
    local foot = self:footH()
    local aw = (self.width - 30) * 0.82
    local ah = (self.height - foot - 20) * 0.82
    local s = math.min(aw / ART_W, ah / ART_H)
    local w, h = ART_W * s, ART_H * s
    return { x = (self.width - w) / 2, y = 10 + ((self.height - foot - 20) - h) / 2, w = w, h = h, s = s }
end
local function onArt(a, r) return { x = a.x + r[1] * a.s, y = a.y + r[2] * a.s, w = r[3] * a.s, h = r[4] * a.s } end

-- the clipping's place: the middle of the page at the mod's 840 wide, by the mod's 1920 x 1080 scale
function ZeD_TIYLJobs:clipLayout()
    local s = self:scale()
    local w = math.min(840 * s, self.width - 70)
    local h = math.min(w / CLIP_ASPECT, self.height - self:footH() - 40)
    w = h * CLIP_ASPECT
    return { x = (self.width - w) / 2, y = (self.height - self:footH() - h) / 2, w = w, h = h }
end

-- ---------------------------------------------------------------------------
-- ACTIONS
-- ---------------------------------------------------------------------------
function ZeD_TIYLJobs:open(def, cell)
    if not def then return end
    MM.clickSound()
    self.def, self.cell = def, cell
    self.circle = cell and Z.tex(CIRCLES[ZombRand(#CIRCLES) + 1]) or nil
    self.fromCompat = self.compat
    self.compat = false
    self.lines = details(def)
    self.scrolls.details = 0
    self.focusId = "accept"
end

function ZeD_TIYLJobs:returnToPaper()
    MM.clickSound()
    local back = self.fromCompat
    local cell = self.cell
    self.def, self.cell, self.circle, self.fromCompat = nil, nil, nil, false
    self.compat = back
    self.focusId = back and nil or (cell and ("cell:" .. cell) or nil)
end

function ZeD_TIYLJobs:openCompat()
    if #(self.extra or {}) == 0 then return end
    MM.clickSound()
    self.compat = true
    self.compatSel = self.compatSel or 1
    self.focusId = nil
end

function ZeD_TIYLJobs:closeCompat()
    MM.clickSound()
    self.compat = false
    self.focusId = "more"
end

function ZeD_TIYLJobs:back()
    if self.def then self:returnToPaper(); return end
    if self.compat then self:closeCompat(); return end
    Z.jobsBack()
end
function ZeD_TIYLJobs:accept() if self.def then Z.confirmJob(self.def) end end
function ZeD_TIYLJobs:enter() if self.def then self:accept() end end

-- ---------------------------------------------------------------------------
-- DRAWING
-- ---------------------------------------------------------------------------
function ZeD_TIYLJobs:prerender()
    local W, H = self:beginFrame()
    self:drawRect(0, 0, W, H, 1, 0.02, 0.02, 0.02)
    Z.drawCover(self, Z.tex(TABLE), W, H)
    local a = self:artLayout()
    local art = Z.tex(ART)
    if art then self:drawTextureScaled(art, a.x, a.y, a.w, a.h, 1, 1, 1, 1) end
    self._art = a
end

function ZeD_TIYLJobs:render()
    local a = self._art or self:artLayout()
    local btns
    if self.def then
        -- the picked job's ink circle, then its clipping over the paper
        if self.cell and self.circle then self:drawCircle(onArt(a, JOB_RECTS[JOB_IDS[self.cell]])) end
        self:drawClipping()
        btns = { Z.btn("again", getText("UI_TIYL_Profession_ReturnToClassifieds"), function() self:returnToPaper() end),
                 Z.btn("accept", getText("UI_TIYL_Profession_AcceptPosition"), function() self:accept() end, "primary") }
    elseif self.compat then
        self:drawCompat()
        btns = { Z.btn("close", getText("UI_TIYL_Profession_ReturnToNewspaper"), function() self:closeCompat() end),
                 Z.btn("view", getText("UI_TIYL_Profession_ViewProfession"), function()
                     self:open(self.extra[self.compatSel or 1], nil) end, "primary", not self.extra[self.compatSel or 1]) }
    else
        for i, id in ipairs(JOB_IDS) do
            local r = onArt(a, JOB_RECTS[id])
            local c = self:cellOf(i, id)
            self:artStop("cell:" .. i, r.x, r.y, r.w, r.h, c.fn, c.opts)
        end
        if #(self.extra or {}) > 0 then
            local r = onArt(a, MORE_RECT)
            self:artStop("more", r.x, r.y, r.w, r.h, function() self:openCompat() end, { row = 11, col = 1 })
        end
        btns = { Z.btn("back", getText("UI_TIYL_Common_Back"), function() self:back() end) }
    end
    self:drawFoot(btns, nil)
    self:endFrame()
end

-- the mod's ink circle over a cell, at its own shape, a little past the cell's edges (drawJobCircle)
function ZeD_TIYLJobs:drawCircle(r)
    local t = self.circle
    if not t or r.w <= 0 then return end
    local nw, nh = t:getWidthOrig(), t:getHeightOrig()
    local asp = (nh > 0) and (nw / nh) or 1.5
    local cw = r.w * 1.02
    local ch = cw / asp
    if ch < r.h * 1.02 then ch = r.h * 1.02; cw = ch * asp end
    self:drawTextureScaled(t, r.x + r.w / 2 - cw / 2, r.y + r.h / 2 - ch / 2, cw, ch, 1, 1, 1, 1)
end

-- the clipping: the mod's paper and heading, the job's lines in ZeD's print in the mod's ink, read by scrolling
function ZeD_TIYLJobs:drawClipping()
    local T = ZeD.T
    local c = self:clipLayout()
    local paper = Z.tex(CLIPPING)
    if paper then self:drawTextureScaled(paper, c.x, c.y, c.w, c.h, 1, 1, 1, 1) end
    local ink = Z.INK
    local f1, f2, f3 = T.fontF1, T.fontF2, T.fontF3
    local head = getText("UI_TIYL_Profession_ClippingHeader")
    self:drawText(head, c.x + (c.w - MM.textW(f3, head)) / 2, c.y + c.h * 0.19, ink.r, ink.g, ink.b, 1, f3)
    -- the details' pane (the mod's box on the clipping)
    local px, py, pw, ph = c.x + c.w * 0.065, c.y + c.h * 0.27, c.w * 0.87, c.h * 0.49
    local sbW = T.sp.scrollbarW
    local tw = pw - sbW - T.px(8)
    -- lay the lines out
    local rows, total = {}, 0
    for _, l in ipairs(self.lines or {}) do
        local f = (l.kind == "title") and f1 or f2
        local gap = (l.kind == "head") and T.px(8) or T.px(2)
        for _, w in ipairs(ZeD.Atoms.wrapText(l.text, f, tw)) do
            rows[#rows + 1] = { t = w, f = f, kind = l.kind, y = total + gap }
            total = total + gap + MM.fontH(f)
            gap = 0
        end
    end
    local sc = math.max(0, math.min(self.scrolls.details or 0, math.max(0, total - ph)))
    self.scrolls.details = sc
    self._boxes.details = { x = px, y = py, w = pw, h = ph, step = MM.fontH(f2) + T.px(2) }
    self:setStencilRect(px, py, pw, ph)
    for _, r in ipairs(rows) do
        local y = py + r.y - sc
        if y + MM.fontH(r.f) > py and y < py + ph then
            -- (headings in the mod's red ink, the rest in its brown)
            local col = (r.kind == "head") and Z.INK_RED or ink
            self:drawText(r.t, px, y, col.r, col.g, col.b, 1, r.f)
        end
    end
    self:clearStencilRect()
    if total > ph then
        MM.scrollBar(self, self.kind .. ":details:bar", px + pw - sbW, py, sbW, ph, sc, total,
            function(v) self.scrolls.details = v end, { step = self._boxes.details.step })
    end
    -- the pane is one stop for the controller: Up and Down read it (dirFirst)
    self._detail = { total = total, h = ph }
    self:artStop("details", px, py, pw, ph, nil, { row = 10, col = 1 })
end

-- the modded jobs: in the page's middle, the mod's heading and a ZeD list of the jobs, straight on the newspaper with
-- no panel of ZeD's under them (the director, Dec 1 2026)
function ZeD_TIYLJobs:drawCompat()
    local T = ZeD.T
    local s = self:scale()
    local w = math.min(760 * s, self.width - 80)
    local h = math.min(650 * s, self.height - self:footH() - 60)
    local x, y = (self.width - w) / 2, (self.height - self:footH() - h) / 2
    local f1, f3, th, td = T.fontF1, T.fontF3, T.textHead, T.textDim
    local head = getText("UI_TIYL_Profession_AdditionalHeading")
    local sub = getText("UI_TIYL_Profession_AdditionalSubtitle")
    local ty = y + T.px(14)
    self:drawText(head, x + (w - MM.textW(f1, head)) / 2, ty, th.r, th.g, th.b, th.a or 1, f1)
    ty = ty + MM.fontH(f1) + T.px(6)
    for _, l in ipairs(ZeD.Atoms.wrapText(sub, f3, w - T.px(40))) do
        self:drawText(l, x + (w - MM.textW(f3, l)) / 2, ty, td.r, td.g, td.b, td.a or 1, f3)
        ty = ty + MM.fontH(f3) + T.px(2)
    end
    ty = ty + T.px(10)
    local rows = {}
    local rh = math.max(T.px(52), MM.fontH(T.fontF2) + MM.fontH(f3) + T.px(14))
    for i, def in ipairs(self.extra or {}) do
        rows[#rows + 1] = { h = rh, def = def, sel = (i == (self.compatSel or 1)), help = Z.jobName(def),
            fn = function() self.compatSel = i; self:open(def, nil) end }
    end
    self:drawList("compat", x + T.px(16), ty, w - T.px(32), y + h - T.px(16) - ty, rows, function(p, r, rx, ry, rw, rhh, onFocus)
        local tc = onFocus and T.textOnFocus or T.text
        local dc = onFocus and T.textOnFocus or T.textDim
        local icon = r.def:getTexture()
        local lx = rx + T.px(10)
        local isz = T.px(36)
        if icon then
            p:drawTextureScaledAspect(icon, lx, ry + math.floor((rhh - isz) / 2), isz, isz, 1, 1, 1, 1)
            lx = lx + isz + T.px(10)
        end
        local f2 = T.fontF2
        p:drawText(ZeD.Atoms.truncateText(Z.jobName(r.def), f2, rx + rw - lx - T.px(10)), lx, ry + T.px(6), tc.r, tc.g, tc.b, tc.a or 1, f2)
        p:drawText(getText("UI_TIYL_Profession_TraitPointAdjustment", signed(r.def:getCost())), lx, ry + T.px(8) + MM.fontH(f2), dc.r, dc.g, dc.b, dc.a or 1, f3)
    end)
end

-- ---------------------------------------------------------------------------
-- CONTROLLER
-- ---------------------------------------------------------------------------
-- on the clipping's details Up and Down read on while there is more that way
function ZeD_TIYLJobs:dirFirst(dir)
    if self.focusId ~= "details" or not self._detail or (dir ~= "up" and dir ~= "down") then return false end
    local d = self._detail
    local sc = self.scrolls.details or 0
    local step = self._boxes.details and self._boxes.details.step or ZeD.T.px(20)
    local maxS = math.max(0, d.total - d.h)
    if dir == "up" and sc > 0 then self.scrolls.details = math.max(0, sc - step * 3); return true end
    if dir == "down" and sc < maxS then self.scrolls.details = math.min(maxS, sc + step * 3); return true end
    return false
end

-- (drawn in ZeD's Light colors over the mod's art, the foot in the player's theme: TIYL_Screen.lua's Z.inLight)
Z.lightPage(ZeD_TIYLJobs)

MM.addView("tiylJobs", "tiylJobsWin", function() return ZeD_TIYLJobs:new() end)
