-- ZeD-UI/42/media/lua/client/ZeD/ZeD_MainMenuTraits.lua
-- ============================================================================
-- OCCUPATION AND TRAITS ON THE MONITOR: the occupation-and-traits step of
-- character creation. Client-side; an organism.
--
-- A ZeD window in place of vanilla's CharacterCreationProfession. Vanilla's
-- screen stays built and hidden as the engine: its lists hold the occupations
-- and traits, its onSelectProf / addTrait / removeTrait keep every rule (free
-- traits from the occupation, traits that exclude each other, the points with
-- the sandbox's free points and negative-trait penalty), checkXPBoost gives
-- the starting skills, its builds file and randomizer are used as they are,
-- and its NEXT / BACK run as vanilla. Its setVisible(true) is redirected here.
--
-- Option B (Ache's pick, Dec 5 2026; Hermit said build it, Dec 6):
--   top       three lists side by side: the occupations (picture, name, the
--             points it gives); Positive (n); Negative (n). One click picks
--             an occupation or takes a trait.
--   bottom    one framed card in three panes:
--             the card: what the occupation or trait under the pointer does
--               (else the chosen occupation): its picture, name and cost, its
--               description laid out, its skill boosts
--             Starting skills: the level, the skill, the XP boost, a bar
--             the chosen traits: Free (the occupation's marked with its
--               name), Positive, Negative; one click gives one back
--   title     the points left (a red square when overspent: Next waits)
--   band      Back | Builds..., Random, Reset traits | Next
-- ============================================================================

require "ZeD/ZeD_MainMenu"
require "ZeD/ZeD_MainMenuSaves"
require "OptionScreens/CharacterCreationProfession"
require "ZeD/ZeD_GameCall"

local MM = ZeD.MainMenu
local U  = MM.U
local UI = MM.ui

-- design units
local HEAD_H, PROF_H, TRAIT_H, SKILL_H = 26, 60, 30, 26   -- (PROF_H 60: was 50, the buckles crowded at 4K; Hermit, Nov 28 2026: "space them out")
local PROF_PIC_W, PROF_PIC_H, TRAIT_ICON = 42, 30, 18
local TOP_SHARE = 0.53   -- the lists' part of the room; the card has the rest (the mockup's split)

-- (Hermit, Nov 28 2026: "Use the belt buckle art in the new game professions selection") each profession row shows the
-- belt's buckle for it (media/textures/ZeD/buckles/buckle_<id>.png, 58 x 40 texels, ZeD_Belt.lua), drawn at the
-- largest whole multiple that fits the row, nearest filtered, so its pixels stay square. The id is the profession's
-- name after "base:", as the belt reads it. A profession with no buckle (a mod's) keeps its own icon.
local BUCKLE_DIR, BUCKLE_W, BUCKLE_H, NEAREST = "media/textures/ZeD/buckles/buckle_", 58, 40, 3
local _buckles = {}
local function profBuckle(pr)
    local id = nil
    pcall(function() id = pr:getType():getName() end)
    if id == nil then return nil end
    id = string.lower(tostring(id)):match("([^:]+)$")
    if not id then return nil end
    local t = _buckles[id]
    if t == nil then
        t = false
        pcall(function() t = Texture.getSharedTexture(BUCKLE_DIR .. id .. ".png", NEAREST) or false end)
        _buckles[id] = t
    end
    return t or nil
end
ZeD_MainMenuTraitsBuckle = profBuckle   -- (for QA's check: the texture a profession row draws, or nil)

local function ms() return MainScreen and MainScreen.instance end
local function prof() local m = ms(); return m and m.charCreationProfession end

-- OTHER MODS' TRAITS (ModSupport/<mod id>.lua; Dec 12 2026). A hook is a table, every function optional, p the game's
-- occupation screen:
--   show(p)            the window comes up
--   frame(p)           each frame, before the lists are read
--   cost(p, trait)     the trait's points when the mod counts others than the registered ones (signed as getCost), or nil
--   choice(p, trait)   a choice a chosen trait needs, a row under it: { label, options = { { id, text, on, pick }, ... } }
--   waits(p)           what Next waits for, in words, or nil
MM.traitHooks = MM.traitHooks or {}
function MM.addTraitHook(id, hook) MM.traitHooks[id] = hook end
local function askHooks(name, trait)
    local p = prof()
    if not p then return nil end
    for id, h in pairs(MM.traitHooks) do
        if h[name] then
            local ok, r = pcall(h[name], p, trait)
            if ok then
                if r ~= nil then return r end
            elseif not h._said then
                h._said = true
                print("[ZeD] Traits: " .. tostring(id) .. ": " .. tostring(r))
            end
        end
    end
    return nil
end
local function costOf(tr) return askHooks("cost", tr) or tr:getCost() end

local function signed(n)
    n = tonumber(n) or 0
    if n > 0 then return "+" .. n end
    return tostring(n)
end

-- ============================================================================
ZeD_MMTraits = ZeD_MMWindow:derive("ZeD_MMTraits")

function ZeD_MMTraits:new()
    local o = ZeD_MMWindow.new(self, "traits")
    o.noResetControl = true
    o.scroll = { 0, 0, 0, 0, 0, 0 }   -- (the three lists, then the card's three panes)
    o.jcol, o.jidx = 1, 1
    o.jlast = {}            -- (each pane's last controller stop)
    o.confirm = false      -- false | "save" | "replace" | "delete"
    return o
end

function ZeD_MMTraits:createChildren()
    ZeD_Window.createChildren(self)
    self.field = UI.newEntry(self)
    self.field:setVisible(false)
    self.field.onCommandEntered = function() self._enterAt = MM.now(); self:saveBuild() end
    self.field.onEscape = function() self:setConfirm(false) end
end

function ZeD_MMTraits:onShow()
    self.confirm = false
    self.field:setVisible(false)
    self.scroll = { 0, 0, 0, 0, 0, 0 }
    self.jcol, self.jidx = 1, 1
    self.jlast = {}
    self._cardKey, self._cardMemo = nil, nil
    local p = prof()
    if p and p.listboxProf then self.jidx = math.max(1, p.listboxProf.selected or 1) end
    self.focusId = nil
    askHooks("show")
end

-- ACTIONS (vanilla's own calls) ---------------------------------------------------

function ZeD_MMTraits:pickProf(i)
    local p = prof()
    if not p or not p.listboxProf.items[i] then return end
    if p.listboxProf.selected ~= i then MM.clickSound() end
    p.listboxProf.selected = i
    p:onSelectProf(p.listboxProf.items[i].item)
end

function ZeD_MMTraits:takeTrait(trait)
    local p = prof()
    if not p then return end
    MM.clickSound()
    p:addTrait(trait)
    p:checkXPBoost()
end

function ZeD_MMTraits:giveBack(i)
    local p = prof()
    local it = p and p.listboxTraitSelected.items[i]
    if not it or it.item:isFree() then return end
    MM.clickSound()
    p:removeTrait(i)
    p:checkXPBoost()
end

function ZeD_MMTraits:random()
    local p = prof()
    if not p then return end
    MM.clickSound()
    p:randomizeTraits()
    self.scroll = { 0, 0, 0, 0, 0, 0 }
    self._reveal = true   -- (the occupation it picked scrolls into sight: drawColumn)
end

function ZeD_MMTraits:clearTraits()
    local p = prof()
    if not p then return end
    MM.clickSound()
    p:resetTraits()
end

function ZeD_MMTraits:next()
    local p = prof()
    if not p or p:PointToSpend() < 0 or askHooks("waits") then return end
    MM.clickSound()
    MM.handOver(p, p.onOptionMouseDown, { internal = "NEXT" })
end

function ZeD_MMTraits:back()
    local p = prof()
    MM.clickSound()
    -- (Dec 22 2026: joining a server with one spawn region lands here with no screen before it, and New Game came up
    -- with the player still connected; the game's own Back leaves the server)
    if p and not MM.respawn and not p.previousScreen and isClient() then
        MM.toVanilla()
        p:onOptionMouseDown({ internal = "BACK" }, 0, 0)
        return
    end
    -- (after a death, Overrides/Respawn.lua: the game's respawn screens go back to the spawn
    -- choice or the death screen themselves, with no previousScreen)
    if not p or (not p.previousScreen and not MM.respawn) then MM.showView("newgame"); return end
    MM.toVanilla()
    p:onOptionMouseDown({ internal = "BACK" }, 0, 0)
end

-- BUILDS (vanilla's saved_builds.txt) ------------------------------------------------

function ZeD_MMTraits:buildItems()
    local p = prof()
    local t = {}
    if not p then return t end
    local cur = p.savedBuilds.options[p.savedBuilds.selected]
    for i, name in ipairs(p.savedBuilds.options) do
        local text = tostring(name)
        if name == cur then text = text .. "  " .. string.char(171) end
        t[#t + 1] = { text = text, fn = function() self:loadBuild(i) end }
    end
    if #t > 0 then t[#t + 1] = "-" end
    t[#t + 1] = { text = ZeD.tr("UI_ZeD_Traits_SaveBuild"), fn = function() self:setConfirm("save") end }
    if cur then t[#t + 1] = { text = ZeD.tr("UI_ZeD_Traits_DeleteBuild", tostring(cur)), fn = function() self:setConfirm("delete") end } end
    return t
end

function ZeD_MMTraits:openBuilds()
    for _, b in ipairs(self._specs) do
        if b.id == "builds" then
            MM.openPopup("builds", self:buildItems(), { x = self:getAbsoluteX() + b.x, y = self:getAbsoluteY() + b.y, w = b.w, h = b.h }, true)
            return
        end
    end
end

function ZeD_MMTraits:loadBuild(i)
    local p = prof()
    if not p then return end
    MM.clickSound()
    p.savedBuilds.selected = i
    CharacterCreationProfession.loadBuild(p, p.savedBuilds)
    self.scroll = { 0, 0, 0, 0, 0, 0 }
    self._reveal = true
end

-- vanilla's saveBuildStep2 with the name from the band's field (its name rules)
-- NG51 (Nov 27 2026): a name a build already has asks first (vanilla wrote over it with no question);
-- replace = true is the question's yes, with the name held from the field
function ZeD_MMTraits:saveBuild(replace)
    local p = prof()
    local name = replace and (self._replaceName or "") or (self.field:getText() or "")
    if not p or not p:saveBuildValidate(name) then return end
    if not replace and p:presetExists(name) then
        self._replaceName = name
        self:setConfirm("replace")
        return
    end
    self._replaceName = nil
    p:saveBuildStep2({ internal = "OK", parent = { entry = { getText = function() return name end } } }, nil)
    self:setConfirm(false)
    MM.clickSound()
end

-- the build goes from the file; the traits on screen stay (vanilla loaded another build)
function ZeD_MMTraits:deleteBuild()
    local p = prof()
    local cur = p and p.savedBuilds.options[p.savedBuilds.selected]
    if cur then
        local builds = BCRC.readSaveFile()
        builds[cur] = nil
        BCRC.writeSaveFile(builds)
        local names = {}
        for k, _ in pairs(builds) do names[#names + 1] = k end
        table.sort(names)
        p.savedBuilds.options = names
        p.savedBuilds.selected = 0
    end
    self:setConfirm(false)
end

-- The answer the controller lands on when a question opens: a question that
-- can lose or write work lands on the answer that stays; Discard, Save, Delete need a deliberate move.
local SAFE_ANSWER = { delete = "confirm:no", replace = "confirm:no" }
function ZeD_MMTraits:setConfirm(mode)
    if self.confirm == mode then return end
    -- (B on a question goes back to the stop it was asked from)
    if mode and not self.confirm then self._backFocus = self.focusId end
    self.confirm = mode
    MM.ctx.open = nil
    if mode == "save" then
        local p = prof()
        local text = p and p.savedBuilds.options[p.savedBuilds.selected] or ""
        if text == "" and p then
            -- NG51 (Nov 27 2026): as vanilla's saveBuildStep1, the occupation's name numbered past the builds that
            -- have it ("Chef 1", "Chef 2")
            text = p:getSelectedProf():getUIName()
            if p:presetExists(text) then
                local n = 1
                while p:presetExists(text .. " " .. n) do n = n + 1 end
                text = text .. " " .. n
            end
        end
        self.field:setText(tostring(text))
        self.field:setVisible(true)
        self.field:focus()
        if ZeD.selectDefault then ZeD.selectDefault(self.field) end   -- (typing replaces the name offered)
    else
        self.field:setVisible(false)
        if self.field:isFocused() then self.field:unfocus() end
    end
    self.focusId = mode and (SAFE_ANSWER[mode] or "confirm:yes") or self._backFocus
    if not mode then self._backFocus = nil end
end

-- ============================================================================
-- THE CARD (option B, Ache's pick, Dec 5 2026; Hermit: "build it", Dec 6): what the occupation or trait under
-- the pointer (or the controller) does, else the chosen occupation. Its words come from the game's description,
-- laid out: the lines the game added for its skill boosts ("+2 Axe") and an occupation's free traits come out of
-- the text and are shown as their own parts; a line that ends in ":" is a heading; a line that starts with a
-- number ("+1.25 vision radius", "33% less ...") puts the number in a column of its own.
-- ============================================================================

-- a description's lines: "\n", <br> and <LINE> each end one; the rest of the markup goes
-- (split by find, not gmatch: an empty line is a nil capture in the game's Lua and would end a gmatch loop)
local function descLines(text)
    local s = tostring(text or "")
    s = s:gsub("<[Bb][Rr]>", "\n")
    s = s:gsub("<LINE>", "\n")
    local out, i, n = {}, 1, #s
    while i <= n do
        local j = s:find("\n", i, true) or (n + 1)
        local p = UI.plain(s:sub(i, j - 1))
        if p ~= "" then out[#out + 1] = p end
        i = j + 1
    end
    return out
end

-- an occupation's or a trait's skill boosts, by the skill's name: { v = 2, n = "+2", name = "Axe" }
local function boosts(def)
    local out = {}
    local map = nil
    pcall(function() map = def:getXpBoosts() end)
    if not map then return out end
    for perk, level in pairs(transformIntoKahluaTable(map)) do
        local v = 0
        pcall(function() v = level:intValue() end)
        out[#out + 1] = { v = v, n = ((v > 0) and "+" or "") .. tostring(v), name = tostring(PerkFactory.getPerkName(perk)) }
    end
    table.sort(out, function(a, b) return a.name < b.name end)
    return out
end

-- the names of the traits an occupation gives for free
local function grantedLabels(def)
    local out = {}
    pcall(function()
        local g = def:getGrantedTraits()
        for i = 0, g:size() - 1 do
            local t = CharacterTraitDefinition.getCharacterTraitDefinition(g:get(i))
            if t then out[#out + 1] = tostring(t:getLabel()) end
        end
    end)
    return out
end

-- a line's leading number, if it has one: "33% less affected by weather" -> "33%", "less affected by weather"
local function splitValue(line)
    return line:match("^([%+%-]?%d[%d%.,]*%%?)%s+(%S.*)$")
end

-- the cost words of a trait as its row shows them
local function traitCost(tr, free)
    if free then return getText("IGUI_GameStats_Free") end
    local c = askHooks("cost", tr)
    if c then return signed(-c) end
    return tostring(tr:getRightLabel() or signed(-tr:getCost()))
end

-- what the card shows: the occupation or trait row under the pointer or the controller; while the pointer is in
-- the window and on no other occupation or trait (the gaps, the card, the skills), or the controller is in the
-- card's frame, the last one it showed, so a long card is read to its end (QA, Dec 6 2026; LB / RB scroll it from a
-- list on the pad); else the chosen occupation
function ZeD_MMTraits:cardSubject(inCard)
    local p = prof()
    local r = self._hover
    if not (r and (r.kind == "prof" or r.kind == "trait" or r.kind == "chosen" or r.kind == "choice")) then
        r = inCard and self._cardRow or nil
    end
    self._cardRow = r
    if r and r.kind == "prof" then
        local sel = (p ~= nil) and p.listboxProf.selected == r.index
        return { prof = r.item.item, name = r.item.text, text = r.item.tooltip, sel = sel, key = "p" .. tostring(r.index) }
    end
    if r and (r.kind == "trait" or r.kind == "chosen" or r.kind == "choice") then
        return { trait = r.trait, text = r.text, free = r.free, from = r.from, key = "t" .. tostring(r.trait:getType()) .. tostring(r.free) }
    end
    local i = p and p.listboxProf.selected or 0
    local it = p and p.listboxProf.items[i]
    if it then return { prof = it.item, name = it.text, text = it.tooltip, sel = true, key = "p" .. tostring(i) } end
    return nil
end

-- the card's rows for a subject at a width (kept until the subject, the width or the scale changes)
local CARD_X, BODY_X = 10, 16   -- design units: the picture's inset; the inset of the lines under a heading
function ZeD_MMTraits:cardRows(s, w)
    local T = ZeD.T
    local f2, f3 = T.fontF2, T.fontF3
    local key = s.key .. "|" .. tostring(s.sel) .. "|" .. tostring(w) .. "|" .. tostring(T.px(100)) .. "|" .. tostring(f2)
    local m = self._cardMemo
    if m and m.key == key and m.text == s.text then return m.rows end
    local lh = MM.fontH(f2) + T.px(2)
    local A = ZeD.Atoms
    local def = s.prof or s.trait
    local rows = {}

    -- the lines the game added to the description (the boosts, an occupation's free traits) are dropped from it
    local bs = boosts(def)
    local drop = {}
    for _, b in ipairs(bs) do drop[b.n .. " " .. b.name] = true end
    local granted = s.prof and grantedLabels(s.prof) or {}
    for _, l in ipairs(granted) do drop[l] = true end
    local intro, rest, inBody = {}, {}, false
    -- (the list's own hover text: the game's description, or a mod's longer one)
    local text = type(s.text) == "string" and s.text ~= "" and s.text or def:getDescription()
    for _, l in ipairs(descLines(text)) do
        if not drop[l] then
            if l:sub(-1) == ":" then
                inBody = true
                rest[#rest + 1] = { head = l:sub(1, -2) }
            elseif inBody then
                rest[#rest + 1] = { line = l }
            else
                intro[#intro + 1] = l
            end
        end
    end
    if s.from then intro[#intro + 1] = ZeD.tr("UI_ZeD_Traits_FromOccupation") end

    -- the top: the picture, the name and its cost, the description's first lines beside the picture
    local pic, pw, ph, buckle = nil, 0, 0, false
    if s.prof then
        local b = profBuckle(s.prof)
        if b then
            local k = math.max(1, math.floor(T.px(PROF_H) * 0.8 / BUCKLE_H))
            pic, pw, ph, buckle = b, BUCKLE_W * k, BUCKLE_H * k, true
        else
            pic, pw, ph = s.prof:getTexture(), T.px(PROF_PIC_W), T.px(PROF_PIC_H)
        end
    else
        pic, pw, ph = s.trait:getTexture(), T.px(TRAIT_ICON * 2), T.px(TRAIT_ICON * 2)
    end
    local tx = T.px(CARD_X) + pw + T.px(10)
    local tw = w - tx - T.px(10)
    local name = s.prof and tostring(s.name) or tostring(s.trait:getLabel())
    local cost
    if s.prof then cost = getText("UI_characreation_cost") .. " " .. signed(s.prof:getCost())
    elseif s.free then cost = traitCost(s.trait, true)
    else cost = getText("UI_characreation_cost") .. " " .. traitCost(s.trait, false) end
    local lines = {}
    for _, l in ipairs(intro) do
        for _, wl in ipairs(A.wrapText(l, f2, math.max(1, tw))) do lines[#lines + 1] = wl end
    end
    local h = math.max(T.px(8) + MM.fontH(f2) + T.px(4) + #lines * lh + T.px(6), ph + T.px(16))
    rows[1] = { kind = "intro", plain = true, focusable = true, h = h, pic = pic, pw = pw, ph = ph, buckle = buckle,
                tx = tx, name = name, cost = cost, lines = lines }

    -- the rest of the description: headings, and lines with their number in a column
    local vw = 0
    for _, e in ipairs(rest) do
        if e.line then
            local v, t = splitValue(e.line)
            if v and t then e.v, e.t = v, t; vw = math.max(vw, MM.textW(f3, v)) end
        end
    end
    for _, e in ipairs(rest) do
        if e.head then
            rows[#rows + 1] = { head = e.head }
        else
            local ind = e.v and (vw + T.px(8)) or 0
            local ls = A.wrapText(e.t or e.line, f2, math.max(1, w - T.px(BODY_X) - ind - T.px(10)))
            rows[#rows + 1] = { kind = "text", plain = true, h = #ls * lh + T.px(2), v = e.v, vw = vw, ind = ind, lines = ls }
        end
    end

    -- the skill boosts, in a row that wraps: "+2 Axe   +1 Maintenance   +1 Strength" (the game's "Major Skills")
    local shown = {}
    for _, b in ipairs(bs) do if b.v ~= 0 then shown[#shown + 1] = b end end
    if #shown > 0 then
        rows[#rows + 1] = { head = getText("UI_characreation_MajorSkills") }
        local items, cx, cy = {}, 0, 0
        local avail, gap = w - T.px(BODY_X) - T.px(10), T.px(14)
        for _, b in ipairs(shown) do
            local nw = MM.textW(f3, b.n) + T.px(6)
            local iw = nw + MM.textW(f2, b.name)
            if cx > 0 and cx + iw > avail then cx, cy = 0, cy + lh end
            items[#items + 1] = { n = b.n, name = b.name, x = cx, nw = nw, y = cy }
            cx = cx + iw + gap
        end
        rows[#rows + 1] = { kind = "flow", plain = true, h = cy + lh + T.px(6), items = items }
    end

    -- an occupation looked at but not chosen: the traits it gives (the chosen one's are in the pane at the right)
    if s.prof and not s.sel and #granted > 0 then
        rows[#rows + 1] = { head = getText("IGUI_GameStats_Free") }
        rows[#rows + 1] = { kind = "text", plain = true, h = #granted * lh + T.px(2), vw = 0, ind = 0, lines = granted }
    end

    self._cardMemo = { key = key, text = s.text, rows = rows }
    return rows
end

-- ============================================================================
-- DRAWING
--   top     three lists: occupations | Positive (n) | Negative (n)
--   bottom  one framed card in three panes: the card | Starting skills | the chosen traits (Free, Positive,
--           Negative)
-- ============================================================================

-- the panes' rows: { head = text } or { h, kind, fn, focusable, ... }; pane 4, the card, is made in prerender
function ZeD_MMTraits:panes()
    local p = prof()
    local cols = { {}, {}, {}, {}, {}, {} }
    self._heads = { [4] = { flat = true }, [6] = { flat = true } }
    if not p then return cols end
    askHooks("frame")
    local T = ZeD.T
    -- occupations
    for i, it in ipairs(p.listboxProf.items) do
        cols[1][#cols[1] + 1] = { h = T.px(PROF_H), kind = "prof", item = it, index = i, sel = (p.listboxProf.selected == i),
            fn = function() self:pickProf(i) end, focusable = true }
    end
    -- traits to take: their heading stays put over the list
    local function traitRows(c, list, head)
        self._heads[c] = { head = head, count = #list }
        for _, it in ipairs(list) do
            local tr = it.item
            cols[c][#cols[c] + 1] = { h = T.px(TRAIT_H), kind = "trait", trait = tr, text = it.tooltip, fn = function() self:takeTrait(tr) end, focusable = true }
        end
    end
    traitRows(2, p.listboxTrait.items, ZeD.tr("UI_ZeD_Traits_HeadPositive"))
    traitRows(3, p.listboxBadTrait.items, ZeD.tr("UI_ZeD_Traits_HeadNegative"))
    -- the starting skills
    self._heads[5] = { head = ZeD.tr("UI_ZeD_Traits_HeadSkills"), flat = true }
    for _, it in ipairs(p.listboxXpBoost.items) do
        cols[5][#cols[5] + 1] = { h = T.px(SKILL_H), kind = "skill", name = it.text, perk = it.item.perk, level = it.item.level, focusable = true }
    end
    -- the chosen traits: the free ones (the occupation's marked with its name), the positive, the negative
    local free, good, bad = {}, {}, {}
    local occ = p.profession
    local occName = nil
    pcall(function() occName = occ and occ:getUIName() end)
    for i, it in ipairs(p.listboxTraitSelected.items) do
        local tr = it.item
        local row = { h = T.px(TRAIT_H), kind = "chosen", trait = tr, text = it.tooltip, focusable = true }
        if tr:isFree() then
            row.free = true
            local given = false
            pcall(function() given = occ and occ:getGrantedTraits():contains(tr:getType()) end)
            if given and occName then row.from = tostring(occName) end
            free[#free + 1] = row
        else
            row.fn = function() self:giveBack(i) end
            local to = (costOf(tr) < 0) and bad or good
            to[#to + 1] = row
            -- (a choice the trait needs, from a mod's hook: a row of its own under it, no line between them)
            local ch = askHooks("choice", tr)
            if ch then
                row.noRule = true
                to[#to + 1] = { h = T.px(TRAIT_H), kind = "choice", trait = tr, text = row.text, choice = ch, focusable = true,
                                act = function() self:nextChoice(ch) end }
            end
        end
    end
    local function group(list, head)
        if #list == 0 then return end
        cols[6][#cols[6] + 1] = { head = head }
        for _, r in ipairs(list) do cols[6][#cols[6] + 1] = r end
    end
    group(free, getText("IGUI_GameStats_Free"))
    group(good, ZeD.tr("UI_ZeD_Traits_HeadPositive"))
    group(bad, ZeD.tr("UI_ZeD_Traits_HeadNegative"))
    if #cols[6] == 0 then cols[6][1] = { h = T.px(TRAIT_H), kind = "empty" } end
    return cols
end

-- a choice's buttons, side by side: their whole width
local CHOICE_GAP = 5
local function choiceW(ch)
    local T = ZeD.T
    local w = 0
    for i, o in ipairs(ch.options) do w = w + ZeD.Molecules.buttonW(o.text) + ((i > 1) and T.px(CHOICE_GAP) or 0) end
    return w
end

-- the controller's A on a trait's choice: the next option
function ZeD_MMTraits:nextChoice(ch)
    local at = 0
    for i, opt in ipairs(ch.options) do if opt.on then at = i end end
    local o = ch.options[at % #ch.options + 1]
    if o then MM.clickSound(); o.pick() end
end

function ZeD_MMTraits:prerender()
    local T = ZeD.T
    self._specs, self._hits = {}, {}
    local w, h = UI.placeOnTube(self)
    local p = prof()
    local pts = p and p:PointToSpend() or 0
    self.title = ZeD.tr("UI_ZeD_Traits_Title")
    self.titleStats = { { text = ZeD.tr(math.abs(pts) == 1 and "UI_ZeD_Traits_PointsOne" or "UI_ZeD_Traits_PointsMany", pts), color = (pts >= 0) and T.positive or T.danger } }
    if p and getSandboxOptions():getOptionByName("NegativeTraitsPenalty"):getValue() ~= 1 then
        local off = p:negativeTraitOffset()
        if off > 0 then table.insert(self.titleStats, 1, { text = ZeD.tr("UI_ZeD_Traits_Penalty", off), noMark = true }) end
    end
    ZeD_Window.prerender(self)

    local tb = T.titleBarH
    local pad = T.px(U.STACK_PAD)
    local stripH = MM.bandH()
    local stripY = h - self:footerHeight() - stripH
    local bodyY = tb + pad
    local topH = math.floor((stripY - pad - bodyY - pad) * TOP_SHARE)
    local botY = bodyY + topH + pad
    local botH = stripY - pad - botY
    local cols = self:panes()
    local heads = self._heads
    self._cols = cols
    self._hover = nil
    -- the three lists, equal
    local cw = math.floor((w - pad * 4) / 3)
    local xs = { pad, pad * 2 + cw, pad * 3 + cw * 2 }
    for c = 1, 3 do
        self:drawColumn(c, xs[c], bodyY, (c == 3) and (w - pad - xs[3]) or cw, topH, cols[c], heads[c])
    end
    -- the card under them: one frame, its three panes split by a line under the gaps between the lists
    UI.insetBox(self, pad, botY, w - pad * 2, botH)
    local d1, d2 = xs[2] - math.floor(pad / 2), xs[3] - math.floor(pad / 2)
    local bs, one = T.borderS, T.px(1)
    self:drawRect(d1, botY + one, one, botH - one * 2, bs.a or 1, bs.r, bs.g, bs.b)
    self:drawRect(d2, botY + one, one, botH - one * 2, bs.a or 1, bs.r, bs.g, bs.b)
    self:drawColumn(5, d1 + one, botY, d2 - d1 - one, botH, cols[5], heads[5])
    -- an occupation's free trait: "from <occupation>" goes under its name when the two don't fit on one line, the
    -- row taller for it (QA, Dec 6 2026: "from Fitness In..." at 1280x800)
    local f2, f3 = T.fontF2, T.fontF3
    local room6 = (w - pad - d2 - one) - one * 2 - T.sp.scrollbarW
        - T.px(8) - T.px(TRAIT_ICON) - T.px(8) - T.px(20) - T.px(7) - T.px(10)
    for _, r in ipairs(cols[6]) do
        if r.from then
            local need = MM.textW(f2, tostring(r.trait:getLabel())) + T.px(10)
                + MM.textW(f3, ZeD.tr("UI_ZeD_Traits_FromNamed", r.from)) + MM.textW(f2, traitCost(r.trait, true))
            if need > room6 then
                r.twoLine = true
                r.h = math.max(r.h, MM.fontH(f2) + MM.fontH(f3) + T.px(8))
            end
        end
    end
    -- a trait's choice: its buttons go under its name when the two don't fit on one line
    local room6c = (w - pad - d2 - one) - one * 2 - T.sp.scrollbarW - T.px(8) - T.px(TRAIT_ICON) - T.px(8) - T.px(10)
    for _, r in ipairs(cols[6]) do
        if r.kind == "choice" and MM.textW(f2, r.choice.label) + T.px(10) + choiceW(r.choice) > room6c then
            r.twoLine = true
            r.h = T.px(TRAIT_H) * 2
        end
    end
    self:drawColumn(6, d2 + one, botY, w - pad - d2 - one, botH, cols[6], heads[6])
    -- the card last, so it shows what this frame's pointer (or controller) is on
    local inCard
    if MM.gamepad() then
        inCard = (self.focusId or ""):find("^c[456]:") ~= nil
    else
        -- (anywhere in the window: the way down from a list to the card crosses the gap between them; QA, Dec 6 2026)
        local mx, my = getMouseX() - self:getAbsoluteX(), getMouseY() - self:getAbsoluteY()
        inCard = mx >= 0 and mx < w and my >= 0 and my < h
    end
    local s = self:cardSubject(inCard)
    if s and s.key ~= self._cardKey then self._cardKey = s.key; self.scroll[4] = 0 end
    cols[4] = s and self:cardRows(s, d1 - pad - one * 2 - T.sp.scrollbarW) or {}
    self:drawColumn(4, pad, botY, d1 - pad, botH, cols[4], heads[4])
    -- a taken / given-back trait shortens its pane: the controller's focus stays in range
    local f = self.focusId or ""
    if f:find("^c%d+:") then   -- (a pane stop exactly: "confirm:yes" and "clear" start with c too)
        local n = #(self._colFocus[self.jcol] or {})
        if n == 0 then self.focusId = "next"
        elseif self.jidx > n then self.jidx = n; self.focusId = "c" .. self.jcol .. ":" .. n end
    end
    -- (QA's F7, Dec 24 2026: the hand on nothing yet starts on its place in the panes, the chosen occupation; the
    -- first press only put it there. With a question open it goes to the question, MM.ui.landHand)
    if MM.gamepad() and not self.focusId and not self.confirm then self:landJoy(true) end
    self:buildStrip(stripY, stripH, w, pts)
end

-- the footer line when nothing is under the pointer: the points left, or why Next waits
function ZeD_MMTraits:getStatusLine()
    local p = prof()
    local pts = p and p:PointToSpend() or 0
    if pts < 0 then return getText("UI_charactercreation_needpoints") end
    local waits = askHooks("waits")
    if waits then return waits end
    return ZeD.tr(math.abs(pts) == 1 and "UI_ZeD_Traits_PointsOne" or "UI_ZeD_Traits_PointsMany", pts)
end

function ZeD_MMTraits:render()
    UI.drawStripAndButtons(self)
    ZeD_Window.render(self)
end

-- one pane: rows that scroll as one. opt.head = a heading that stays over the rows (opt.count beside it);
-- opt.flat = no box of its own (the bottom panes share the card's frame)
function ZeD_MMTraits:drawColumn(c, x, y, w, h, rows, opt)
    local T = ZeD.T
    opt = opt or {}
    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
    if not opt.flat then UI.insetBox(self, x, y, w, h) end
    local vy, vh = y + T.px(1), h - T.px(2)
    if opt.head then
        local hh = T.px(HEAD_H)
        ZeD.Molecules.drawSectionHeader(self, x + T.px(1) + T.px(8), vy, w - T.px(2) - T.px(8) - T.px(4), opt.head, opt.count, true, false, T.fontF1, false, T.px(8), hh, true)
        vy, vh = vy + hh, vh - hh
    end
    local total = 0
    for _, r in ipairs(rows) do total = total + (r.head and T.px(HEAD_H) or r.h) end
    local sbW = T.sp.scrollbarW
    local over = total > vh
    local rw = w - T.px(2) - (over and sbW or 0)
    if c == 1 and self._reveal then
        -- after Random or a build: the chosen occupation into sight, as the arrow keys and the pad bring it (QA, Dec 6 2026)
        self._reveal = nil
        local yy = 0
        for _, r in ipairs(rows) do
            local rh = r.head and T.px(HEAD_H) or r.h
            if r.sel then
                if yy < (self.scroll[c] or 0) then self.scroll[c] = yy
                elseif yy + rh > (self.scroll[c] or 0) + vh then self.scroll[c] = yy + rh - vh end
                self.jlast[1] = r.index   -- (and the pad comes back to it in the list)
                break
            end
            yy = yy + rh
        end
    end
    self.scroll[c] = math.max(0, math.min(self.scroll[c] or 0, math.max(0, total - vh)))
    self._colBox = self._colBox or {}
    self._colBox[c] = { x = x, y = vy, w = w, h = vh }
    self._colTotal = self._colTotal or {}
    self._colTotal[c] = total   -- (the pane's whole height: the pad scroll, joyDir)
    local gp = MM.gamepad()
    local mx, my = getMouseX() - ax, getMouseY() - ay
    self:setStencilRect(x + T.px(1), vy, w - T.px(2), vh)
    self._clipY, self._clipH = vy, vh
    local ry = vy - self.scroll[c]
    local fi = 0
    self._colFocus = self._colFocus or {}
    self._colFocus[c] = {}
    for _, r in ipairs(rows) do
        local rh = r.head and T.px(HEAD_H) or r.h
        local visible = ry + rh > vy and ry < vy + vh
        if r.head then
            if visible and ry >= vy and ry + rh <= vy + vh then   -- (wholly inside the pane: the head claims its place in the body)
                ZeD.Molecules.drawSectionHeader(self, x + T.px(1) + T.px(8), ry, rw - T.px(8), r.text or r.head, r.count, true, false, T.fontF1, false, T.px(8), rh, true)
            end
        else
            local focusable = r.focusable
            local myIdx = nil
            if focusable then
                fi = fi + 1
                myIdx = fi
                self._colFocus[c][fi] = { row = r, ry = ry + self.scroll[c] - vy, rh = rh }
            end
            if visible then
                local isFocus = gp and focusable and self.focusId == ("c" .. c .. ":" .. myIdx)
                local hov = (not gp) and mx >= x and mx < x + rw and my >= math.max(ry, vy) and my < math.min(ry + rh, vy + vh)
                local onFocus = false
                if r.plain then
                    -- (the card's lines: no row look, only the controller's mark when it rests on the card)
                    if isFocus then onFocus = MM.rowLook(self, x + T.px(1), ry, rw, rh, false, false, true) end
                else
                    -- the chosen row: the accent wash; the pointer's: T.hover; the controller's: its mark
                    onFocus = MM.rowLook(self, x + T.px(1), ry, rw, rh, r.sel, hov and r.fn and true or false, isFocus)
                    if not r.noRule then self:drawRect(x + T.px(1), ry + rh - T.px(1), rw, T.px(1), T.border.a, T.border.r, T.border.g, T.border.b) end
                    if isFocus or hov then self._hover = r end
                end
                self:drawRow(r, x + T.px(1), ry, rw, rh, onFocus)
                if r.fn then
                    local cy, ch = math.max(ry, vy), math.min(ry + rh, vy + vh) - math.max(ry, vy)
                    self._hits[#self._hits + 1] = { id = "traits:c" .. c .. ":" .. tostring(myIdx or ry), x = ax + x, y = ay + cy, w = rw, h = ch, fn = r.fn }
                end
            end
        end
        ry = ry + rh
    end
    self:clearStencilRect()
    if over then
        local sx = x + w - T.px(1) - sbW
        MM.scrollBar(self, "traits:track" .. c, sx, vy, sbW, vh, self.scroll[c], total, function(v) self.scroll[c] = v end)
    end
end

-- a row's contents
function ZeD_MMTraits:drawRow(r, x, y, w, h, onFocus)
    local T = ZeD.T
    local f2, f3 = T.fontF2, T.fontF3
    local tc, d = T.text, T.textDim
    if onFocus then tc, d = T.textOnFocus, T.textOnFocus end
    local midY = y + math.floor(h / 2)
    local h2, h3 = MM.fontH(f2), MM.fontH(f3)
    if r.kind == "prof" then
        local pr = r.item.item
        local pw, ph = T.px(PROF_PIC_W), T.px(PROF_PIC_H)
        local buckle = profBuckle(pr)
        if buckle then
            -- the belt's buckle, the largest whole multiple that fills no more than 80 percent of the row, so a gap
            -- stays between one profession's buckle and the next at every UI scale
            local k = math.max(1, math.floor(h * 0.8 / BUCKLE_H))
            pw, ph = BUCKLE_W * k, BUCKLE_H * k
            self:drawTextureScaled(buckle, x + T.px(8), midY - math.floor(ph / 2), pw, ph, 1, 1, 1, 1)
        else
            local tex = pr:getTexture()
            if tex then self:drawTextureScaledAspect(tex, x + T.px(8), midY - math.floor(ph / 2), pw, ph, 1, 1, 1, 1) end
        end
        local cost = signed(pr:getCost())
        local cw = MM.textW(f2, cost)
        self:drawText(cost, x + w - T.px(10) - cw, midY - math.floor(h2 / 2), d.r, d.g, d.b, d.a or 1, f2)
        local nx = x + T.px(8) + pw + T.px(10)
        local c = (r.sel and not onFocus) and T.textHead or tc
        self:drawText(ZeD.Atoms.truncateText(tostring(r.item.text), f2, x + w - T.px(20) - cw - nx), nx, midY - math.floor(h2 / 2), c.r, c.g, c.b, c.a or 1, f2)
    elseif r.kind == "trait" or r.kind == "chosen" then
        local tr = r.trait
        local tex = tr:getTexture()
        local isz = T.px(TRAIT_ICON)
        if tex then self:drawTextureScaledAspect(tex, x + T.px(8), midY - math.floor(isz / 2), isz, isz, 1, 1, 1, 1) end
        -- the cost: points it takes (-) or gives (+); a status dot says which kind of trait
        local right = traitCost(tr, r.free)
        local rw = MM.textW(f2, right)
        local rx = x + w - T.px(10) - rw
        self:drawText(right, rx, midY - math.floor(h2 / 2), d.r, d.g, d.b, d.a or 1, f2)
        local dsz = T.px(7)
        local pts = costOf(tr)
        if pts ~= 0 and not r.free then
            ZeD.Atoms.drawStatusDot(self, rx - T.px(8) - dsz, midY - math.floor(dsz / 2), (pts > 0) and T.positive or T.danger, dsz)
        end
        local nx = x + T.px(8) + isz + T.px(8)
        local room = rx - T.px(20) - dsz - nx
        local name = ZeD.Atoms.truncateText(tostring(tr:getLabel()), f2, room)
        if r.twoLine then
            -- (too long for one line: the name, and "from Fitness Instructor" under it; prerender made the row taller)
            local ty = midY - math.floor((h2 + h3) / 2)
            self:drawText(name, nx, ty, tc.r, tc.g, tc.b, tc.a or 1, f2)
            local from = ZeD.Atoms.truncateText(ZeD.tr("UI_ZeD_Traits_FromNamed", r.from), f3, rx - T.px(10) - nx)
            self:drawText(from, nx, ty + h2, d.r, d.g, d.b, d.a or 1, f3)
            return
        end
        self:drawText(name, nx, midY - math.floor(h2 / 2), tc.r, tc.g, tc.b, tc.a or 1, f2)
        -- an occupation's free trait: "from Lumberjack" after its name
        if r.from then
            local fx = nx + MM.textW(f2, name) + T.px(10)
            local left = nx + room - fx
            if left > T.px(20) then
                local from = ZeD.Atoms.truncateText(ZeD.tr("UI_ZeD_Traits_FromNamed", r.from), f3, left)
                self:drawText(from, fx, midY - math.floor(h3 / 2), d.r, d.g, d.b, d.a or 1, f3)
            end
        end
    elseif r.kind == "choice" then
        -- a chosen trait's choice: its words, then its buttons at the right, the picked one in the selection's wash
        local nx = x + T.px(8) + T.px(TRAIT_ICON) + T.px(8)
        local line = T.px(TRAIT_H)
        local right = x + w - T.px(10)
        local bx = right - choiceW(r.choice)
        local by = y + (r.twoLine and line or 0) + math.floor((line - (T.buttonH - T.px(4))) / 2)
        local label = ZeD.Atoms.truncateText(r.choice.label, f2, (r.twoLine and right or (bx - T.px(10))) - nx)
        self:drawText(label, nx, y + math.floor((line - h2) / 2), tc.r, tc.g, tc.b, tc.a or 1, f2)
        for _, o in ipairs(r.choice.options) do
            local bw, bh = ZeD.Molecules.buttonW(o.text), T.buttonH - T.px(4)
            local id = "traits:choice:" .. o.id
            local look = {}
            if o.on then local ac = T.accent; look.fill = { r = ac.r, g = ac.g, b = ac.b, a = T.selectionA } end
            if onFocus then look.text, look.border = T.textOnFocus, T.textOnFocus end
            ZeD.Molecules.drawButton(self, bx, by, bw, bh, o.text, "default", false, look, { hover = MM.ctx.hot == id and not MM.gamepad() })
            local top, bot = math.max(by, self._clipY), math.min(by + bh, self._clipY + self._clipH)
            if bot > top then
                self._hits[#self._hits + 1] = { id = id, x = self:getAbsoluteX() + bx, y = self:getAbsoluteY() + top, w = bw, h = bot - top,
                    fn = function() MM.clickSound(); o.pick() end }
            end
            bx = bx + bw + T.px(CHOICE_GAP)
        end
    elseif r.kind == "empty" then
        ZeD.Molecules.drawEmptyLine(self, x + T.px(10), y + T.px(8), w - T.px(20), ZeD.tr("UI_ZeD_Traits_NoneYet"))
    elseif r.kind == "skill" then
        -- the level, the skill, the XP boost, the level as a ten-cell bar at the right
        local name = tostring(r.name)
        local lvl = math.max(0, math.min(10, r.level or 0))
        local pct = ""
        if r.perk ~= Perks.Fitness and r.perk ~= Perks.Strength then
            pct = (lvl >= 3) and "+125%" or ((lvl == 2) and "+100%" or "+75%")
        end
        local lvW = MM.textW(f3, "10")
        local lx = x + T.px(10)
        local ls = tostring(lvl)
        self:drawText(ls, lx + lvW - MM.textW(f3, ls), midY - math.floor(h3 / 2), d.r, d.g, d.b, d.a or 1, f3)
        local barW = T.px(56)
        local bx = x + w - T.px(10) - barW
        -- the starting level as the System 7 bar: a framed strip (the compact height, in a list row), one segment per
        -- level as the Skills tab's; its help line "Fitness 5"
        local barH = ZeD.Atoms.fillBarCompactH()
        if ZeD.Atoms.drawSegFill(self, bx, midY - math.floor(barH / 2), barW, barH, 10, lvl, T.accent) then
            ZeD.Help.set(self, ZeD.tr("UI_ZeD_Bar_Help", name, lvl))
        end
        local pctW = MM.textW(f3, "+125%")
        local px = bx - T.px(8) - pctW
        if pct ~= "" then self:drawText(pct, px + pctW - MM.textW(f3, pct), midY - math.floor(h3 / 2), d.r, d.g, d.b, d.a or 1, f3) end
        local nx = lx + lvW + T.px(12)
        self:drawText(ZeD.Atoms.truncateText(name, f2, px - T.px(10) - nx), nx, midY - math.floor(h2 / 2), tc.r, tc.g, tc.b, tc.a or 1, f2)
    elseif r.kind == "intro" then
        -- the card's top: the picture, the name and its cost, the first lines of what it does
        local px0 = x + T.px(CARD_X)
        if r.pic then
            if r.buckle then self:drawTextureScaled(r.pic, px0, y + T.px(8), r.pw, r.ph, 1, 1, 1, 1)
            else self:drawTextureScaledAspect(r.pic, px0, y + T.px(8), r.pw, r.ph, 1, 1, 1, 1) end
        end
        local tx = x + r.tx
        local ty = y + T.px(8)
        local costW = MM.textW(f3, r.cost)
        local name = ZeD.Atoms.truncateText(r.name, f2, x + w - T.px(10) - costW - T.px(10) - tx)
        local hc = onFocus and tc or T.textHead
        self:drawText(name, tx, ty, hc.r, hc.g, hc.b, hc.a or 1, f2)
        self:drawText(r.cost, tx + MM.textW(f2, name) + T.px(10), ty + h2 - h3, d.r, d.g, d.b, d.a or 1, f3)
        local ly = ty + h2 + T.px(4)
        for _, l in ipairs(r.lines) do
            self:drawText(l, tx, ly, tc.r, tc.g, tc.b, tc.a or 1, f2)
            ly = ly + h2 + T.px(2)
        end
    elseif r.kind == "text" then
        -- a line under a heading; its number, if it starts with one, right-aligned in the number column
        local bx = x + T.px(BODY_X)
        local ly = y
        if r.v then
            self:drawText(r.v, bx + r.vw - MM.textW(f3, r.v), ly + h2 - h3, d.r, d.g, d.b, d.a or 1, f3)
        end
        for _, l in ipairs(r.lines) do
            self:drawText(l, bx + r.ind, ly, tc.r, tc.g, tc.b, tc.a or 1, f2)
            ly = ly + h2 + T.px(2)
        end
    elseif r.kind == "flow" then
        -- the skill boosts: "+2" in the number face, the skill's name after it
        local bx = x + T.px(BODY_X)
        for _, it in ipairs(r.items) do
            self:drawText(it.n, bx + it.x, y + it.y + h2 - h3, d.r, d.g, d.b, d.a or 1, f3)
            self:drawText(it.name, bx + it.x + it.nw, y + it.y, tc.r, tc.g, tc.b, tc.a or 1, f2)
        end
    end
end

-- back from the question of a name already used to the name, still typed
function ZeD_MMTraits:renameBuild()
    local name = tostring(self._replaceName or "")
    self:setConfirm("save")
    self.field:setText(name)
    if ZeD.selectDefault then ZeD.selectDefault(self.field) end
end

function ZeD_MMTraits:buildStrip(stripY, stripH, w, pts)
    local T = ZeD.T
    local row = 1000
    if self.confirm == "save" then
        local ask = ZeD.tr("UI_ZeD_Traits_AskName")
        local p = prof()
        local valid = p and p:saveBuildValidate(self.field:getText() or "") or false
        local fx = UI.stripSpecs(self, stripY, w, row, {}, {
            { "confirm:no", getText("UI_btn_cancel"), function() self:setConfirm(false) end },
            { "confirm:yes", getText("UI_btn_save"), function() self:saveBuild() end, "primary", not valid } }, ask, true)
        local firstBtn = w
        for _, b in ipairs(self._specs) do if b.row == row then firstBtn = math.min(firstBtn, b.x) end end
        local fh = T.px(24)
        local fy, fw = stripY + math.floor((stripH - fh) / 2), math.max(T.px(80), firstBtn - T.px(12) - fx)
        UI.styleEntry(self.field, fx, fy, fw, fh)
        -- the name's controller stop, left of the buttons: A opens the pad keyboard (punch 352)
        if UI.fieldStop then UI.fieldStop(self, self.field, "field:band", fx, fy, fw, fh, row, 0) end
    elseif self.confirm == "replace" then
        -- NG51 (Nov 27 2026): Cancel goes back to the name with it still typed
        local name = tostring(self._replaceName or "")
        UI.stripSpecs(self, stripY, w, row, {}, {
            { "confirm:no", getText("UI_btn_cancel"), function() self:renameBuild() end },
            { "confirm:yes", ZeD.tr("UI_ZeD_Traits_Replace"), function() self:saveBuild(true) end, "danger" } },
            ZeD.tr("UI_ZeD_Traits_AskReplace", name))
    elseif self.confirm == "delete" then
        local p = prof()
        UI.stripSpecs(self, stripY, w, row, {}, {
            { "confirm:no", getText("UI_btn_cancel"), function() self:setConfirm(false) end },
            { "confirm:yes", getText("UI_btn_delete"), function() self:deleteBuild() end, "danger" } },
            ZeD.tr("UI_ZeD_Traits_AskDelete", tostring(p and p.savedBuilds.options[p.savedBuilds.selected] or "")))
    else
        UI.stripSpecs(self, stripY, w, row,
            { { "back", getText("UI_btn_back"), function() self:back() end } },
            { { "builds", ZeD.tr("UI_ZeD_Traits_Builds"), function() self:openBuilds() end },
              { "random", getText("UI_characreation_random"), function() self:random() end },
              { "clear", ZeD.tr("UI_ZeD_Traits_ClearTraits"), function() self:clearTraits() end },
              { "next", getText("UI_btn_next"), function() self:next() end, "primary", pts < 0 or askHooks("waits") ~= nil } })
    end
end

-- ============================================================================
-- CONTROLLER + KEYS + WHEEL: the panes are a grid, the three lists over the card's three panes.
-- Up / down walk a pane; down past a list's end goes to the pane under it, up from a bottom pane's first stop to
-- the list over it (where the controller last was in it); left / right change pane in the same row; down past a
-- bottom pane's end reaches the band. The card is one stop (the pad scroll reads it); the starting skills and the
-- occupation's free traits are stops with nothing for A.
-- ============================================================================
function ZeD_MMTraits:inStrip()
    local f = self.focusId or ""
    return f ~= "" and not f:find("^c%d+:")   -- (pane stops are c<pane>:<i>; "confirm:yes", "clear" are the strip's)
end

function ZeD_MMTraits:stops(c) return self._colFocus and self._colFocus[c] or {} end

function ZeD_MMTraits:setJoy(c, i, quiet)
    local list = self:stops(c)
    if #list == 0 then return false end
    i = math.max(1, math.min(i, #list))
    self.jcol, self.jidx = c, i
    self.jlast[c] = i
    self.focusId = "c" .. c .. ":" .. i
    local f = list[i]
    local box = self._colBox and self._colBox[c]
    if f and box then
        if f.ry < self.scroll[c] then self.scroll[c] = f.ry
        elseif f.ry + f.rh > self.scroll[c] + box.h then self.scroll[c] = f.ry + f.rh - box.h end
    end
    if not quiet then MM.hoverSound() end
    return true
end

-- The hand on nothing: back to its place in the panes, or to the first pane when that one has gone empty (its last
-- trait given back: nothing was marked, and no press did anything. QA's F7, its second read, Dec 24 2026)
function ZeD_MMTraits:landJoy(quiet)
    return self:setJoy(self.jcol, self.jidx, quiet) or self:setJoy(1, self.jlast[1] or 1, quiet)
end

-- the stop to come back to in a pane: where the controller last was in it
function ZeD_MMTraits:lastIn(c)
    local n = #self:stops(c)
    return math.min(self.jlast[c] or 1, math.max(1, n))
end

function ZeD_MMTraits:joyDir(dir)
    if self.confirm then return ZeD_MMWindow.joyDir(self, dir) end
    if self:inStrip() then
        if dir == "up" then
            local c = self.jcol
            if c <= 3 and #self:stops(c + 3) > 0 then c = c + 3 end
            if self:setJoy(c, self.jlast[c] or #self:stops(c)) then return end
            if self:landJoy() then return end   -- (that pane gone empty: Up from Next left the window. Dec 24 2026)
        end
        return ZeD_MMWindow.joyDir(self, dir)
    end
    if not self.focusId then self:landJoy(); return end
    -- (Nov 16 2026, punch list 258: the pad scroll, FocusManager.lua's rule: a pane with more of it that way scrolls a
    -- step unless the next row is in sight or a step away, so a long card, and any words above the first row, are
    -- read before Down goes on)
    if dir == "up" or dir == "down" then
        local Fo = ZeD.Input and ZeD.Input.Focus
        local c = self.jcol
        local box = self._colBox and self._colBox[c]
        local list = self:stops(c)
        local total = self._colTotal and self._colTotal[c] or 0
        if Fo and Fo.scrollView and Fo.padScroll and box then
            local v = Fo.scrollView("traits:" .. c, self.scroll[c] or 0, box.h, self.scroll[c] or 0, total - box.h,
                function(n) self.scroll[c] = n end)
            local nf = list[self.jidx + ((dir == "up") and -1 or 1)]
            if v and Fo.padScroll(v, dir, nf and v or nil, nf and { y = nf.ry, h = nf.rh } or nil) then return end
        end
    end
    if dir == "up" then
        if self.jidx <= 1 and self.jcol >= 4 and self:setJoy(self.jcol - 3, self:lastIn(self.jcol - 3)) then return end
        self:setJoy(self.jcol, self.jidx - 1)
    elseif dir == "down" then
        if self.jidx >= #self:stops(self.jcol) then
            if self.jcol <= 3 and self:setJoy(self.jcol + 3, 1) then return end
            self.focusId = "next"; MM.hoverSound()
        else self:setJoy(self.jcol, self.jidx + 1) end
    else
        local step = (dir == "left") and -1 or 1
        local lo = (self.jcol <= 3) and 1 or 4
        local c = self.jcol + step
        while c >= lo and c <= lo + 2 do
            if self:setJoy(c, self:lastIn(c)) then return end
            c = c + step
        end
    end
end

function ZeD_MMTraits:joyA()
    if self.confirm or self:inStrip() then return ZeD_MMWindow.joyA(self) end
    local f = self:stops(self.jcol)[self.jidx]
    local act = f and (f.row.fn or f.row.act)
    if act then act() end   -- (the pane may shorten: prerender keeps the focus in range)
end

function ZeD_MMTraits:joyB()
    if self.confirm == "replace" then self:renameBuild(); return end   -- (one step back, as its Cancel)
    if self.confirm then self:setConfirm(false); return end
    self:back()
end
function ZeD_MMTraits:joyX() if not self.confirm then self:random() end end
function ZeD_MMTraits:joyY() if not self.confirm then self:openBuilds() end end

-- A's word for the stop the controller is on (none where A does nothing: the card, a skill, a free trait)
local A_WORD = { [1] = "choose", [2] = "take", [3] = "take", [6] = "giveBack" }
function ZeD_MMTraits:getFooterPrompts()
    if not MM.gamepad() then return nil end
    if self.confirm then return { { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") }, { glyph = "B", label = getText("UI_Cancel") } } end
    local t = {}
    if not self:inStrip() then
        local f = self:stops(self.jcol)[self.jidx]
        local word = f and f.row.fn and A_WORD[self.jcol]
        if f and f.row.act then t[#t + 1] = { glyph = "A", label = ZeD.tr("UI_ZeD_Options_PromptChange") }
        elseif word == "choose" then t[#t + 1] = { glyph = "A", label = ZeD.tr("UI_ZeD_Traits_PromptChoose") }
        elseif word == "take" then t[#t + 1] = { glyph = "A", label = getText("ContextMenu_Take") }
        elseif word == "giveBack" then t[#t + 1] = { glyph = "A", label = ZeD.tr("UI_ZeD_Traits_PromptGiveBack") } end
    else
        t[#t + 1] = { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") }
    end
    local cb = self._colBox and self._colBox[4]
    if cb and (self._colTotal[4] or 0) > cb.h then
        t[#t + 1] = { glyph = "LB", label = "" }
        t[#t + 1] = { glyph = "RB", label = ZeD.tr("UI_ZeD_CMap_Scroll") }
    end
    t[#t + 1] = { glyph = "X", label = getText("UI_mapspawn_random") }
    t[#t + 1] = { glyph = "Y", label = ZeD.tr("UI_ZeD_Traits_PromptBuilds") }
    t[#t + 1] = { glyph = "B", label = ZeD.btnCase(getText("UI_btn_back")) }
    return t
end

function ZeD_MMTraits:keyEscape()
    if self.confirm == "replace" then self:renameBuild(); return true end
    if self.confirm then self:setConfirm(false); return true end
    self:back()
    return true
end

function ZeD_MMTraits:keyOther(key)
    if key == Keyboard.KEY_RETURN and self._enterAt and MM.now() - self._enterAt < 400 then return true end
    if self.field:isFocused() or self.confirm then return false end
    if key == Keyboard.KEY_RETURN then self:next(); return true end
    -- the arrows walk the occupations
    if key == Keyboard.KEY_UP or key == Keyboard.KEY_DOWN then
        local p = prof()
        if p then
            local i = (p.listboxProf.selected or 1) + ((key == Keyboard.KEY_UP) and -1 or 1)
            if p.listboxProf.items[i] then self:pickProf(i); self:setJoy(1, i) end
        end
        return true
    end
    return false
end

function ZeD_MMTraits:close() self:back() end

-- LB / RB scroll the card, from wherever the controller is: on a trait in a list, its card can't be reached by the
-- d-pad without leaving the trait (QA, Dec 6 2026); drawColumn keeps it in range
function ZeD_MMTraits:joyBumper(dir)
    if self.confirm then return end
    self.scroll[4] = (self.scroll[4] or 0) + dir * ZeD.T.px(TRAIT_H) * 2
end

function ZeD_MMTraits:wheel(del)
    local mx, my = getMouseX() - self:getAbsoluteX(), getMouseY() - self:getAbsoluteY()
    for c = 1, 6 do
        local b = self._colBox and self._colBox[c]
        if b and mx >= b.x and mx < b.x + b.w and my >= b.y and my < b.y + b.h then
            self.scroll[c] = (self.scroll[c] or 0) + del * ZeD.T.px(TRAIT_H) * 2
            return true
        end
    end
    return false
end
function ZeD_MMTraits:onMouseWheel(del) return MM.wheel(del) end

local _wheel = MM.wheel
function MM.wheel(del)
    if MM.view == "traits" and MM.root and MM.root.traitsWin then
        if MM.dropWheel and MM.dropWheel(del) then return true end
        return MM.root.traitsWin:wheel(del)
    end
    return _wheel(del)
end

-- on the desk as the "traits" view; vanilla's charCreationProfession:setVisible(true) lands here
MM.addView("traits", "traitsWin", function() return ZeD_MMTraits:new() end, "charCreationProfession")
