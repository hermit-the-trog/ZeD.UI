-- ZeD-UI/42/media/lua/client/ZeD/ObjectCardPreview.lua
-- ============================================================================
-- OBJECT CARD: THE RECIPE PREVIEW (card definition, client)
-- See what a recipe will make — and what an upgrade will change — before
-- committing to it.
-- A click on the picked recipe's icon in the Build or Craft header, or A on it with a
-- controller, opens this half card over the drawer, the way an item card opens over a
-- tab. A build recipe's card: the thing's picture (its tiles laid as the game lays them),
-- the facing with Left / Right to turn it, the game's words, its strength for the
-- character as they stand, and the skill it needs. A craft recipe's card: the item you
-- would get as its card shows it (ZeD.itemFacts, the item card's own facts), and, when
-- the recipe upgrades one of your own items, what changes, old to new. The band's one
-- verb builds or crafts as the drawer's button does. Reading is free: the card opens for
-- a recipe you cannot make yet; only the verb says no. It closes with B or Back, the
-- icon again, or when another recipe is picked (valid() follows the drawer's pick).
-- Strength is reckoned as the game sets it on the built thing (ISBuildIsoEntity):
-- the script's health, plus its bonus health at the sandbox's Construction Bonus
-- Points multiplier, plus skill level x the script's skill base health; barricades
-- carry none of the three, their strength is each plank's.
-- ============================================================================
require "ZeD/ObjectCards"
local OC = ZeD.ObjectCards
local UI = OC.ui
local call = OC.call

-- vehicleOk: the preview shows what a recipe makes; it acts on nothing in the world, so it stays usable seated, as
-- the Craft tab is (QA, Nov 26 2026: seated in a parked car the preview could not open once OC.open refused every
-- kind without vehicleOk, the FL5 hand-back)
local def = { id = "preview", half = true, vehicleOk = true }

-- the faces' names as the compass letters ZeD already has
local FACE_KEYS = { N = "UI_ZeD_Track_CompassN", E = "UI_ZeD_Track_CompassE", S = "UI_ZeD_Track_CompassS", W = "UI_ZeD_Track_CompassW" }
local PICTURE_H = 220        -- design units: the picture box on a build card
local ITEM_ICON = 40         -- the item's picture on a craft card
-- the game's face index (0 N, 1 W, 2 S, 3 E) as the build cursor's nSprite (1 W, 2 N, 3 E, 4 S): ISBuildIsoEntity:getFace
local NSPRITE_OF = { [0] = 2, [1] = 1, [2] = 4, [3] = 3 }

-- o: { entry, rd, state, win, config } from CraftingCore.openPreview
function def.resolve(player, o)
    if not (o and o.entry and o.state and o.config) then return nil end
    return { obj = o, entry = o.entry, face = 1,
             key = "preview:" .. tostring(o.config.prefix) .. ":" .. tostring(o.entry.name) }
end

-- open while the drawer's pick is still this recipe
function def.valid(t) return t.obj.state.selected == t.entry.name end

local function firstNumber(s)
    local n = tostring(s):match("%-?%d+%.?%d*")
    return n and tonumber(n) or nil
end

local function pctChange(a, b)
    local x, y = firstNumber(a), firstNumber(b)
    if x and y and x ~= 0 then return math.floor((y - x) / math.abs(x) * 100 + 0.5) end
    return nil
end

-- A BUILD RECIPE: the faces' tiles, the strength, the skill
local function buildData(d, t, player)
    local e = t.entry
    local okL, logic = pcall(function()
        local l = BuildLogic.new(player, nil, nil)
        -- (getSelectedBuildObject reads a recipe-to-entity lookup that only getAllBuildableRecipes fills:
        -- without this call it threw on every refresh; and, as the game's ISBuildPanel and BuildingTab do, the list
        -- is set back with setRecipes, or getSelectedBuildObject throws a NullPointerException: QA B5-8)
        l:setRecipes(l:getAllBuildableRecipes())
        l:setRecipe(e.recipe)
        return l
    end)
    local info = (okL and logic) and call(logic, "getSelectedBuildObject") or nil
    local script = info and call(info, "getScript") or nil
    d.faces = {}
    if info then
        local single = call(info, "isSingleFace")
        for i = 0, 3 do
            local f = call(info, "getFace", i)
            if f then
                -- (idx: the game's face index, 0 N, 1 W, 2 S, 3 E, so the cursor can start on it: B6)
                local face = { name = tostring(call(f, "getFaceName") or ""), tiles = {}, idx = i }
                local fw, fh, fz = call(f, "getWidth") or 1, call(f, "getHeight") or 1, call(f, "getzLayers") or 1
                for z = 0, fz - 1 do
                    for y = 0, fh - 1 do
                        for x = 0, fw - 1 do
                            local ti = call(f, "getTileInfo", x, y, z)
                            local sn = ti and call(ti, "getSpriteName") or nil
                            local tex = (sn and sn ~= "") and getTexture(sn) or nil
                            if tex then face.tiles[#face.tiles + 1] = { tex = tex, x = x, y = y, z = z } end
                        end
                    end
                end
                if #face.tiles == 0 then
                    local mt = call(f, "getMasterTileInfo")
                    local sn = mt and call(mt, "getSpriteName") or nil
                    local tex = (sn and sn ~= "") and getTexture(sn) or nil
                    if tex then face.tiles[1] = { tex = tex, x = 0, y = 0, z = 0 } end
                end
                if #face.tiles > 0 then d.faces[#d.faces + 1] = face end
                if single then break end
            end
        end
    end
    if #d.faces == 0 then
        local sn = info and call(info, "getMainSpriteNameUI") or nil
        local tex = ((sn and sn ~= "") and getTexture(sn)) or e.iconTex
        if tex then d.faces[1] = { name = "", tiles = { { tex = tex, x = 0, y = 0, z = 0 } } } end
    end
    -- the strength as the game sets it when the thing is built (ISBuildIsoEntity, the thumpable's max
    -- health): the script's health (0 where it has none) + its bonus health at the sandbox's Construction
    -- Bonus Points multiplier + the character's highest relevant skill level x the script's skill base
    -- health. (The older getHealth helper that reads a fixed health alone is not what the build uses.)
    -- Barricades carry none of the three: no line.
    local thump = script and call(script, "getIsThumpable")
    local base = math.max(script and call(script, "getHealth") or 0, 0)
    local skillBase = math.max(script and call(script, "getSkillBaseHealth") or 0, 0)
    local bonus = math.max(script and call(script, "getBonusHealth") or 0, 0)
    if bonus > 0 then
        local okM, mult = pcall(function() return getSandboxOptions():getOptionByName("ConstructionBonusPoints"):getValue() end)
        local k = ({ [1] = 0.5, [2] = 0.7, [3] = 1.0, [4] = 1.3, [5] = 1.5 })[okM and mult or 3] or 1.0
        bonus = math.floor(bonus * k + 0.5)
    end
    local skill, perkName = 0, ""
    if skillBase > 0 then
        skill = (call(e.recipe, "getHighestRelevantSkillLevel", player) or 0) * skillBase
        -- the skill it grows with: the recipe's highest relevant one; at level 0 the game names none,
        -- so the recipe's first required skill, else carpentry (the game's wood rule)
        local perk = call(e.recipe, "getHighestRelevantSkill", player)
        if perk ~= nil then perkName = tostring(call(perk, "getName") or "") end
        if perkName == "" and e.skillDefs and e.skillDefs[1] then perkName = tostring(e.skillDefs[1].name or "") end
        if perkName == "" and Perks and Perks.Woodwork then
            -- (Perks.Woodwork is the perk itself in Lua: its own name, as the skill chips read it; the
            -- factory's getPerk wants its enum and gave nothing)
            perkName = tostring(call(Perks.Woodwork, "getName") or "")
            if perkName == "" and PerkFactory and PerkFactory.getPerkName then
                local okN, nm = pcall(PerkFactory.getPerkName, Perks.Woodwork)
                if okN and nm then perkName = tostring(nm) end
            end
        end
    end
    local total = base + bonus + skill
    -- a thing that is not thumpable (a barricade: its strength is each plank's) has no line
    if thump ~= false and (base > 0 or skillBase > 0 or bonus > 0) then
        local parts = {}
        if base > 0 then parts[#parts + 1] = tostring(base) end
        if skillBase > 0 then
            parts[#parts + 1] = (skill > 0) and ZeD.tr("UI_ZeD_Preview_FromSkill", tostring(skill), perkName)
                                            or ZeD.tr("UI_ZeD_Preview_GrowsWith", perkName)
        end
        if bonus > 0 then parts[#parts + 1] = ZeD.tr("UI_ZeD_Preview_Bonus", tostring(bonus)) end
        local showParts = #parts > 1 or (skillBase > 0 and skill == 0)
        d.strength = showParts and (tostring(total) .. " (" .. table.concat(parts, " + ") .. ")") or tostring(total)
    end
    local sk = {}
    for _, s in ipairs(e.skillDefs or {}) do sk[#sk + 1] = tostring(s.name) .. " " .. tostring(s.required) end
    d.skill = (#sk > 0) and table.concat(sk, ", ") or nil
end

local MADE_MS = 5000   -- how long the item made to read its facts is kept

-- A CRAFT RECIPE: the item you would get, and what changes from the one of yours it upgrades
local function craftData(d, t, player)
    local e = t.entry
    local out = e.outputDefs and e.outputDefs[1] or nil
    -- a script item's full type: getFullType where it has one, else module.name (the drawer's pre-bake asks
    -- only for getFullType, which the game's script items lack, so its output types come up empty)
    local function ftOf(it)
        if not it then return nil end
        local ft = call(it, "getFullType") or call(it, "getFullName")
        if not ft then
            local mod = call(it, "getModule")
            local nm = call(it, "getName")
            if nm then ft = tostring(mod and call(mod, "getName") or "Base") .. "." .. tostring(nm) end
        end
        return ft
    end
    local types = {}
    if out then for ft in pairs(out.validTypes or {}) do types[#types + 1] = ft end end
    if #types == 0 then
        pcall(function()
            local outs = e.recipe:getOutputs()
            local o0 = outs and outs:size() > 0 and outs:get(0) or nil
            local poss = o0 and o0:getPossibleResultItems() or nil
            if poss then for i = 0, poss:size() - 1 do local ft = ftOf(poss:get(i)); if ft then types[#types + 1] = ft end end end
        end)
    end
    table.sort(types)
    d.outName = (out and out.name) or e.displayName
    local inv = call(player, "getInventory")
    -- An output written through a mapper (the item you get follows the item you put in: nails on a bat
    -- give that bat's spiked kind; Divide Food's bowl follows the food). Its possible results are the
    -- mapper's, so the gate is the mapper itself, not an empty type list (that never opened: QA B11-1).
    -- The result shown: the one the drawer's gather got from the game for what is in reach
    -- (rd.outItems, CC.resolveMappedOutputs), else the one whose pattern you carry, else the mapper's first.
    local mappedBase = nil
    do
        local okM, results, mapper = pcall(function()
            local o0 = out and out.outputRef or nil
            if not o0 then
                local outs = e.recipe:getOutputs()
                o0 = outs and outs:size() > 0 and outs:get(0) or nil
            end
            local mp = o0 and o0:getOutputMapper() or nil
            return mp and mp:getResultItems() or nil, mp
        end)
        if okM and results and results:size() > 0 then
            types = {}   -- (the mapper's results, listed once below; QA B11-1)
            local o = t.obj
            local rd = o and ((o.state and o.state._rdLast and o.state._rdLast.entry == e) and o.state._rdLast or o.rd) or nil
            local pick = rd and rd.outItems and rd.outItems[1] or nil
            for i = 0, results:size() - 1 do
                if pick then break end   -- (the game already named it for what is in reach)
                local r = results:get(i)
                local pat = call(mapper, "getPatternForResult", r)
                if pat then
                    for j = 0, pat:size() - 1 do
                        local pft = ftOf(pat:get(j))
                        local carried = pft and inv and call(inv, "getFirstTypeRecurse", pft) or nil
                        if carried then pick, mappedBase = r, carried; break end
                    end
                end
                if pick then break end
            end
            pick = pick or results:get(0)
            for i = 0, results:size() - 1 do
                local ft = ftOf(results:get(i))
                if ft then types[#types + 1] = ft end
            end
            local pft = ftOf(pick)
            if pft then
                for i, ft in ipairs(types) do if ft == pft then table.remove(types, i); break end end
                table.insert(types, 1, pft)
            end
            d.outName = call(pick, "getDisplayName") or d.outName
        end
    end
    d.others = math.max(0, #types - 1)
    -- the facts as the item card lists them, plus the condition it is made with (a bar on the card, a
    -- number here: the thing to compare when the question is what lasts)
    local function factsOf(it)
        local f, b, c = ZeD.itemFacts(it)
        if c == "Weapon" or c == "Firearm" or c == "Clothing" then
            local cm = call(it, "getConditionMax")
            if cm and cm > 0 then f[#f + 1] = { label = ZeD.tr("UI_ZeD_Preview_Condition"), value = tostring(cm) } end
        end
        return f, b, c
    end
    -- (the item is made once and kept for a few seconds, not made and thrown away with every refresh, four times a
    -- second; another output makes another at once. Its facts are only read. QA's hunt c16-S3, Dec 22 2026)
    local now = getTimestampMs()
    local m = t._made
    if not (m and m.ft == types[1] and now >= m.at and now - m.at < MADE_MS) then
        m = { ft = types[1], at = now }
        if types[1] and instanceItem then
            local okI, it = pcall(instanceItem, types[1])
            if okI then m.item = it end
        end
        local it = m.item
        if it and ZeD.itemFacts then m.facts, m.bars, m.cat = factsOf(it) end
        m.tex = it and (call(it, "getTex") or call(it, "getTexture")) or nil
        m.weight = it and call(it, "getActualWeight") or nil
        t._made = m
    end
    local item = m.item
    d.facts, d.bars, d.cat = m.facts, m.bars, m.cat
    d.tex = m.tex or e.iconTex
    d.weight = m.weight
    -- the item of yours the recipe would change: an input the recipe uses up (not a tool it keeps, so a
    -- hammer never stands in for the bat) of the output's kind, that you carry
    if item and mappedBase then
        local f2, _, c2 = factsOf(mappedBase)
        if c2 == d.cat then d.base, d.baseFacts, d.baseName = mappedBase, f2, call(mappedBase, "getDisplayName") end
    end
    if item and not d.base and d.cat and (d.cat == "Weapon" or d.cat == "Firearm" or d.cat == "Clothing") then
        for _, inp in ipairs(e.inputDefs or {}) do
            if not (inp.isTool or inp.isKeep) then
                for ift in pairs(inp.validTypes or {}) do
                    local it = inv and call(inv, "getFirstTypeRecurse", ift) or nil
                    if it then
                        local f2, _, c2 = factsOf(it)
                        if c2 == d.cat then
                            d.base, d.baseFacts, d.baseName = it, f2, call(it, "getDisplayName")
                            break
                        end
                    end
                end
            end
            if d.base then break end
        end
    end
    if d.baseFacts and d.facts then
        local byLabel = {}
        for _, f in ipairs(d.baseFacts) do byLabel[f.label] = f.value end
        d.changes = {}
        for _, f in ipairs(d.facts) do
            local old = byLabel[f.label]
            if old ~= nil and tostring(old) ~= tostring(f.value) then
                d.changes[#d.changes + 1] = { label = tostring(f.label), old = tostring(old), new = tostring(f.value), pct = pctChange(old, f.value) }
            end
        end
        local w1 = call(d.base, "getActualWeight")
        if w1 and d.weight and math.abs(w1 - d.weight) > 0.005 then
            d.changes[#d.changes + 1] = { label = ZeD.tr("UI_ZeD_Preview_Weight"), old = string.format("%.1f", w1), new = string.format("%.1f", d.weight) }
        end
    end
    local sk = {}
    for _, s in ipairs(e.skillDefs or {}) do sk[#sk + 1] = tostring(s.name) .. " " .. tostring(s.required) end
    d.skill = (#sk > 0) and table.concat(sk, ", ") or nil
end

function def.refresh(t, player)
    local e, o = t.entry, t.obj
    local d = { words = e.description }
    if o.config.prefix == "build" then
        -- (worked out once per skill level: the engine's recipe list is built for it, so not every refresh; a level
        -- gained with the card open works it out again, as the strength grows with it. QA PV3, Nov 26 2026: Carpentry
        -- 2 to 4 left the log fence at 300 where the game's is 400)
        local lvl = call(t.entry.recipe, "getHighestRelevantSkillLevel", player) or 0
        if not t._bd or t._bdLvl ~= lvl then t._bd = {}; t._bdLvl = lvl; buildData(t._bd, t, player) end
        for k, v in pairs(t._bd) do d[k] = v end
    else
        craftData(d, t, player)
    end
    t.d = d
    -- the drawer's own reading of the recipe, fresh when it is still this one
    local rd = (o.state._rdLast and o.state._rdLast.entry == e) and o.state._rdLast or o.rd
    local can = rd ~= nil and rd.status == "craftable" and rd.learned ~= false and rd.hasSkill ~= false
    local needs = nil
    if rd and rd.learned == false then needs = ZeD.tr("UI_ZeD_Preview_NeedLearn")
    elseif rd and rd.hasSkill == false then needs = ZeD.tr("UI_ZeD_Preview_NeedSkill")
    elseif not can then needs = ZeD.tr("UI_ZeD_Preview_NeedParts") end
    local labelKey = o.config.buildLabel or "IGUI_CraftingWindow_Craft"
    t.verbs = { {
        id = "go", label = ZeD.btnCase and ZeD.btnCase(getText(labelKey)) or getText(labelKey), primary = true,
        enabled = can and true or false, needs = needs, hint = ZeD.tr("UI_ZeD_Preview_HintGo"),
        run = function(pl, tt, card)
            -- the facing on show at the press, read from the card itself (B6, QA cb sweep rerun, Nov 25 2026: the
            -- one left by the last draw could be a step behind, and the cursor started on the face the card opened on)
            local tc = tt or t
            local fc = tc and tc.d and tc.d.faces and tc.d.faces[tc.face]
            if fc and fc.idx and o.state then
                o.state._buildFace = { name = tc.entry.name, nSprite = NSPRITE_OF[fc.idx] }
            end
            card:close()
            if o.config.startAction then o.config.startAction(o.win, o.state) end
        end,
    } }
end

function def.title(t) return t.entry.displayName end
function def.icon(t) return (t.d and t.d.tex) or t.entry.iconTex end

-- the tiles of a face laid as the game lays them (a square's step half a tile's width across and a
-- quarter down, a storey three quarters of a tile's height up), fitted into the box
local function drawTiles(card, tiles, x, y, w, h)
    if #tiles == 0 then return end
    local pos = {}
    local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
    for i, tl in ipairs(tiles) do
        local tw = call(tl.tex, "getWidthOrig") or call(tl.tex, "getWidth") or 0
        local th = call(tl.tex, "getHeightOrig") or call(tl.tex, "getHeight") or 0
        if tw > 0 and th > 0 then
            local dx = (tl.x - tl.y) * tw / 2
            local dy = (tl.x + tl.y) * tw / 4 - tl.z * th * 0.75
            pos[i] = { dx = dx, dy = dy, tw = tw, th = th, order = (tl.x + tl.y) * 10 + tl.z, i = i }
            if dx < minX then minX = dx end
            if dy < minY then minY = dy end
            if dx + tw > maxX then maxX = dx + tw end
            if dy + th > maxY then maxY = dy + th end
        end
    end
    local list = {}
    for _, p in pairs(pos) do list[#list + 1] = p end
    if #list == 0 then return end
    table.sort(list, function(a, b) return a.order < b.order end)
    local cw, ch = maxX - minX, maxY - minY
    local k = math.min(w / cw, h / ch)
    local ox = x + (w - cw * k) / 2 - minX * k
    local oy = y + (h - ch * k) / 2 - minY * k
    for _, p in ipairs(list) do
        card:drawTextureScaled(tiles[p.i].tex, ox + p.dx * k, oy + p.dy * k, p.tw * k, p.th * k, 1, 1, 1, 1)
    end
end

function def.body(card, x, y, w, t, player)
    local T, tm = ZeD.T, ZeD.TM
    local d = t.d
    if not d then return 0 end
    local cy = y
    if t.obj.config.prefix == "build" then
        local n = #(d.faces or {})
        -- (the face index wraps by hand: Kahlua's % keeps the sign, so (0 % n) + 1 would not land on the last)
        if n > 0 then
            if t.face < 1 then t.face = n elseif t.face > n then t.face = 1 end
        end
        local face = (n > 0) and d.faces[t.face] or nil
        -- (B6, QA cb sweep, Nov 25 2026) the facing shown is left on the drawer's state, so Build (here or the
        -- drawer's) starts the cursor on it: the cursor's nSprite for the game's face index
        if face and face.idx and t.obj.state then
            t.obj.state._buildFace = { name = t.entry.name, nSprite = NSPRITE_OF[face.idx] }
        end
        local boxH = T.px(PICTURE_H)
        UI.fill(card, x, cy, w, boxH, "surf2")
        if face then
            drawTiles(card, face.tiles, x + T.px(8), cy + T.px(8), w - T.px(16), boxH - T.px(16))
        else
            local f2, c = T.fontF2, T.textDim
            local s = ZeD.tr("UI_ZeD_Preview_NoPicture")
            card:drawText(s, x + math.floor((w - tm:MeasureStringX(f2, s)) / 2), cy + math.floor((boxH - tm:getFontHeight(f2)) / 2), c.r, c.g, c.b, c.a or 1, f2)
        end
        ZeD.Atoms.frame(card, x, cy, w, boxH, T.borderS)
        cy = cy + boxH + T.px(6)
        if n > 1 then
            local bh = T.buttonH
            local bw = UI.buttonW("<")
            UI.button(card, x, cy, "<", { w = bw, h = bh, hover = UI.hovered(card, "oc:faceL"), focus = card:focusOf("oc:faceL") })
            -- (the index wraps at the press itself, so it is never 0 or past the end between frames)
            -- (B6, QA cb sweep, Nov 25 2026) The faces are listed in the game's index order, N W S E, and ">" stepped
            -- that way, the opposite of the build cursor's RB and R (W N E S, ISBuildingObject). ">" now steps as RB
            -- turns (back down the list) and "<" as LB, so the card and the cursor turn the same way.
            card:zone({ fid = "oc:faceL", x = x, y = cy, w = bw, h = bh, body = true, help = ZeD.tr("UI_ZeD_Preview_TurnLeft"),
                run = function() t.face = (t.face < n) and (t.face + 1) or 1 end })
            UI.button(card, x + w - bw, cy, ">", { w = bw, h = bh, hover = UI.hovered(card, "oc:faceR"), focus = card:focusOf("oc:faceR") })
            card:zone({ fid = "oc:faceR", x = x + w - bw, y = cy, w = bw, h = bh, body = true, help = ZeD.tr("UI_ZeD_Preview_TurnRight"),
                run = function() t.face = (t.face > 1) and (t.face - 1) or n end })
            local nm = face and face.name or ""
            if FACE_KEYS[nm] then nm = ZeD.tr(FACE_KEYS[nm]) end
            local label = (nm ~= "") and ZeD.tr("UI_ZeD_Preview_Facing", nm) or ""
            local f2, c = T.fontF2, T.text
            card:drawText(label, x + math.floor((w - tm:MeasureStringX(f2, label)) / 2), cy + math.floor((bh - tm:getFontHeight(f2)) / 2), c.r, c.g, c.b, c.a or 1, f2)
            cy = cy + bh + T.px(8)
        end
        if d.words then cy = cy + UI.para(card, x, cy, w, d.words) + T.px(6) end
        if d.strength then cy = cy + UI.pairWide(card, x, cy, w, ZeD.tr("UI_ZeD_Preview_Strength"), d.strength) end
        if d.skill then cy = cy + UI.pairWide(card, x, cy, w, ZeD.tr("UI_ZeD_Preview_Skill"), d.skill) end
    else
        cy = cy + UI.section(card, x, cy, w, ZeD.tr("UI_ZeD_Preview_YouGet")) + T.px(4)
        local isz = T.px(ITEM_ICON)
        UI.fill(card, x, cy, isz, isz, "surf2")
        if d.tex then card:drawTextureScaledAspect(d.tex, x + T.px(4), cy + T.px(4), isz - T.px(8), isz - T.px(8), 1, 1, 1, 1) end
        ZeD.Atoms.frame(card, x, cy, isz, isz, T.borderS)
        local f2, f5 = T.fontF2, T.fontF5
        local nx = x + isz + T.px(8)
        local c = T.text
        card:drawText(ZeD.Atoms.truncateText(tostring(d.outName or ""), f2, x + w - nx), nx, cy + T.px(2), c.r, c.g, c.b, c.a or 1, f2)
        if d.others > 0 then
            local dc = T.textDim
            card:drawText(ZeD.tr(d.others == 1 and "UI_ZeD_Preview_OneOfOne" or "UI_ZeD_Preview_OneOf", tostring(d.others)), nx, cy + T.px(4) + tm:getFontHeight(f2), dc.r, dc.g, dc.b, dc.a or 1, f5)
        end
        cy = cy + isz + T.px(6)
        if d.words then cy = cy + UI.para(card, x, cy, w, d.words) + T.px(6) end
        for _, f in ipairs(d.facts or {}) do cy = cy + UI.pairWide(card, x, cy, w, tostring(f.label), tostring(f.value)) end
        if d.weight then cy = cy + UI.pairWide(card, x, cy, w, ZeD.tr("UI_ZeD_Preview_Weight"), string.format("%.1f", d.weight)) end
        if d.skill then cy = cy + UI.pairWide(card, x, cy, w, ZeD.tr("UI_ZeD_Preview_Skill"), d.skill) end
        if d.changes and #d.changes > 0 then
            cy = cy + T.px(6) + UI.section(card, x, cy, w, ZeD.tr("UI_ZeD_Preview_Changes"), d.baseName) + T.px(4)
            for _, ch in ipairs(d.changes) do
                local v = ZeD.tr("UI_ZeD_Preview_ChangeLine", ch.old, ch.new)
                if ch.pct then v = v .. string.format(" (%+d%%)", ch.pct) end
                cy = cy + UI.pairWide(card, x, cy, w, ch.label, v)
            end
        end
    end
    return cy - y
end

OC.register(def)
print("[ZeD] ObjectCards: recipe preview card loaded")
return def
