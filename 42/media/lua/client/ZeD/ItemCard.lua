-- ZeD-UI/42/media/lua/client/ZeD/ItemCard.lua
-- ============================================================================
-- O08: ITEM CARD — the organism's class, input and dispatch. Client.
-- ZeD_ItemCard is the one card for any inventory item: sticky chrome on top,
-- scrollable body below. This file owns the class (lifecycle, scroll, fold
-- state, rename), the pointer and controller input, and the dispatch that
-- turns a card press into vanilla's own actions. What the card draws each
-- frame lives in ItemCardOrganism.lua (renderBody); the zone data builders
-- at the end (ZeD.ItemDetail) are shared with the Equip tab.
-- Fold state persists per disclosure key via player modData.
-- ============================================================================
require "ISUI/ISPanel"
require "ZeD/Atoms"
require "ZeD/AtomExtensions"
require "ZeD/ZeD_Refresh"
require "ZeD/Molecules"
require "ZeD/ZeD_AddonAPI"
require "ZeD/ZeD_HerbalName"   -- (berry and mushroom names, who reads nutrition: QA K3/K17)
ZeD = ZeD or {}
ZeD_ItemCard = ISPanel:derive("ZeD_ItemCard")
ZeD.ItemCard = ZeD.ItemCard or {}

-- ============================================================================
-- PLUG-IN POINTS ON THE ITEM CARD (1.0 add-on API; docs/ADDON_API.md)
--   ZeD.ItemCard.addMark(id, def): a mark on the mark strip, after Favorite, No craft and Dispose.
--     order                   lower first among the add-ons' marks (default 100)
--     state(item, pn)         -> { on = bool, text = words after it (dim, while there is room),
--                             hint = the help line over it } or nil (nil: no mark on this card)
--     icon                    its ZeD pixel icon id (lit in the accent while on)
--     label                   its words (a translation key, or plain words)
--     activate(card, rect, pad)  a press on it (rect: its screen rect; pad: true from the controller)
--     ZeD gives it the pad stop "toggle_<id>", the pointer's press, the hover and the focus mark;
--     Lite (no mark strip) shows none.
--   ZeD.ItemCard.addSection(id, def): a section in the card's body, after the facts, before "Used to make".
--     order                   lower first (default 100)
--     draw(card, item, x, y, w, compact) -> its height (0: nothing drawn)
--   ZeD.ItemCard.addGen(id, fn): fn() -> a value; the card's model is built again when it changes
--     (a mark's state is part of the model, kept for a moment, so a change must say so).
-- Nothing registered: the strip has its three marks, the body its own sections, as before.
-- ============================================================================
ZeD.ItemCard._marks = ZeD.ItemCard._marks or { list = {}, byId = {}, rev = 0 }   -- (a registry, the shape ZeD.API.registry makes: nothing needs the API until one registers)
ZeD.ItemCard._sections = ZeD.ItemCard._sections or { list = {}, byId = {}, rev = 0 }
ZeD.ItemCard._gens = ZeD.ItemCard._gens or { list = {}, byId = {}, rev = 0 }
ZeD.ItemCard._genSeen = ZeD.ItemCard._genSeen or {}
ZeD.ItemCard._genN = ZeD.ItemCard._genN or 0

function ZeD.ItemCard.addMark(id, def)
    if type(def) ~= "table" then return false end
    -- (the names the card uses each frame, made once: the model's fields and the pad stop)
    def._textKey, def._hintKey, def._stopId = tostring(id) .. "Text", tostring(id) .. "Hint", "toggle_" .. tostring(id)
    local ok = ZeD.API.add(ZeD.ItemCard._marks, "card mark", id, def)
    -- its icon on the chip (ZeD.Atoms.drawFlagChip draws FLAG_ICON[kind])
    if ok and def.icon and ZeD.Atoms and type(ZeD.Atoms.FLAG_ICON) == "table" then ZeD.Atoms.FLAG_ICON[id] = def.icon end
    return ok
end
function ZeD.ItemCard.addSection(id, def)
    return ZeD.API.add(ZeD.ItemCard._sections, "card section", id, def)
end
function ZeD.ItemCard.addGen(id, fn)
    if type(fn) ~= "function" then return false end
    return ZeD.API.add(ZeD.ItemCard._gens, "card gen", id, { fn = fn })
end

--- A number that changes whenever any registered gen's value changes (it joins the model's cache key).
function ZeD.ItemCard.genKey()
    local seen = ZeD.ItemCard._genSeen
    for _, def in ipairs(ZeD.ItemCard._gens.list) do
        local v = ZeD.API.call("card gen " .. def.id, def.fn)
        if v ~= seen[def.id] then
            seen[def.id] = v
            ZeD.ItemCard._genN = ZeD.ItemCard._genN + 1
        end
    end
    return ZeD.ItemCard._genN
end

--- The registered marks' states into the model's marks m: m[id] = on, m[id .. "Text"], m[id .. "Hint"]
--- (a mark whose state is nil is left out: no chip, no stop).
function ZeD.ItemCard.markStates(m, item, pn)
    for _, def in ipairs(ZeD.ItemCard._marks.list) do
        local st = def.state and ZeD.API.call("card mark " .. def.id .. " state", def.state, item, pn)
        if type(st) == "table" then
            m[def.id] = st.on and true or false
            m[def._textKey] = st.text
            m[def._hintKey] = st.hint
        end
    end
end

--- Draw the registered body sections from y down; returns their height together.
function ZeD.ItemCard.drawSections(card, item, x, y, w, compact)
    local h = 0
    for _, def in ipairs(ZeD.ItemCard._sections.list) do
        if def.draw then
            h = h + (tonumber((ZeD.API.call("card section " .. def.id .. " draw", def.draw, card, item, x, y + h, w, compact))) or 0)
        end
    end
    return h
end

--- A registered mark pressed (pad: from the controller): its activate, with its rect on the screen.
function ZeD.ItemCard.activateMark(card, id, pad)
    local def = ZeD.ItemCard._marks.byId[id]
    local r = card and card._markRects and card._markRects[id]
    if not (def and def.activate and r and card.item) then return end
    ZeD.API.call("card mark " .. id .. " activate", def.activate, card, r, pad and true or false)
end
-- A body row is a controller stop only while all of it is inside the body's view (card-local top..bottom)
function ZeD.ItemCard.rowInView(y, h, top, bottom)
    if not (top and bottom) then return true end
    return y >= top and y + h <= bottom
end

local safeGet = ZeD.Atoms.safeGet

local wrapText = ZeD.Atoms.wrapText

local function getStatRowH()
    local T = ZeD.T
    local a = ZeD.TM:getFontHeight(T.fontF1)
    local b = ZeD.TM:getFontHeight(T.fontF2)
    local tall = math.max(a, b)
    return tall + math.max(T.px(2), math.floor(tall * 0.15))
end

local function getItemCategory(item)
    if not item then return "Item" end
    if safeGet(item, "getFluidContainer") or (ZeD.ItemMeter and ZeD.ItemMeter.fluidOf(item)) then return "Fluid" end   -- (on the floor: its world object's)
    if instanceof(item, "HandWeapon") then
        local ammo = safeGet(item, "getAmmoType")
        if ammo and ammo ~= "" then return "Firearm" end
        return "Weapon"
    end
    local cat = safeGet(item, "getCategory")
    if cat == "Food" then return "Food" end
    if cat == "Clothing" then return "Clothing" end
    if instanceof(item, "DrainableComboItem") then return "Drainable" end
    if cat == "Literature" then return "Literature" end
    local cap = safeGet(item, "getItemCapacity")
    if cat == "Container" or (cap and cap > 0) then return "Container" end
    if instanceof(item, "Key") then return "Key" end
    if safeGet(item, "canEmitLight") then return "Light" end
    return "Item"
end

local function getStatusAlerts(item)
    local al = {}
    if safeGet(item,"isBroken") then table.insert(al,{text="Broken",variant="danger"}) end
    local w = safeGet(item,"getWetness"); if w and w>15 then table.insert(al,{text="Wet",variant="warning"}) end
    if safeGet(item,"isRotten") then table.insert(al,{text="Rotten",variant="danger"})
    elseif safeGet(item,"isBurnt") then table.insert(al,{text="Burnt",variant="warning"}) end
    if safeGet(item,"isFrozen") then table.insert(al,{text="Frozen",variant="info"}) end
    if safeGet(item,"isTainted") or safeGet(item,"isTaintedWater") then table.insert(al,{text="Tainted",variant="danger"}) end
    if safeGet(item,"isActivated") then table.insert(al,{text="On",variant="positive"}) end
    if safeGet(item,"isEquipped") then table.insert(al,{text="Equipped",variant="accent"}) end
    if safeGet(item,"isFavorite") then table.insert(al,{text="Fav",variant="accent"}) end
    if safeGet(item,"hasBlood") then table.insert(al,{text="Bloody",variant="danger"}) end
    if safeGet(item,"hasDirt") then table.insert(al,{text="Dirty",variant="warning"}) end
    if safeGet(item,"isbDangerousUncooked") and not safeGet(item,"isCooked") and not safeGet(item,"isBurnt") then
        table.insert(al,{text="Raw!",variant="danger"}) end
    return al
end

local function formatWeapon(item)
    local s = {}
    local mn,mx = safeGet(item,"getMinDamage"),safeGet(item,"getMaxDamage")
    if mn and mx then table.insert(s,{label="Damage",value=string.format("%.1f - %.1f",mn,mx)}) end
    local sp = safeGet(item,"getBaseSpeed")
    if sp then local l="Normal"; if sp<1 then l="Fast" elseif sp>2 then l="Slow" end; table.insert(s,{label="Speed",value=l}) end
    local r = safeGet(item,"getMaxRange"); if r and r>0 then table.insert(s,{label="Range",value=string.format("%.1f",r)}) end
    local c = safeGet(item,"getCriticalChance"); if c and c>0 then table.insert(s,{label="Crit",value=math.floor(c).."%"}) end
    local k = safeGet(item,"getPushBackMod"); if k and k>0 then table.insert(s,{label=ZeD.tr("UI_ZeD_Card_Knockback"),value=string.format("%.2f",k)}) end
    local t = safeGet(item,"getTreeDamage"); if t and t>0 then table.insert(s,{label="Tree dmg",value=string.format("%.0f",t)}) end
    return s
end
-- (KISS #29) Bandage on a bandage's card: the worst wound with no bandage on it, worst first as the Health tab and the
-- Medicine chord rank them (DpadWheels.H.partRank, then the less healthy part, then the body's order); the game's own
-- applyBandage brings the bandage over and runs ISApplyBandage. Nothing to bandage: the character says so.
ZeD.ItemCard.bandageWorst = function(player, item)
    local okB, best = pcall(function()
        local H = ZeD.DpadWheels and ZeD.DpadWheels.H
        local parts = player:getBodyDamage():getBodyParts()
        local pick, pr, ph = nil, 99, 1000
        for i = 0, parts:size() - 1 do
            local bp = parts:get(i)
            if not bp:bandaged() and (bp:bitten() or bp:bleeding() or bp:scratched() or bp:isCut() or bp:deepWounded()
               or bp:getBurnTime() > 0) then
                local rank = (H and H.partRank and H.partRank(player, bp)) or 5
                local health = bp:getHealth()
                if rank < pr or (rank == pr and health < ph) then pick, pr, ph = bp, rank, health end
            end
        end
        return pick
    end)
    if okB and best then
        ISInventoryPaneContextMenu.applyBandage(item, best, player:getPlayerNum())
    else
        pcall(function() player:setHaloNote(ZeD.tr("UI_ZeD_Card_NoWoundToBandage")) end)
    end
end
-- (KISS #54) "Jammed, press X": the jam says which key racks it, wherever a card shows Jammed. The key is the player's
-- own Rack Firearm binding (the game's name for it); a key that is not bound, or any trouble reading it, gives plain Jammed.
ZeD.ItemCard.jammedWords = function()
    local okK, name = pcall(function()
        local code = getCore():getKey("Rack Firearm")
        if not code or code == 0 then return nil end
        return getKeyName(code)
    end)
    if okK and name and name ~= "" then return ZeD.tr("UI_ZeD_JammedKey", tostring(name)) end
    return ZeD.tr("UI_ZeD_Jammed")
end
local function formatFirearm(item)
    local s = {}
    local mn,mx = safeGet(item,"getMinDamage"),safeGet(item,"getMaxDamage")
    if mn and mx then table.insert(s,{label="Damage",value=string.format("%.1f - %.1f",mn,mx)}) end
    local r = safeGet(item,"getMaxRange"); if r and r>0 then table.insert(s,{label="Range",value=string.format("%.1f",r)}) end
    local c = safeGet(item,"getCriticalChance"); if c and c>0 then table.insert(s,{label="Crit",value=math.floor(c).."%"}) end
    if safeGet(item,"isJammed") == true then table.insert(s,{label="Status",value=ZeD.ItemCard.jammedWords(),color=ZeD.T.danger}) end  -- (QA B5-11, KISS #54)
    local cur,mx2 = safeGet(item,"getCurrentAmmoCount"),safeGet(item,"getMaxAmmo")
    if mx2 and mx2>0 then table.insert(s,{label="Ammo",value=(cur or 0).."/"..mx2}) end
    -- (getAmmoType is an AmmoType object, not a string: ammoOf reads it and finds the ammo's own name;
    -- the label is the game's own "Ammo Type", translated in every language; its Title Case is
    -- kept on purpose, since game wording wins and lowercasing would break German nouns)
    local _, an = ZeD.Atoms.ammoOf(item); if an then table.insert(s,{label=getText("ContextMenu_AmmoType"),value=an}) end
    return s
end
local function formatFood(item)
    local T=ZeD.T; local s={}
    -- (0.5 added before each floor: the game hands -0.15 over as -0.15000000596, which showed as -16. Dec 22 2026, c10-B5)
    -- Player-affecting stats only — nutrition (calories/carbs/proteins/fat) is the nutrition label's job
    local h=safeGet(item,"getHungerChange"); if h and h~=0 then local v=math.floor(h*100+0.5); table.insert(s,{label="Hunger",value=string.format("%+d",v),color=v<0 and T.positive or T.warning}) end
    local t=safeGet(item,"getThirstChange"); if t and t~=0 then local v=math.floor(t*100+0.5); table.insert(s,{label="Thirst",value=string.format("%+d",v),color=v<0 and T.positive or T.warning}) end
    local u=safeGet(item,"getUnhappyChange"); if u and u~=0 then local v=math.floor(u+0.5); table.insert(s,{label="Unhappiness",value=string.format("%+d",v),color=v<0 and T.positive or T.warning}) end
    local b=safeGet(item,"getBoredomChange"); if b and b~=0 then local v=math.floor(b+0.5); table.insert(s,{label="Boredom",value=string.format("%+d",v),color=v<0 and T.positive or T.warning}) end
    local alc=safeGet(item,"getAlcoholPower"); if alc and alc>0 then table.insert(s,{label="Alcohol",value=string.format("%.1f",alc),color=T.warning}) end
    -- (no Poison row: the game's food tooltip never shows poison power; QA K3, Nov 25 2026)
    local heat=safeGet(item,"getHeat")
    if heat and heat>1.3 then table.insert(s,{label="Temp",value="Hot",color=T.warning})
    elseif heat and heat<0.5 then table.insert(s,{label="Temp",value="Cold",color=T.info}) end
    if safeGet(item,"isGoodHot") then table.insert(s,{label="Note",value="Better hot",color=T.positive}) end
    if safeGet(item,"isBadCold") then table.insert(s,{label="Note",value="Bad cold",color=T.warning}) end
    if safeGet(item,"isCooked") and not safeGet(item,"isBurnt") then table.insert(s,{label="Status",value="Cooked",color=T.positive}) end
    return s
end
local function formatClothing(item)
    local T=ZeD.T; local s={}
    -- No body-location row: the zones list already names the covered parts
    local bite=safeGet(item,"getBiteDefense"); if bite and bite>0 then table.insert(s,{label="Bite def.",value=math.floor(bite).."%"}) end
    local scr=safeGet(item,"getScratchDefense"); if scr and scr>0 then table.insert(s,{label="Scratch",value=math.floor(scr).."%"}) end
    local cm=safeGet(item,"getCombatSpeedModifier"); if cm and cm~=0 then table.insert(s,{label="Move pen.",value=string.format("%.1f",cm),color=cm>0 and T.warning or T.positive}) end
    local fab=safeGet(item,"getFabricType"); if fab and tostring(fab)~="" then table.insert(s,{label="Fabric",value=tostring(fab)}) end
    local wet=safeGet(item,"getWetness"); if wet and wet>0 then table.insert(s,{label="Wetness",value=math.floor(wet).."%",color=wet>50 and T.danger or (wet>15 and T.warning or T.textSec)}) end
    return s
end
local function formatFluid(item)
    local T=ZeD.T; local s={}
    local fc=(ZeD.ItemMeter and ZeD.ItemMeter.fluidOf(item)) or safeGet(item,"getFluidContainer"); if not fc then return s end
    local fluid=safeGet(fc,"getPrimaryFluid")
    if fluid then local fn=safeGet(fluid,"getTranslatedName") or safeGet(fluid,"getFluidTypeString"); if fn and tostring(fn)~="" then table.insert(s,{label="Contents",value=tostring(fn)}) end end
    local amt,cap=safeGet(fc,"getAmount"),safeGet(fc,"getCapacity")
    if amt and cap and cap>0 then local str=cap<1 and string.format("%.0f / %.0f mL",amt*1000,cap*1000) or string.format("%.1f / %.1f L",amt,cap); table.insert(s,{label="Amount",value=str}) end
    local props=safeGet(fc,"getProperties")
    if props then
        local fH=safeGet(props,"getHungerChange"); if fH and fH~=0 then local v=math.floor(fH*100+0.5); table.insert(s,{label="Hunger",value=string.format("%+d",v),color=v<0 and T.positive or T.warning}) end
        local fT=safeGet(props,"getThirstChange"); if fT and fT~=0 then local v=math.floor(fT*100+0.5); table.insert(s,{label="Thirst",value=string.format("%+d",v),color=v<0 and T.positive or T.warning}) end
        local fU=safeGet(props,"getUnhappyChange"); if fU and fU~=0 then local v=math.floor(fU+0.5); table.insert(s,{label="Unhappiness",value=string.format("%+d",v),color=v<0 and T.positive or T.warning}) end
        local fA=safeGet(props,"getAlcohol"); if fA and fA>0 then table.insert(s,{label="Alcohol",value=string.format("%.2f",fA),color=T.warning}) end
        local fC=safeGet(props,"getCalories"); if fC and fC>0 then table.insert(s,{label="Calories",value=string.format("%.0f",fC)}) end
        local fP=safeGet(props,"getProteins"); if fP and fP>0 then table.insert(s,{label="Proteins",value=string.format("%.1f",fP)}) end
        local fCb=safeGet(props,"getCarbohydrates"); if fCb and fCb>0 then table.insert(s,{label="Carbs",value=string.format("%.1f",fCb)}) end
        local fL=safeGet(props,"getLipids"); if fL and fL>0 then table.insert(s,{label="Fat",value=string.format("%.1f",fL)}) end
    end
    local hu=safeGet(item,"getHungerChange")
    if hu and hu~=0 then local has=false; for _,x in ipairs(s) do if x.label=="Hunger" then has=true break end end
        if not has then local v=math.floor(hu*100+0.5); table.insert(s,{label="Hunger",value=string.format("%+d",v),color=v<0 and T.positive or T.warning}) end end
    local th=safeGet(item,"getThirstChange")
    if th and th~=0 then local has=false; for _,x in ipairs(s) do if x.label=="Thirst" then has=true break end end
        if not has then local v=math.floor(th*100+0.5); table.insert(s,{label="Thirst",value=string.format("%+d",v),color=v<0 and T.positive or T.warning}) end end
    if safeGet(fc,"isTainted") then table.insert(s,{label="Quality",value="Tainted",color=T.danger}) end
    local tk=safeGet(fc,"isTaintedStatusKnown"); if tk==false then table.insert(s,{label="Quality",value="Unknown"}) end
    return s
end
local function formatContainer(item)
    local s={}; local cap=safeGet(item,"getItemCapacity"); if cap and cap>0 then table.insert(s,{label="Capacity",value=math.floor(cap)}) end; return s
end
local function formatLiterature(item)
    -- (the skill as the game names it in the player's language; a notebook or a magazine has none, "")
    local s={}; local sk=safeGet(item,"getSkillTrained"); if sk and sk~="" then
        table.insert(s,{label="Skill",value=(ZeD.SkillsTab and ZeD.SkillsTab.perkName) and ZeD.SkillsTab.perkName(sk) or tostring(sk)}) end
    local lv=safeGet(item,"getLvlSkillTrained"); if lv and lv>0 then table.insert(s,{label="Level",value=lv}) end
    local ml=safeGet(item,"getMaxLevelTrained"); if ml and ml>0 and ml~=lv then table.insert(s,{label="Max level",value=ml}) end
    local pg=safeGet(item,"getNumberOfPages"); local rd=safeGet(item,"getAlreadyReadPages")
    if pg and pg>0 then table.insert(s,{label="Pages",value=(rd or 0).."/"..pg}) end; return s
end
local function formatDrainable(item)
    local s={}; local u=safeGet(item,"getCurrentUsesFloat"); local d=safeGet(item,"getUseDelta")
    -- (a use of 0.1 comes over as 0.10000000149, and a full one read 9/9: what is left rounded, the most it holds as the
    -- game counts it. Dec 22 2026, c10-B5)
    if u and d and d>0 then table.insert(s,{label="Uses",value=math.floor(u/d+0.5).."/"..(safeGet(item,"getMaxUses") or math.floor(1/d+0.001))}) end; return s
end
local function formatLight(item)
    local T=ZeD.T; local s={}
    local str=safeGet(item,"getLightStrength"); if str and str>0 then table.insert(s,{label="Brightness",value=string.format("%.1f",str)}) end
    if safeGet(item,"isActivated") then table.insert(s,{label="Status",value="On",color=T.positive}) else table.insert(s,{label="Status",value="Off"}) end; return s
end
local function getStatsForItem(item)
    local c=getItemCategory(item)
    if c=="Weapon" then return formatWeapon(item) elseif c=="Firearm" then return formatFirearm(item)
    elseif c=="Food" then return formatFood(item) elseif c=="Clothing" then return formatClothing(item)
    elseif c=="Fluid" then return formatFluid(item) elseif c=="Container" then return formatContainer(item)
    elseif c=="Literature" then return formatLiterature(item) elseif c=="Drainable" then return formatDrainable(item)
    elseif c=="Light" then return formatLight(item) end; return {}   -- (a key has none: its id is the game's own number)
end
local function getBarsForItem(item)
    local bars={}; local c=getItemCategory(item)
    if c=="Food" then local oa=safeGet(item,"getOffAge"); if oa and oa>0 then local a=safeGet(item,"getAge") or 0; table.insert(bars,{label="Freshness",ratio=math.max(0,math.min(1,1-(a/oa)))}) end end
    if c=="Drainable" then local u=safeGet(item,"getCurrentUsesFloat"); if u then table.insert(bars,{label="Uses",ratio=math.max(0,math.min(1,u))}) end end
    if c=="Firearm" then local cu=safeGet(item,"getCurrentAmmoCount"); local mx=safeGet(item,"getMaxAmmo"); if cu and mx and mx>0 then table.insert(bars,{label="Ammo",ratio=math.max(0,math.min(1,cu/mx))}) end end
    if c=="Clothing" then local w=safeGet(item,"getWetness"); if w and w>0 then table.insert(bars,{label="Wetness",ratio=math.max(0,math.min(1,w/100))}) end end
    if c=="Fluid" then local fc=(ZeD.ItemMeter and ZeD.ItemMeter.fluidOf(item)) or safeGet(item,"getFluidContainer"); if fc then local a=safeGet(fc,"getAmount"); local cp=safeGet(fc,"getCapacity"); if a and cp and cp>0 then table.insert(bars,{label="Fill",ratio=math.max(0,math.min(1,a/cp))}) end end end
    if c=="Literature" then local pg=safeGet(item,"getNumberOfPages"); local rd=safeGet(item,"getAlreadyReadPages"); if pg and pg>0 and rd then table.insert(bars,{label="Read",ratio=math.max(0,math.min(1,rd/pg))}) end end
    local cond=safeGet(item,"getCondition"); local mc=safeGet(item,"getConditionMax")
    if cond and mc and mc>0 then table.insert(bars,{label="Condition",ratio=math.max(0,math.min(1,cond/mc))}) end; return bars
end
-- the facts, bars and kind of an item another surface shows without holding it (the recipe
-- preview: the item you would craft, and the one of yours it upgrades)
-- (Dec 22 2026, c10-B5: the rows above are written in English and went to the screen so in every language. Each word
-- that the game or ZeD already has is said in the player's: labels by FACT_LABELS, plain words by FACT_VALUES. A word
-- with no entry stays as written.)
ZeD.ItemCard.FACT_LABELS = {
    Damage = "Tooltip_weapon_Damage", Speed = "IGUI_BulletTracerEffect_Speed", Range = "Tooltip_weapon_Range",
    Crit = "UI_ZeD_Card_CritPct", Ammo = "Tooltip_weapon_Ammo", Status = "UI_ZeD_Adm_Status",
    Hunger = "Tooltip_food_Hunger", Thirst = "Tooltip_food_Thirst", Boredom = "Tooltip_food_Boredom",
    Unhappiness = "Tooltip_food_Unhappiness", Alcohol = "Fluid_Prop_Alcohol", Temp = "IGUI_Temperature",
    Note = "UI_ZeD_Map_NoteDefault", ["Bite def."] = "Tooltip_BiteDefense", Scratch = "Tooltip_ScratchDefense",
    ["Move pen."] = "Tooltip_CombatSpeedModifier", Fabric = "UI_ZeD_Card_Fabric", Wetness = "Tooltip_Wetness",
    Amount = "Fluid_Amount", Calories = "Fluid_Prop_Calories", Proteins = "Fluid_Prop_Proteins",
    Carbs = "Fluid_Prop_Carbohydrates", Fat = "Tooltip_food_Fat", Quality = "Attributes_Type_Quality",
    Capacity = "Tooltip_container_Capacity", Skill = "IGUI_Skill", Level = "UI_ZeD_Card_Level",
    Pages = "UI_ZeD_Loot_Pages", Uses = "Attributes_Type_Uses", Brightness = "UI_characreation_colorpicker_brightness",
    ["Tree dmg"] = "UI_ZeD_Card_TreeDamage", Contents = "UI_ZeD_Card_Contents", ["Max level"] = "UI_ZeD_Card_MaxLevel",
}
ZeD.ItemCard.FACT_VALUES = {
    Fast = "Sandbox_AnimalSpeed_option3", Normal = "IGUI_ItemType_Normal", Slow = "Sandbox_AnimalSpeed_option5",
    Hot = "IGUI_Temp_Hot", Cold = "IGUI_Temp_Cold", ["Better hot"] = "Tooltip_food_BetterHot",
    Cooked = "Tooltip_food_Cooked", Tainted = "Tooltip_tainted", Unknown = "Fluid_Unknown", On = "UI_On", Off = "UI_Off",
    ["Bad cold"] = "UI_ZeD_Card_BadCold", Cotton = "UI_ZeD_Card_Cotton", Denim = "UI_ZeD_Card_FlagDenim", Leather = "UI_ZeD_Card_FlagLeather",
}
ZeD.itemFacts = function(item)
    local facts = getStatsForItem(item)
    local L, V = ZeD.ItemCard.FACT_LABELS, ZeD.ItemCard.FACT_VALUES
    for _, f in ipairs(facts) do
        if L[f.label] then f.label = ZeD.tr(L[f.label]) end
        if V[f.value] then f.value = ZeD.tr(V[f.value]) end
    end
    return facts, getBarsForItem(item), getItemCategory(item)
end

local function getNutritionForItem(item, playerNum)
    if not instanceof(item, "Food") then return {} end
    -- the label only where the game's tooltip lists nutrition: a Nutritionist, or a packaged food the player can
    -- read (ZeD.seesNutrition, ZeD_HerbalName.lua; QA K17, Nov 25 2026)
    if ZeD.seesNutrition and not ZeD.seesNutrition(item, getSpecificPlayer(playerNum or 0)) then return {} end
    local n = {}
    -- Serving size: the whole item is one serving; its weight stands in
    local wt = safeGet(item,"getActualWeight") or safeGet(item,"getWeight") or 0
    if wt > 0 then
        table.insert(n, {label="Serving Size", value=string.format("%.1f kg", wt)})
    end
    -- Rows follow the US nutrition label's mandatory order (NLEA, 21 CFR 101.9)
    local cal = safeGet(item,"getCalories")
    table.insert(n, {label="Calories", value=cal and cal>0 and string.format("%.0f",cal) or "0"})
    local lip = safeGet(item,"getLipids")
    table.insert(n, {label="Total Fat", value=lip and lip>0 and string.format("%.1fg",lip) or "0g"})
    table.insert(n, {label="  Sat. Fat", value="-", sub=true})
    table.insert(n, {label="  Trans Fat", value="-", sub=true})
    table.insert(n, {label="Cholesterol", value="-"})
    table.insert(n, {label="Sodium", value="-"})
    local carbs = safeGet(item,"getCarbohydrates")
    table.insert(n, {label="Total Carb", value=carbs and carbs>0 and string.format("%.1fg",carbs) or "0g"})
    table.insert(n, {label="  Fiber", value="-", sub=true})
    table.insert(n, {label="  Sugars", value="-", sub=true})
    local prot = safeGet(item,"getProteins")
    table.insert(n, {label="Protein", value=prot and prot>0 and string.format("%.1fg",prot) or "0g"})
    return n
end

local function getIngredientsForItem(item)
    if not instanceof(item, "Food") then return {} end
    local ingr = {}
    local extras = safeGet(item, "getExtraItems")
    if extras then
        for i = 0, extras:size() - 1 do
            local fullType = extras:get(i)
            local script = ScriptManager.instance:getItem(fullType)
            local name = fullType:match("%.(.+)") or fullType
            if script then name = script:getDisplayName() or name end
            table.insert(ingr, { name = name, spice = false })
        end
    end
    local spices = safeGet(item, "getSpices")
    if spices then
        for i = 0, spices:size() - 1 do
            local fullType = spices:get(i)
            local script = ScriptManager.instance:getItem(fullType)
            local name = fullType:match("%.(.+)") or fullType
            if script then name = script:getDisplayName() or name end
            table.insert(ingr, { name = name, spice = true })
        end
    end
    -- Fallback: if no evolved ingredients, the item itself is the ingredient
    if #ingr == 0 then
        local dn = safeGet(item, "getDisplayName") or "???"
        table.insert(ingr, { name = dn, spice = false })
    end
    return ingr
end

-- ---------------------------------------------------------------------------
-- Shared material search for clothing repair/padding.
-- Returns needle, thread, fabric or nil, nil, nil.
-- ---------------------------------------------------------------------------
local function findClothingMaterials(player)
    local inv = player:getInventory()
    local needle = inv:getFirstTagRecurse(ItemTag.SEWING_NEEDLE)
                or inv:getItemFromType("Needle", true, true)
    local thread = inv:getFirstTagRecurse(ItemTag.THREAD)
                or inv:getItemFromType("Thread", true, true)
    local fabric = inv:getItemFromType("RippedSheets", true, true)
                or inv:getItemFromType("DenimStrips", true, true)
                or inv:getItemFromType("LeatherStrips", true, true)
    if needle and thread and fabric then
        return needle, thread, fabric
    end
    return nil, nil, nil
end

-- ---------------------------------------------------------------------------
-- Verb dispatch table — maps verb key → handler(card, def).
-- A garment's Repair and Pad use ISRepairClothing; Repair on a weapon goes
-- through FixingManager/ISFixAction; Sharpen and Wash run vanilla's own
-- recipe and wash (see each below).
-- ---------------------------------------------------------------------------
local VERB_DISPATCH = {}
-- the header verbs a controller runs on A held, never a tap (punch lists 225 and 228q): the ones that eat, drink,
-- smoke or take a pill (USE is the game's double-click, which takes pills and smokes)
local HOLD_VERBS = { EAT = true, DRINK = true, USE = true }
ZeD_ItemCard.HOLD_VERBS = HOLD_VERBS

-- a word over the character's head when a verb can't run (vanilla's halo note)
local function note(player, text) pcall(function() player:setHaloNote(text) end) end

-- a care verb pressed without what it needs: the character says its NEEDS line
local function noteNeeds(card, key)
    local player = getSpecificPlayer(card.playerNum or 0)
    local ab = card.verbAbility and card:verbAbility(key)
    if player and ab and ab.needs and ZeD.Disclose then
        note(player, ZeD.Disclose.needsLine({ label = ab.label, needs = ab.needs }))
    end
end

-- Repair (onlyHoles true) or Pad (false) every part of a garment through vanilla's
-- ISInventoryPaneContextMenu.repairAllClothing: it takes a fresh fabric for each part (one
-- action used to share one fabric, so the second failed once the first ate it), moves on to the
-- next thread when one runs low, and its repairClothing first carries the fabric, thread, needle
-- and garment out of bags or off the floor into the main inventory, where ISRepairClothing needs
-- them. (beast W2)
local function queueRepairAll(card, key, onlyHoles)
    local player = getSpecificPlayer(card.playerNum)
    if not player then return end
    local item = card.item
    local parts = safeGet(item, "getCoveredParts")
    if not parts then return end
    local needle, thread, fabric = findClothingMaterials(player)
    if not needle then noteNeeds(card, key); return end
    -- vanilla wants a plain Lua list of parts, not the Java ArrayList (beast W2)
    local list = {}
    for i = 0, parts:size() - 1 do list[#list + 1] = parts:get(i) end
    ISInventoryPaneContextMenu.repairAllClothing(player, item, list, fabric, thread, needle, onlyHoles)
end

VERB_DISPATCH.repair_all = function(card) queueRepairAll(card, "repair_all", true) end

VERB_DISPATCH.pad_all = function(card) queueRepairAll(card, "pad_all", false) end

-- The first available fixer for the item: the one a Repair press spends (the game's strongest first). Returns the
-- fixing's and the fixer's index plus the fixer's name as the game shows it, or nil. (KISS #57: the Repair button's
-- help line names it, so one click never spends a fixer he did not know about)
local function firstFixer(player, item)
    local fixingList = ZeD.getFixes(item)
    if not fixingList or fixingList:isEmpty() then return nil end
    for fi = 0, fixingList:size() - 1 do
        local fixing = fixingList:get(fi)
        for xi = 0, fixing:getFixers():size() - 1 do
            local fixer = fixing:getFixers():get(xi)
            if fixing:haveThisFixer(player, fixer, item) and ZeD.fixListed(item, fixing, fi, player:getPlayerNum()) then
                -- the item's own display name (as the game's repair menu shows it); the raw type if it has none
                local full = fixing:getModule():getName() .. "." .. fixer:getFixerName()
                local okN, nm = pcall(getItemNameFromFullType, full)
                if not (okN and nm and nm ~= "") then nm = fixer:getFixerName() end
                return fi, xi, nm
            end
        end
    end
    return nil
end
ZeD.ItemCard.firstFixerName = function(player, item)
    local _, _, nm = firstFixer(player, item)
    return nm
end

-- Shared: find the first available fixer for a given fixing, then delegate to
-- vanilla onFix which handles transferIfNeeded + ISFixAction queuing.
local function tryFixingManager(card)
    local player = getSpecificPlayer(card.playerNum)
    if not player then return end
    local item = card.item
    local fi, xi = firstFixer(player, item)
    if fi then
        ISInventoryPaneContextMenu.onFix(item, card.playerNum, fi, xi)
        return
    end
    -- No fixer in the bags: the character says what the repair needs (a
    -- greyed verb still answers a press with its reason)
    if ZeD.anyFixListed(item, ZeD.getFixes(item), card.playerNum) then noteNeeds(card, "repair") end
end

VERB_DISPATCH.repair  = function(card) tryFixingManager(card) end

-- the nearest water within two tiles of the player (vanilla's wash reach), or nil. With item: only water that holds
-- enough to wash it (ISWashClothing.GetRequiredWater, as the game's own menu asks; a nearer source with a little
-- water left made the wash stop at once, Nov 18 2026)
local function waterInReach(player, item)
    local need = 0
    if item and ISWashClothing and ISWashClothing.GetRequiredWater then
        local okN, n = pcall(ISWashClothing.GetRequiredWater, item)
        if okN and type(n) == "number" then need = n end
    end
    local sq = player:getCurrentSquare()
    local best, bestD = nil, nil
    if sq then
        local cell = getCell()
        for dx = -2, 2 do
            for dy = -2, 2 do
                local s = cell:getGridSquare(sq:getX() + dx, sq:getY() + dy, sq:getZ())
                local objs = s and s:getObjects()
                for i = 0, (objs and objs:size() or 0) - 1 do
                    local o = objs:get(i)
                    local ok, has = pcall(function() local a = o:hasWater() and o:getFluidAmount() or 0; return a > 0 and a >= need end)
                    local d = dx * dx + dy * dy
                    if ok and has and (not bestD or d < bestD) then best, bestD = o, d end
                end
            end
        end
    end
    return best
end

-- vanilla's sharpening recipes the player can run on the item now
local SHARPEN_RECIPES = { "SharpenBlade", "SharpenBladePoorlyWithFile" }
local function sharpenRecipe(player, item)
    local SM = getScriptManager()
    local containers = ISInventoryPaneContextMenu.getContainers(player)
    for _, name in ipairs(SHARPEN_RECIPES) do
        local recipe = SM:getCraftRecipe(name)
        if recipe then
            local logic = HandcraftLogic.new(player, nil, nil)
            logic:setContainers(containers)
            logic:setRecipeFromContextClick(recipe, item)
            if logic:canPerformCurrentRecipe() then return recipe end
        end
    end
    return nil
end

-- SHARPEN: the same recipes vanilla's radial menu runs
-- (ISFirearmRadialMenu.sharpenWeapon): the whetstone one, else the poor one
-- with a file. A sharpen, never a repair.
VERB_DISPATCH.sharpen = function(card)
    local player = getSpecificPlayer(card.playerNum)
    if not (player and card.item) then return end
    local recipe = sharpenRecipe(player, card.item)
    if recipe then
        ISInventoryPaneContextMenu.OnNewCraft(card.item, recipe, card.playerNum, false)
        return
    end
    note(player, ZeD.tr("UI_ZeD_Card_NeedWhetstone"))
end

-- WASH: vanilla's own wash (ISWorldObjectContextMenu.onWashClothing: walks to
-- the water, uses soap when you carry it) at the nearest water within two
-- tiles; none in reach says so instead of doing nothing.
VERB_DISPATCH.wash = function(card)
    local player = getSpecificPlayer(card.playerNum)
    if not (player and card.item) then return end
    local best = waterInReach(player, card.item)
    if not best then note(player, ZeD.tr("UI_ZeD_Card_NoWaterInReach")); return end
    -- (a garment in a bag, a crate or on the floor is brought over first: the game washes only what is in the main
    -- inventory, so the character walked to the water and nothing more. Dec 22 2026, c10-B2)
    ISInventoryPaneContextMenu.transferIfNeeded(player, card.item)
    local soap = player:getInventory():getSoapList(nil, true)
    ISWorldObjectContextMenu.onWashClothing(player, best, soap, nil, card.item)
end

-- ---------------------------------------------------------------------------
-- WHAT A CARE VERB NEEDS (conditional disclosure)
-- For each care verb of the card (Wash, Repair, Pad, Sharpen): can it be done
-- now (canDo), does it make sense now (sensible: Repair on a garment with no
-- holes, or on a weapon in full condition, does not: the verb is gone), what it
-- needs (needs: plain words for its NEEDS line and the folded row's hint) and
-- the "you could ..." words (hint). The words name only what the game itself
-- shows for the item (its sewing kit, water, a whetstone, its repair list).
-- Worked out once a second per card: they walk the bags and the squares.
-- ---------------------------------------------------------------------------
local ABILITY_MS = 1000

-- a garment's parts with a hole and no patch, and the parts that could take padding
local function holesAndPads(item)
    local parts = safeGet(item, "getCoveredParts")
    if not parts then return 0, 0 end
    local holes, pads = 0, 0
    local visual = safeGet(item, "getVisual")
    for i = 0, parts:size() - 1 do
        local part = parts:get(i)
        local hc = 0
        if visual then
            local ok, v = pcall(function() return visual:getHole(part) end)
            if ok and v then hc = v end
        end
        if not safeGet(item, "getPatchType", part) then
            if hc > 0 then holes = holes + 1 else pads = pads + 1 end
        end
    end
    return holes, pads
end

-- the item's vanilla repairs (FixingManager): whether it has any, and whether a fixer is in the bags
local function fixState(player, item)
    local list = ZeD.getFixes(item)
    local pn = player:getPlayerNum()
    if not ZeD.anyFixListed(item, list, pn) then return false, false end
    for fi = 0, list:size() - 1 do
        local fixing = list:get(fi)
        for xi = 0, fixing:getFixers():size() - 1 do
            if fixing:haveThisFixer(player, fixing:getFixers():get(xi), item) and ZeD.fixListed(item, fixing, fi, pn) then return true, true end
        end
    end
    return true, false
end

local function workOutAbility(card, key)
    local player = getSpecificPlayer(card.playerNum or 0)
    local item = card.item
    local a = { canDo = true, sensible = true }
    if not (player and item) then return a end
    local VT = ZeD.ItemCard and ZeD.ItemCard.verbText
    if key == "repair_all" or key == "pad_all" then
        local holes, pads = holesAndPads(item)
        -- (Nov 18 2026: "x and a or b" made Repair all sensible with no holes whenever a pad was possible)
        if key == "repair_all" then a.sensible = holes > 0 else a.sensible = pads > 0 end
        a.canDo = findClothingMaterials(player) ~= nil
        a.needs = ZeD.tr("UI_ZeD_Card_NeedsSewing")
        a.hint = ZeD.tr(key == "repair_all" and "UI_ZeD_Card_HintRepairHoles" or "UI_ZeD_Card_HintPad")
        a.label = VT and VT(key == "repair_all" and "REPAIR" or "PAD")
    elseif key == "wash" then
        a.canDo = waterInReach(player, item) ~= nil
        a.needs = ZeD.tr("UI_ZeD_Card_NeedsWater")
        a.hint = ZeD.tr("UI_ZeD_Card_HintWash")
        a.label = VT and VT("WASH")
    elseif key == "repair" then
        local has, can = fixState(player, item)
        local condMax = safeGet(item, "getConditionMax") or 0
        a.sensible = has and (safeGet(item, "getCondition") or condMax) < condMax
        a.canDo = can
        a.needs = ZeD.tr("UI_ZeD_Card_NeedsFixer")
        a.hint = ZeD.tr("UI_ZeD_Card_HintRepair")
        a.label = VT and VT("REPAIR")
    elseif key == "sharpen" then
        a.canDo = sharpenRecipe(player, item) ~= nil
        a.needs = ZeD.tr("UI_ZeD_Card_NeedsWhetstone")
        a.hint = ZeD.tr("UI_ZeD_Card_HintSharpen")
        a.label = VT and VT("SHARPEN")
    end
    return a
end

--- The care verb's ability now ({ canDo, sensible, needs, hint, label }), kept a second.
--- (Dec 22 2026: each verb on a second of its own. They shared one, so the bag walks, the water's 25 squares and the
--- whetstone's recipe check all fell on the same frame, once a second. Verbs worked out together come due a quarter
--- of the period apart, sooner and never later, so from then on each has a frame to itself.)
function ZeD_ItemCard:verbAbility(key)
    local now = getTimestampMs()
    local period = ZeD.Refresh and ZeD.Refresh.ms(ABILITY_MS) or ABILITY_MS
    local c = self._abil
    if not c or c.item ~= self.item then
        c = { item = self.item, a = {}, due = {}, last = 0, n = 0 }
        self._abil = c
    end
    local a, due = c.a[key], c.due[key]
    if a == nil or now > due or due - now > period then
        c.n = (now - c.last < 50 and now >= c.last) and math.min(3, c.n + 1) or 0
        c.last = now
        local ok, r = pcall(workOutAbility, self, key)
        a = ok and r or { canDo = true, sensible = true }
        c.a[key], c.due[key] = a, now + period * (1 - c.n / 4)
    end
    return a
end

-- ---------------------------------------------------------------------------
-- Clean display names for BloodBodyPartType enum values.
-- PZ gives us "Torso_Upper", "UpperArm_L" etc. — inconsistent grammar.
-- ---------------------------------------------------------------------------
local ZONE_DISPLAY_NAMES = {
    Torso_Upper  = "Upper Torso",
    Torso_Lower  = "Lower Torso",
    Back         = "Back",
    UpperArm_L   = "Left Upper Arm",
    UpperArm_R   = "Right Upper Arm",
    ForeArm_L    = "Left Forearm",
    ForeArm_R    = "Right Forearm",
    Head         = "Head",
    Neck         = "Neck",
    Groin        = "Groin",
    UpperLeg_L   = "Left Thigh",
    UpperLeg_R   = "Right Thigh",
    LowerLeg_L   = "Left Shin",
    LowerLeg_R   = "Right Shin",
    Foot_L       = "Left Foot",
    Foot_R       = "Right Foot",
    Hand_L       = "Left Hand",
    Hand_R       = "Right Hand",
}

-- ---------------------------------------------------------------------------
-- Returns per-zone data for clothing items — used by the detail zone.
-- Each entry covers one BloodBodyPartType covered by the garment.
-- ---------------------------------------------------------------------------
local function getClothingZones(item)
    if not instanceof(item, "Clothing") then return {} end
    local T     = ZeD.T
    local zones = {}
    local parts = safeGet(item, "getCoveredParts")
    if not parts then return zones end

    local condMax  = safeGet(item, "getConditionMax") or 1
    local cond     = safeGet(item, "getCondition") or condMax
    local condR    = math.max(0, math.min(1, cond / condMax))
    local hasDirt  = safeGet(item, "hasDirt") and true or false
    local wetRaw   = safeGet(item, "getWetness") or 0
    local wetPct   = math.max(0, math.min(1, wetRaw / 100))

    for i = 0, parts:size() - 1 do
        local part    = parts:get(i)
        local partStr = tostring(part)
        local name    = ZONE_DISPLAY_NAMES[partStr] or partStr:gsub("_", " ")

        -- Hole status via getVisual():getHole(part)
        local visual    = safeGet(item, "getVisual")
        local holeCount = 0
        if visual then
            local ok, hc = pcall(function() return visual:getHole(part) end)
            if ok and hc then holeCount = hc end
        end
        local hasHole = holeCount > 0

        -- Patch material (nil when unpatched)
        local patchObj = safeGet(item, "getPatchType", part)
        local patchStr = patchObj and tostring(patchObj) or nil

        -- Blood level for this zone (0-100 scale from PZ)
        local bloodRaw = safeGet(item, "getBloodlevelForPart", part) or 0
        local bloodPct = math.max(0, math.min(1, bloodRaw / 100))

        -- Zone condition: torn+unpatched zones read as 0%
        local zoneR = (hasHole and not patchStr) and 0.0 or condR

        -- Condition fill color
        local condCol = ZeD.Atoms.statusColor(zoneR)   -- (the status bars' rule, punch list 143)

        -- Condition fill segments (main + optional patch bonus)
        local fillSegs = {
            {ratio = zoneR, color = {r=condCol.r, g=condCol.g, b=condCol.b, a=0.55}}
        }
        if patchStr then
            local bonus
            if     patchStr:find("Leather") then bonus = ZeD.colorAlpha(T.matLeather, 0.35)
            elseif patchStr:find("Denim")   then bonus = ZeD.colorAlpha(T.matDenim, 0.35)
            else                                 bonus = ZeD.colorAlpha(T.matFabric, 0.12)
            end
            table.insert(fillSegs, {ratio = math.min(0.15, 1 - zoneR), color = bonus})
        end

        -- Flag (TORN / patch material name / WORN)
        local flagText, flagColorKey
        if hasHole and not patchStr then
            flagText = "TORN";  flagColorKey = "danger"
        elseif patchStr then
            local mat = patchStr:match("%.(.+)") or patchStr
            if     mat:find("Leather") then mat = "Leather"
            elseif mat:find("Denim")   then mat = "Denim"
            elseif mat:find("Sheets") or mat:find("Ripped") then mat = "Fabric"
            end
            flagText = mat;  flagColorKey = "textSec"
        elseif condR < 0.6 then
            flagText = "WORN";  flagColorKey = "warning"
        end

        -- Condition dock action icon key
        local condIconKey
        if hasHole and not patchStr then
            condIconKey = "fashion-004-needle"  -- needs repair
        elseif patchStr then
            condIconKey = "sewing--pliers"      -- can remove patch
        end

        table.insert(zones, {
            name         = name,
            part         = part,         -- BloodBodyPartType ref for dispatch
            zoneR        = zoneR,
            fillSegs     = fillSegs,
            flagText     = flagText,
            flagColorKey = flagColorKey,
            condIconKey  = condIconKey,
            bloodPct     = bloodPct,
            hasDirt      = hasDirt,
            wetPct       = wetPct,
        })
    end
    return zones
end

-- ---------------------------------------------------------------------------
-- ITEM-LEVEL SOIL: dirt + wet aren't per-zone in vanilla (only blood is). They
-- get a single right-aligned row ABOVE the per-zone list in the detail zone.
-- Hoisted above _calcBodyH and render so both can resolve the upvalues.
-- ---------------------------------------------------------------------------
local function buildItemSoilCfg(item)
    local hasDirt = safeGet(item, "hasDirt") and true or false
    local wetRaw  = safeGet(item, "getWetness") or 0
    local wetPct  = (wetRaw > 15) and math.floor(wetRaw) or nil  -- 15% threshold matches formatClothing wet rule
    if not hasDirt and not wetPct then return nil end
    return { dirt = hasDirt, wet = wetPct }
end

local function drawItemSoilRow(panel, x, y, w, soil)
    local T  = ZeD.T
    local M  = ZeD.Molecules
    local sp = T.sp
    local btnSz = T.iconSm + T.px(4)
    local rx = x + w   -- right cursor, grows leftward

    -- the item's soil as tags, right-aligned: the word (sentence case) after a
    -- square mark in the soil's color (no tinted fills, no colored words), each
    -- measured as drawTag draws it, so the last ends at the row's right edge
    local tagW = function(lbl)
        return ZeD.Atoms.tagW(lbl, true)
    end
    local ty = y + math.floor((btnSz - T.px(16)) / 2)
    if soil.wet then
        local lbl = soil.wet .. "%"
        rx = rx - tagW(lbl)
        M.drawTag(panel, rx, ty, lbl, T.soiledWet or T.info)
        rx = rx - sp.xs
    end
    if soil.dirt then
        local lbl = ZeD.tr("Tooltip_clothing_dirty")
        rx = rx - tagW(lbl)
        M.drawTag(panel, rx, ty, lbl, T.soiledDirt or T.warning)
    end
    return btnSz
end

function ZeD_ItemCard:new(x, y, width, height, mode, playerNum)
    local o = ISPanel:new(x, y, width, height)
    setmetatable(o, self); self.__index = self
    o.backgroundColor = {r=0, g=0, b=0, a=0}
    o.borderColor = {r=0, g=0, b=0, a=0}
    o.item      = nil
    o.mode      = mode or "drawer"
    o.playerNum = playerNum or 0
    o.pad = ZeD.T.sp.sm; o.colGap = ZeD.T.sp.sm; o.iconSz = ZeD.T.cardIconSz
    -- (split view: a card of player 2 to 4 draws in that player's own theme also where it stands outside their
    -- window, PlayerTheme.lua; inside the window it already does)
    if ZeD.Theme and ZeD.Theme.adopt then ZeD.Theme.adopt(o) end
    -- Action strip state: toggle buttons (left) + verb buttons (right)
    o.toggleHover  = nil;  o.toggleWasDown  = false;  o.toggleRects = {}
    o.verbHover    = nil;  o.verbWasDown    = false;  o.verbRects   = {}
    o._verbDefs    = {}
    -- Fold state (per-disclosure-key toggles, persisted via modData)
    o._foldStates    = {}        -- {clothing_zones=bool, food_nutrition=bool, food_ingredients=bool}
    o._foldHitRects  = {}        -- rebuilt each frame: {x,y,w,h,key}
    o._headH         = 0         -- cached sticky head height
    o._zoneDockRects = {}        -- zone dock button hit rects (clothing disclosure)
    o._foldWasDown   = false     -- mouse-was-down for fold toggle click-on-release
    o._zoneDockWasDown = false   -- mouse-was-down for zone dock click-on-release
    o._nameY         = 0         -- cached from render for prerender positioning
    -- Scroll state (drawer mode — content can exceed available height)
    o._scrollPixels  = 0
    o._contentH      = 0         -- full content height from calcHeight()
    o._sb            = nil       -- ZeD_ScrollbarState, created in initialise
    return o
end

function ZeD_ItemCard:initialise()
    ISPanel.initialise(self)

    self:_loadFoldStates()

    -- Scrollbar (both modes — content can exceed available height)
    local sb = ZeD_ScrollbarState:new()
    sb.visible = false
    sb.reserveBottom = 0
    local cardRef = self
    sb.onScroll = function(pos)
        local maxScroll = math.max(0, (cardRef._contentH or 0) - cardRef:viewH())
        cardRef._scrollPixels = math.floor(pos * maxScroll)
    end
    self._sb = sb
end

--- The height the body scrolls in: under the sticky head and above the care
--- verbs' band at the foot. (The scroll's end once left the band out, so the
--- last rows of an opened "Used to make" stayed behind the band.)
function ZeD_ItemCard:viewH()
    return self:getHeight() - (self._headH or 0) - (self._verbStripResvH or 0)
end

-- Called when a structural dock button is clicked: opens the part's tailoring
-- list, else queues the one-press timed action for this player + zone.
function ZeD_ItemCard:_onZonePress(zoneIdx, zone, rect)
    if not self.item or not zone or not zone.dock then return end
    local player = getSpecificPlayer(self.playerNum)
    if not player then return end
    local item = self.item

    -- Determine which part this zone corresponds to
    local parts = safeGet(item, "getCoveredParts")
    if not parts or zoneIdx > parts:size() then return end
    local part = parts:get(zoneIdx - 1)  -- Java 0-indexed

    -- The dock opens vanilla's own tailoring choices for the part (which
    -- fabric, patch every hole, remove one patch or all), in the ZeD list
    -- under the dock (ZeD.Garment.tailorMenu, Overrides/Garment.lua). The
    -- one-press repair below stays as the fallback.
    if ZeD.Garment and ZeD.Garment.tailorMenu then
        local x = rect and rect.x or (self:getAbsoluteX() + math.floor(self:getWidth() / 2))
        local y = rect and (rect.y + rect.h) or self:getAbsoluteY()
        local ok, err = pcall(ZeD.Garment.tailorMenu, player, item, part, x, y)
        if ok then return end
        print("[ZeD] ItemCard: tailoring list failed, one-press repair: " .. tostring(err))
    end

    local visual   = safeGet(item, "getVisual")
    local holeCount = 0
    if visual then
        local ok, hc = pcall(function() return visual:getHole(part) end)
        if ok and hc then holeCount = hc end
    end
    local hasHole  = holeCount > 0
    local patchObj = safeGet(item, "getPatchType", part)

    if hasHole and not patchObj then
        -- Repair hole — find materials via shared helper
        local needle, thread, fabric = findClothingMaterials(player)
        if needle then
            -- vanilla's repairClothing brings the materials and garment out of bags first (beast W2)
            ISInventoryPaneContextMenu.repairClothing(player, item, part, fabric, thread, needle)
        end
    elseif patchObj then
        -- Remove patch — needs needle only
        local inv    = player:getInventory()
        local needle = inv:getFirstTagRecurse(ItemTag.SEWING_NEEDLE)
                    or inv:getItemFromType("Needle", true, true)
        if needle then
            -- (the game's own, which brings the needle and the garment out of bags first; Dec 22 2026, c10-B9)
            ISInventoryPaneContextMenu.removePatch(player, item, part, needle)
        end
    end
end
function ZeD_ItemCard:setItem(item)
    -- a berry or mushroom gets the name the game's list gives it before the card shows it (ZeD_HerbalName.lua;
    -- QA K3, Nov 25 2026)
    if item and ZeD.herbalName then pcall(ZeD.herbalName, item, getSpecificPlayer(self.playerNum or 0)) end
    self.item = item
    self._model = nil   -- the card's model (ItemCardOrganism.lua) is built again for it
    self:_loadFoldStates()
    -- Reset scroll on item change
    self._scrollPixels = 0
    if self._sb then self._sb:setScrollPos(0) end
    -- Cancel any in-progress rename when item swaps under us
    self:_cancelRename()
end

-- ---------------------------------------------------------------------------
-- RENAME - click the name row to open the rename prompt
-- ---------------------------------------------------------------------------

-- The name row opens the same prompt the item menu and the controller use
-- (ZeD.ItemMenu.rename: vanilla's text box, with its length check). The
-- card's own inline text field can't take typing, so the card never starts
-- one; _commitRename and _cancelRename below are what is left of it.
function ZeD_ItemCard:_startRename()
    if not self.item then return end
    local ren = ZeD.ItemMenu and ZeD.ItemMenu.rename
    if ren then ren(self.item, self.playerNum or 0, self) end
end

function ZeD_ItemCard:_commitRename(text)
    if not self.item then self:_cancelRename(); return end
    text = text and tostring(text):match("^%s*(.-)%s*$") or ""
    local ok, cur = pcall(self.item.getName, self.item)
    -- Nothing typed, or the same name back: leave the item alone (no
    -- custom-name flag for an item nobody renamed).
    if text ~= "" and not (ok and cur == text) then
        if self.item.setName then pcall(self.item.setName, self.item, text) end
        if self.item.setCustomName then pcall(self.item.setCustomName, self.item, true) end
    end
    self:_cancelRename()
end

function ZeD_ItemCard:_cancelRename()
    self._renaming = false
    if self._renameInput then
        self._renameInput.focused = false
        self._renameInput:setVisible(false)
    end
end

-- ---------------------------------------------------------------------------
-- PROGRESS BAND CANCEL DISPATCH
-- Stops the active TimedAction for self.item via the action ref carried in
-- the ItemActionManager descriptor. ISBaseTimedAction.forceStop is the
-- canonical cancellation method; falls back to clearing the player's
-- entire queue if the action ref is missing or forceStop unavailable.
-- ---------------------------------------------------------------------------
function ZeD_ItemCard:_dispatchProgressCancel()
    if not self.item then return end
    local mgr = ZeD.ItemActionManager
    if not mgr then return end
    local active = mgr.getActiveAction(self.item)
    if not active then return end
    -- the cooking band has no action to stop (its X is hidden); never wipe the queue for it (beast W4)
    if active.kind == "cooking" then return end
    local action = active._action
    if action and action.forceStop then
        pcall(action.forceStop, action)
    elseif action and action.stop then
        pcall(action.stop, action)
    else
        -- Fallback: stop what the player is doing, the way vanilla's own cancel does.
        -- ISTimedActionQueue.clear stops the running action (StopAllActionQueue) and then
        -- clears the queue; clearQueue alone left the running action going. (beast W4)
        local p = getSpecificPlayer(self.playerNum or 0)
        if p and ISTimedActionQueue and ISTimedActionQueue.clear then
            pcall(ISTimedActionQueue.clear, p)
        end
    end
    -- Clear the manager's active state so the Band stops rendering even
    -- if the action's stop hook didn't fire (defensive)
    if mgr.notify then pcall(mgr.notify, self.item, "cancel") end
end

-- ---------------------------------------------------------------------------
-- HEADER VERB DISPATCH
-- Maps a back-bar verb id to the matching vanilla ISInventoryPaneContextMenu
-- handler. After a verb lands and the item's state changes (equip → the
-- item is now worn), the verb cluster follows on the next render through
-- _effectiveContext below.
-- ---------------------------------------------------------------------------
function ZeD_ItemCard:_dispatchHeaderVerb(label)
    local item = self.item
    if not item then return end
    local playerNum = self.playerNum or 0
    local player    = getSpecificPlayer(playerNum)
    if not player then return end
    -- A sleeping character takes no clicks (vanilla's inventory refuses them)
    if player.isAsleep and player:isAsleep() then return end
    -- A card whose item is gone must not send actions into a nil container
    if not item:getContainer() then return end

    -- Vanilla helpers expect an array of items (they run getActualItems on it
    -- to unpack stacks). Every CM name below is verified against vanilla's
    -- own Lua (B42 stable). Plausible-looking names (onWear, onEquipPrimary,
    -- onEquipWeapon, OnReadBook, OnRead) do not exist there, and behind the
    -- `if CM.x then` guards a wrong name turns EQUIP or READ into a silent
    -- no-op - so verify, never guess.
    local items = {item}
    local CM = ISInventoryPaneContextMenu

    if label == "EQUIP" then
        if instanceof(item, "Clothing") then
            -- Wear: onWearItems handles hat/full-hat swaps and body-location
            -- de-duplication the same way the vanilla context menu does.
            if CM.onWearItems then CM.onWearItems(items, playerNum) end
        else
            -- Weapons and hand-held items. Two-handed weapons go to both
            -- hands (OnTwoHandsEquip) so the player gets no one-hand penalty;
            -- everything else goes primary. Both helpers extinguish a lit
            -- candle/lantern already in hand before swapping.
            local twoH = false
            if item.isTwoHandWeapon then
                local ok, v = pcall(item.isTwoHandWeapon, item)
                twoH = ok and v or false
            end
            if twoH and CM.OnTwoHandsEquip then
                CM.OnTwoHandsEquip(items, playerNum)
            elseif CM.OnPrimaryWeapon then
                CM.OnPrimaryWeapon(items, playerNum)
            elseif CM.equipWeapon then
                CM.equipWeapon(item, true, twoH, playerNum)
            end
        end
    elseif label == "UNEQUIP" then
        -- unequipItem extinguishes lit light sources first; fall back to the
        -- raw timed action if a future patch renames it.
        if CM.unequipItem then
            CM.unequipItem(item, playerNum)
        else
            ISTimedActionQueue.add(ISUnequipAction:new(player, item, 50))
        end
    elseif label == "DROP" then
        -- seated with the window shut, nothing goes out to the ground, as vanilla greys its Drop (QA B6-9)
        if CM.onDropItems and not ZeD.InventoryRenderer.carWindowShut(player) then CM.onDropItems(items, playerNum) end
    elseif label == "TAKE" then
        -- (Nov 14 2026, punch list 227: the button reads Grab, the game's word, and is the same move as X on a World
        -- window row: ContainerControls.grabItems walks over, a heavy thing alone goes in the hands, the floor's
        -- things go by ZeD_WorldWindow.transferFromFloor, all into your inventory)
        local CT = ZeD.ContainerControls
        if CT and CT.grabItems then
            CT.grabItems(player, items, CT.takeDest and CT.takeDest(player) or player:getInventory())   -- (the bag on show)
            if ZeD.SmartAttach then ZeD.SmartAttach.after(player, items) end   -- (smart attach, the director, Nov 24 2026)
        elseif CM.onGrabItems then
            CM.onGrabItems(items, playerNum)
        end
    elseif label == "EAT" then
        -- stuffed: nothing, as the game's grayed Eat; else the quick wheel's eat, which runs the opening
        -- recipe first (a sealed can is opened, then eaten), as the game's Open and eat does (QA K1-2)
        if ZeD.ItemCard.eatOff and ZeD.ItemCard.eatOff(item, player) then return end
        local Q = ZeD.QuickWheel
        if Q and Q.eat then
            Q.eat(player, item)
        elseif CM.eatItem then
            CM.eatItem(item, 1, playerNum)
        end
    elseif label == "READ" then
        if instanceof(item, "Literature") then
            -- onLiteratureItems applies the illiterate / skill-level / tag
            -- guards, then calls readItem (transfer if needed + ISReadABook).
            if CM.onLiteratureItems then
                CM.onLiteratureItems(items, playerNum)
            elseif CM.readItem then
                CM.readItem(item, playerNum)
            end
        end
    elseif label == "BANDAGE" then
        -- (KISS #29) this bandage on the worst wound that has none (the K1-1 care order), the game's own timed action
        ZeD.ItemCard.bandageWorst(player, item)
    elseif label == "USE" then
        -- Drainable / generic — fall through to contextual double-click
        local stub = {player = playerNum}
        if ISInventoryPane and ISInventoryPane.doContextualDblClick then
            ISInventoryPane.doContextualDblClick(stub, item)
        end
    -- the verbs vanilla keeps in the context menu only
    elseif label == "DRINK" then
        -- only where the game offers Drink (ZeD.ItemCard.canDrink), and as its double-click drinks: water
        -- by thirst, another beverage whole (ZeD_QuickWheel's drink) (QA K1-2)
        local IC = ZeD.ItemCard
        if IC.canDrink then
            local ok, off = IC.canDrink(item, player)
            if not ok or off then return end
        end
        local Q = ZeD.QuickWheel
        if Q and Q.drink then
            Q.drink(player, item)
        elseif CM.onDrinkFluid then
            CM.onDrinkFluid(item, 1, player, nil, item)
        end
    elseif label == "WEAR" then
        if CM.onWearItems then CM.onWearItems(items, playerNum) end
    elseif label == "OFF HAND" then
        if CM.OnSecondWeapon then CM.OnSecondWeapon(items, playerNum) end
    elseif label == "TWO HANDS" then
        -- the game's Equip in Both Hands (the director's call 8, Nov 25 2026)
        if CM.OnTwoHandsEquip then CM.OnTwoHandsEquip(items, playerNum) end
    elseif label == "MORE" then
        -- the item's whole context menu (ZeD's look, the player's choice of
        -- strip or list), opened under the MORE button
        local x, y = getMouseX(), getMouseY()
        local hv, rects = self._lastHeaderVerbs, self._backBarRects
        for i, v in ipairs(hv or {}) do
            local r = rects and rects.verbs and rects.verbs[i]
            if v.isMore and r then x, y = self:getAbsoluteX() + r.x, self:getAbsoluteY() + r.y + r.h end
        end
        local inv = player:getInventory()
        local mine = inv and item.getContainer and item:getContainer() and inv:containsRecursive(item) or false
        -- (Nov 14 2026, punch list 227: with rows marked and this card up for one of them, the menu is for every
        -- marked row, as A again on the row opens it)
        CM.createMenu(playerNum, mine, self:_markedWith(item) or items, x, y)
    end
end

-- The rows marked in either of this player's windows, when item is one of them and not the only one; else nil
-- (the card's More then takes them all; punch list 227)
function ZeD_ItemCard:_markedWith(item)
    local IR = ZeD.InventoryRenderer
    if not (IR and IR.padMarkedAll and item) then return nil end
    local pn = self.playerNum or 0
    for _, W in ipairs({ ZeD_CharacterWindow, ZeD_WorldWindow }) do
        local w = W and W.getWindow and W.getWindow(pn)
        local all = w and IR.padMarkedAll(w._mainContent)
        if all and IR.padMarkCount(w) > 1 then   -- (rows, not things: a closed stack is one)
            for _, it in ipairs(all) do if it == item then return all end end
        end
    end
    return nil
end

-- ---------------------------------------------------------------------------
-- LIVE SOURCE CONTEXT
-- The window stamps self.sourceContext once, at selection time. After a verb
-- fires (EQUIP → item now worn; TAKE → item now in the backpack) that stamp
-- is stale and the cluster would keep offering the verb just used, so the
-- context is re-derived from the item's actual state each render. The stored
-- stamp is only the fallback for items whose state can't be read (world
-- items with no container, nil item).
-- ---------------------------------------------------------------------------
function ZeD_ItemCard:_effectiveContext()
    local ctx  = self.sourceContext or "inventory"
    local item = self.item
    if not item then return ctx end
    local player = getSpecificPlayer(self.playerNum or 0)
    if not player then return ctx end

    -- Worn or held wins regardless of which container the item lives in.
    if item.isEquipped then
        local ok, eq = pcall(item.isEquipped, item)
        if ok and eq then return "equipped" end
    end

    local okC, cnt = pcall(function() return item:getContainer() end)
    if not okC or not cnt then return ctx end

    -- Java object identity survives the Kahlua bridge; vanilla relies on the
    -- same comparison (item:getContainer() ~= playerObj:getInventory()).
    if cnt == player:getInventory() then return "inventory" end
    -- (Nov 14 2026, punch list 227: a bag you carry is your inventory too; Grab shows only for the world's containers)
    -- (the walk through every bag is kept 250 ms for this item in this container, not walked every frame:
    -- punch 292)
    local kept = self._carriedKept
    local carried
    if kept and kept.item == item and kept.cnt == cnt and ZeD.Refresh and not ZeD.Refresh.due(self, "_carriedAt", 250) then
        carried = kept.v
    else
        local okR, r = pcall(function() return player:getInventory():containsRecursive(item) end)
        carried = (okR and r) and true or false
        if not kept then kept = {}; self._carriedKept = kept end
        kept.item, kept.cnt, kept.v = item, cnt, carried
    end
    if carried then return "inventory" end

    local okT, t = pcall(function() return cnt:getType() end)
    if okT and t == "floor" then return "ground" end
    return "container"
end

-- ---------------------------------------------------------------------------
-- FOLD STATE: the disclosure toggles, persisted per disclosure key in player
-- modData - one setting for all items, not one per item.
-- ---------------------------------------------------------------------------
function ZeD_ItemCard:_loadFoldStates()
    local player = getSpecificPlayer(self.playerNum)
    if not player then self._foldStates = {}; return end
    local md = player:getModData()
    -- Detail zones default OPEN on first encounter — the drawer card IS the
    -- inspector (there is no separate inspect window). Once the user toggles,
    -- their preference persists via modData.
    local function foldDefault(key, def)
        local v = md["ZeD_fold_" .. key]
        if v == nil then return def end
        return v
    end
    self._foldStates = {
        clothing_zones     = foldDefault("clothing_zones",   true),
        -- (a garment whose zones all read its own figure starts shut: ItemCardOrganism, QA's visual noise audit 34)
        clothing_zones_uniform = foldDefault("clothing_zones_uniform", false),
        food_nutrition     = foldDefault("food_nutrition",   true),
        food_ingredients   = foldDefault("food_ingredients", false),
        facts_defense      = foldDefault("facts_defense",    true),   -- (missing here: the first click did nothing; c10-B4)
    }
end

function ZeD_ItemCard:_toggleFold(key)
    local newVal = not self._foldStates[key]
    self._foldStates[key] = newVal
    self._model = nil   -- the card's model is built again on the next frame
    local player = getSpecificPlayer(self.playerNum)
    if player then
        player:getModData()["ZeD_fold_" .. key] = newVal
    end
    -- Clamp scroll if body shrank. A drawer card (every card the windows make)
    -- measures its body as renderBody draws it (_contentH, the view under the
    -- head and above the care verbs' band, as prerender clamps it); the old
    -- layout's _calcBodyH is shorter and cut the scroll back on every fold.
    -- renderBody stamps the new height next frame and
    -- prerender clamps to it.
    local bodyH, viewH
    if self.mode == "drawer" then
        bodyH = self._contentH or 0
        viewH = self:getHeight() - (self._headH or 0) - (self._verbStripResvH or 0)
    else
        bodyH = self:_calcBodyH()
        viewH = self:getHeight() - self._headH
    end
    local maxScroll = math.max(0, bodyH - viewH)
    if self._scrollPixels > maxScroll then
        self._scrollPixels = maxScroll
        if self._sb then self._sb:setScrollPos(maxScroll > 0 and (self._scrollPixels / maxScroll) or 0) end
    end
end

-- ---------------------------------------------------------------------------
-- PRIMARY BAR: the single most-important bar for the sticky head
-- ---------------------------------------------------------------------------
function ZeD_ItemCard:_getPrimaryBar(item)
    local bars = getBarsForItem(item)
    if #bars > 0 then return bars[1] end
    return nil
end

-- ---------------------------------------------------------------------------
-- HEIGHT CALCULATIONS: sticky head + scrollable body. These sum the old
-- card layout: prerender uses them only outside drawer mode (every card is
-- made in drawer mode), and _toggleFold still clamps scroll with them.
-- ---------------------------------------------------------------------------
function ZeD_ItemCard:_calcHeadH()
    if not self.item then return 0 end
    local T        = ZeD.T
    local sp       = T.sp
    local statRowH = getStatRowH()
    local headH    = ZeD.TM:getFontHeight(T.fontF4)
    local btnSz    = T.iconSm + T.px(4)
    local sbW      = (self._sb and self._sb.visible) and self._sb.width or 0
    local innerW   = math.max(T.px(80), self:getWidth() - self.pad * 2 - sbW)

    -- Row 1: icon + name side by side
    local nameGap  = sp.sm  -- gap between icon and name
    local nameMaxW = innerW - self.iconSz - nameGap
    local displayName = safeGet(self.item, "getDisplayName") or "???"
    local nameLines   = wrapText(displayName, T.fontF4, nameMaxW)
    local nameH = headH * #nameLines
    local row1H = math.max(self.iconSz, nameH)

    -- Row 2: primary bar — label+% on line 1, fill bar on line 2
    local primaryBar = self:_getPrimaryBar(self.item)
    local row2H = primaryBar and (statRowH + sp.cardAfterBody + T.fillBarH) or 0

    -- Row 3: action strip
    local row3H = sp.sm + btnSz + sp.sm

    return self.pad + row1H + sp.cardAfterHead + row2H + sp.cardAfterBody + row3H + T.px(1)  -- +1 for bottom border
end

function ZeD_ItemCard:_calcBodyH()
    if not self.item then return 0 end
    local T        = ZeD.T
    local sp       = T.sp
    local statRowH = getStatRowH()
    local bodyH    = ZeD.TM:getFontHeight(T.fontF2)
    local secH     = ZeD.TM:getFontHeight(T.fontF1)
    local headH    = ZeD.TM:getFontHeight(T.fontF4)
    local btnSz    = T.iconSm + T.px(4)
    local grooveH  = T.px(2)
    local item     = self.item
    local cat      = getItemCategory(item)

    local h = sp.cardAfterHead  -- after sticky head border

    -- Badges
    local alerts = getStatusAlerts(item)
    if #alerts > 0 then
        local badgeH = ZeD.TM:getFontHeight(T.fontF3) + sp.badgePadY * 2
        h = h + badgeH + T.px(6)
    end

    -- Stats
    local stats = getStatsForItem(item)
    h = h + statRowH * #stats

    -- Category + Weight (labels)
    h = h + statRowH * 2  -- category + weight

    -- Divider
    h = h + sp.cardAfterBody + T.px(1) + sp.cardAfterHead  -- after body, 1px divider, after heading

    -- Secondary bars (all bars except primary which is in head)
    -- Two-line layout: label+% row, then fill bar row
    local allBars = getBarsForItem(item)
    if #allBars > 1 then
        for i = 2, #allBars do
            h = h + statRowH + sp.cardAfterBody + T.fillBarH
            if i < #allBars then h = h + sp.cardAfterLabel end
        end
        h = h + sp.cardAfterBody
    end

    -- Disclosures
    if cat == "Clothing" then
        h = h + T.rowH  -- section header
        if self._foldStates.clothing_zones then
            -- Item-level soil row (dirt + wet) sits above the per-zone list.
            if buildItemSoilCfg(item) then h = h + btnSz end
            local zones = getClothingZones(item)
            local topRowH = math.max(bodyH + T.px(4), T.fillBarH + T.px(4), btnSz)
            for i, zone in ipairs(zones) do
                if i > 1 then h = h + grooveH end
                h = h + topRowH
                -- Bottom line (dock/soiled) if present — per-zone soiled = blood only
                local hasSoiled = zone.bloodPct and zone.bloodPct > 0
                local hasDock = zone.condIconKey or zone.flagText
                if hasDock or hasSoiled then h = h + btnSz end
            end
        end
    elseif cat == "Food" then
        local nutrition   = getNutritionForItem(item, self.playerNum)
        local ingredients = getIngredientsForItem(item)

        -- Nutrition disclosure
        if #nutrition > 0 then
            h = h + T.rowH  -- section header
            if self._foldStates.food_nutrition then
                local thickRule = T.line(2); local thinRule = T.hair   -- as drawFactsRuleThick / Thin draw them
                h = h + sp.cardBeforeHead + headH + sp.cardAfterHead + thickRule + sp.cardAfterHead
                for i = 1, #nutrition do
                    h = h + statRowH
                    if i < #nutrition and not nutrition[i+1].sub then
                        h = h + thinRule + sp.cardAfterBody
                    end
                end
                h = h + sp.cardAfterBody
            end
        end

        -- Ingredients disclosure
        if #ingredients > 0 then
            h = h + T.rowH  -- section header
            if self._foldStates.food_ingredients then
                local ingrLineH = secH + T.px(2)
                local labelStr  = "INGREDIENTS: "
                local names = {}
                for _, ing in ipairs(ingredients) do names[#names + 1] = ing.name end
                local fullStr   = labelStr .. table.concat(names, ", ")
                local innerEstW = self:getWidth() - self.pad * 4
                if innerEstW < T.px(50) then innerEstW = T.px(200) end
                local fullW     = ZeD.TM:MeasureStringX(T.fontF1, fullStr)
                local lineCount = math.max(1, math.ceil(fullW / innerEstW))
                h = h + sp.cardAfterHead + ingrLineH * lineCount + sp.cardAfterLabel + statRowH
            end
        end
    end

    h = h + self.pad + T.line(T.borderW)  -- bottom padding (borderW is design units: that many hairlines)
    return h
end

-- ---------------------------------------------------------------------------
-- THE POINTER: action strip interaction (toggle buttons + verb buttons, both modes)
-- These controls poll the raw mouse. The engine runs update() only every
-- 100 ms (42.22), so a click can fall between two updates and land on
-- nothing: they are polled at the end of every frame drawn (render),
-- against the rects that frame stamped.
-- ---------------------------------------------------------------------------
function ZeD_ItemCard:update()
    ISPanel.update(self)
end

-- (punch 292: a tap shorter than one drawn frame still counts as a press: InputModeDetector latches it every
-- game frame. Performance mode draws the interface only 20 or 30 times a second.)
local function leftDown(owner, key)
    local D = ZeD.Input and ZeD.Input.Detector
    if D and D.leftDown then return D.leftDown(owner, key) end
    return isMouseButtonDown(0)
end

-- Does the pointer reach this window? (ZeD_Window:pointerOn: no window, prompt or menu stands there; a see-through layer
-- over the whole screen, which lets a click through, is passed over. Dec 22 2026, c10-B3)
local function pointerReaches(win) return not (win and win.pointerOn) or win:pointerOn() end

function ZeD_ItemCard:_pointer()
    if not self.item then return end

    -- A press is the card's only when it began on the card with nothing over it: a window, a prompt or a menu that
    -- stands there takes it (the engine's own picking, as the window's close box asks), and so does the list a drag
    -- began in. Without this a click on a window over the card's Eat ate the food. (Dec 22 2026, c10-B3)
    do
        local win  = ZeD.Atoms.windowOf(self)
        local held = leftDown(self, "_tapSeen")
        local lx, ly = getMouseX() - self:getAbsoluteX(), getMouseY() - self:getAbsoluteY()
        local on = lx >= 0 and ly >= 0 and lx < self:getWidth() and ly < self:getHeight()
            and not (ZeD.PausedLook and ZeD.PausedLook.on() == true)   -- (look only: its glass is the window's own child. QA's cards-5)
            and pointerReaches(win)
        if held and self._ptrDown == false then self._ptrOwn = on end
        if not held then self._ptrDown = false elseif self._ptrDown == false then self._ptrDown = true end
        if not on or (held and not self._ptrOwn) then
            self._backWasDown, self._nameWasDown, self._cancelWasDown, self._headerVerbWasDown = false, false, false, false
            self.toggleWasDown, self.verbWasDown, self._moreWasDown, self._foldWasDown = false, false, false, false
            self._zoneDockWasDown, self._makeWasDown, self._watchWasDown, self._markWasDown = false, false, false, nil
            self.toggleHover, self.verbHover = nil, nil
            -- (a tap on what stood over the card is not read later as one on the card; the notes are kept and
            -- emptied, not made anew on every frame)
            local a, b, c = self._tapSeenA, self._tapSeenB, self._tapSeen
            if a then a.at = nil end
            if b then b.at = nil end
            if c and not on then c.at = nil end
            local sb = self._sb
            if sb and sb.visible then
                if sb.dragging then sb:handleMouseMove(ly - sb.y)
                else sb.upHover, sb.downHover, sb.thumbHover = false, false, false end
            end
            return
        end
    end

    -- Back-bar click dispatch. _backBarRects is stamped by renderBody each
    -- frame: .back = the back key's rect (the card's X), .verbs[i] matches
    -- headerVerbs[i] (the cluster is right-aligned: the last entry, MORE,
    -- sits at the right edge; the primary leftmost of the cluster). Verb
    -- labels come from ZeD.ItemCard.headerVerbsForContext.
    do
        local mxAbs   = getMouseX()
        local myAbs   = getMouseY()
        local downAbs = leftDown(self, "_tapSeenA")
        local ax, ay  = self:getAbsoluteX(), self:getAbsoluteY()
        local rects   = self._backBarRects

        local function inAbsRect(r)
            local rx = r.x + ax
            local ry = r.y + ay
            return mxAbs >= rx and mxAbs < rx + r.w
               and myAbs >= ry and myAbs < ry + r.h
        end

        -- The back key (the card's X) → onBackClick, installed by the host surface
        if rects and rects.back then
            local inBack = inAbsRect(rects.back)
            if self._backWasDown and not downAbs and inBack and self.onBackClick then
                self:onBackClick()
            end
            self._backWasDown = downAbs and inBack or false
        end

        -- Name row click -> the rename prompt
        if self._nameRowRect then
            local nr = self._nameRowRect
            local rx, ry = nr.x + ax, nr.y + ay
            local inName = mxAbs >= rx and mxAbs < rx + nr.w
                       and myAbs >= ry and myAbs < ry + nr.h
            if self._nameWasDown and not downAbs and inName then
                self:_startRename()
            end
            self._nameWasDown = downAbs and inName or false
        end

        -- Progress Band cancel button → forceStop the active action
        if self._cancelRect then
            local cr = self._cancelRect
            local inCancel = mxAbs >= cr.x and mxAbs < cr.x + cr.w
                         and myAbs >= cr.y and myAbs < cr.y + cr.h
            if self._cancelWasDown and not downAbs and inCancel then
                self:_dispatchProgressCancel()
            end
            self._cancelWasDown = downAbs and inCancel or false
        end

        -- Header verbs → vanilla PZ contextual actions keyed by label
        if rects and rects.verbs and self.item then
            local hover = nil
            for i, vr in ipairs(rects.verbs) do
                if inAbsRect(vr) then hover = i; break end
            end
            if self._headerVerbWasDown and not downAbs and hover then
                local hv = self._lastHeaderVerbs and self._lastHeaderVerbs[hover]
                local label = hv and (hv.id or hv.label)
                if label then self:_dispatchHeaderVerb(label) end
            end
            self._headerVerbWasDown = downAbs and (hover ~= nil) or false
        end
    end

    -- Toggle button interaction
    self.toggleHover, self.toggleWasDown = ZeD.Molecules.updateActionStrip(
        self.toggleRects, ZeD.ActionStrip.TOGGLE_DEFS,
        self.item, self.toggleHover, self.toggleWasDown, self.playerNum
    )

    -- Verb button interaction
    local mx   = getMouseX()
    local my   = getMouseY()
    local down = leftDown(self, "_tapSeenB")
    local newVerbHover = nil
    for i, rect in ipairs(self.verbRects) do
        if mx >= rect.x and mx < rect.x + rect.w and my >= rect.y and my < rect.y + rect.h then
            newVerbHover = i
            break
        end
    end
    -- Click on release — dispatch verb action via VERB_DISPATCH table
    if self.verbWasDown and not down and newVerbHover then
        local def = self._verbDefs[newVerbHover]
        if def and def.active then
            local handler = VERB_DISPATCH[def.key]
            if handler then handler(self, def) end
        end
    end
    self.verbHover    = newVerbHover
    self.verbWasDown  = down and (newVerbHover ~= nil)

    -- An add-on's mark on the strip (ZeD.ItemCard.addMark): released on it, its activate
    if self._markRects then
        local wd = self._markWasDown
        if not wd then wd = {}; self._markWasDown = wd end
        for id, r in pairs(self._markRects) do
            local inM = r and mx >= r.x and mx < r.x + r.w and my >= r.y and my < r.y + r.h or false
            if wd[id] and not down and inM then ZeD.ItemCard.activateMark(self, id, false) end
            wd[id] = down and inM
        end
    end

    -- Fold toggle click detection (disclosure headers in scrollable body)
    local bodyTop = self:getAbsoluteY() + self._headH
    local bodyBot = self:getAbsoluteY() + self:getHeight() - (self._verbStripResvH or 0)

    -- The folded row (opens / folds) and, while open, its greyed care verbs
    -- (a press: the character says what the verb needs). Absolute rects.
    do
        local hitMore = nil
        local mr = self._moreRowRect
        if mr and my >= bodyTop and my < bodyBot and mx >= mr.x and mx < mr.x + mr.w and my >= mr.y and my < mr.y + mr.h then
            hitMore = 0
        end
        for i, r in ipairs(self._moreVerbRects or {}) do
            if my >= bodyTop and my < bodyBot and mx >= r.x and mx < r.x + r.w and my >= r.y and my < r.y + r.h then hitMore = i end
        end
        if self._moreWasDown and not down and hitMore ~= nil then
            if hitMore == 0 then
                self:_toggleMoreRow()
            else
                local hv = self._moreVerbs and self._moreVerbs[hitMore]
                local handler = hv and VERB_DISPATCH[hv.key]
                if handler then handler(self, hv) end
            end
        end
        self._moreWasDown = down and (hitMore ~= nil)
    end
    local overFold, overDock = false, false   -- (a press armed on a heading or a dock, not anywhere on the card)
    for _, rect in ipairs(self._foldHitRects) do
        local absRectY = rect.y
        -- Only clickable if visible in viewport
        if absRectY + rect.h > bodyTop and absRectY < bodyBot then
            local inRect = mx >= rect.x and mx < rect.x + rect.w
                       and my >= absRectY and my < absRectY + rect.h
            if inRect then overFold = true end
            if self._foldWasDown and not down and inRect then
                self:_toggleFold(rect.key)
            end
        end
    end
    self._foldWasDown = down and overFold

    -- Zone dock click detection (clothing disclosure: the repair / remove-patch docks)
    for _, rect in ipairs(self._zoneDockRects) do
        local absRectY = rect.y
        if absRectY + rect.h > bodyTop and absRectY < bodyBot then
            local inRect = mx >= rect.x and mx < rect.x + rect.w
                       and my >= absRectY and my < absRectY + rect.h
            if inRect then overDock = true end
            if self._zoneDockWasDown and not down and inRect then
                self:_onZonePress(rect.zoneIdx, rect.zone, rect)
            end
        end
    end
    self._zoneDockWasDown = down and overDock

    -- The recipes it makes: released on a row, that recipe in the Craft tab
    do
        local hit = nil
        for _, r in ipairs(self._makeRects or {}) do
            if r.y + r.h > bodyTop and r.y < bodyBot and mx >= r.x and mx < r.x + r.w and my >= r.y and my < r.y + r.h then
                hit = r
            end
        end
        if self._makeWasDown and not down and hit and hit.press then hit.press() end
        self._makeWasDown = down and (hit ~= nil)
    end

    -- The watch's keys on its face (ZeD.Watch.drawCard): released on one, that key on this watch
    do
        local hit = nil
        for _, r in ipairs(self._watchRects or {}) do
            if r.y + r.h > bodyTop and r.y < bodyBot and mx >= r.x and mx < r.x + r.w and my >= r.y and my < r.y + r.h then
                hit = r
            end
        end
        if self._watchWasDown and not down and hit and ZeD.Watch and ZeD.Watch.cardPress then
            ZeD.Watch.cardPress(self, hit.key)
        end
        self._watchWasDown = down and (hit ~= nil)
    end

    -- Scrollbar hover/drag
    if self._sb and self._sb.visible then
        local sbMx = mx - self:getAbsoluteX()
        local sbMy = my - self:getAbsoluteY()
        local inSb = sbMx >= self._sb.x and sbMx < self._sb.x + self._sb.width
                     and sbMy >= self._sb.y and sbMy < self:getHeight()
        if inSb then
            self._sb:handleMouseMove(sbMy - self._sb.y)
        elseif not self._sb.dragging then
            self._sb.upHover = false
            self._sb.downHover = false
            self._sb.thumbHover = false
        end
        if self._sb.dragging then
            self._sb:handleMouseMove(sbMy - self._sb.y)
        end
    end
end

function ZeD_ItemCard:prerender()
    local T = ZeD.T
    -- Safety: skip layout at tiny widths (drawer animation in progress)
    if self:getWidth() < T.px(80) then return end
    -- Sync padding from token every frame so text size toggle takes effect immediately.
    self.pad    = ZeD.T.sp.sm
    self.colGap = ZeD.T.sp.sm
    self.iconSz = ZeD.T.cardIconSz

    -- In drawer mode the card always fills its parent (the itemDrawer panel
    -- sized to the window body). renderBody stamps `self._headH` and
    -- `self._contentH` from the real chrome + body composition; the
    -- scrollbar is configured against THOSE values one frame later. The
    -- legacy _calcHeadH / _calcBodyH sums are skipped here — they describe
    -- the old card layout, and would shrink the card to the old content
    -- height and clip Defense Facts + lower zone groups.
    if self.item then
        if self.mode == "drawer" and self.parent then
            -- _fillH: a host that keeps a strip under the card (the Equip tab's layer strip)
            local parentH = self._fillH or self.parent:getHeight()
            if self.height ~= parentH then self:setHeight(parentH) end
        else
            -- Non-drawer mode (no card uses it): rough sizing from the legacy
            -- sums, which run before render and land within ballpark of the
            -- real layout for non-clothing items.
            self._headH = self:_calcHeadH()
            local bodyContentH = self:_calcBodyH()
            self._contentH = bodyContentH
            local fullH = self._headH + bodyContentH
            if fullH ~= self.height then self:setHeight(fullH) end
        end

        -- Scrollbar setup uses values stamped by the previous frame's
        -- renderBody: self._contentH (from organism) vs self._headH
        -- (chrome height incl. back-bar + name row + flag strip + progress
        -- band). Verb strip footer is reserved separately — scrollbar ends
        -- above it so the thumb never runs behind WASH/REPAIR/PAD.
        if self._sb then
            local T = ZeD.T
            local newH        = self:getHeight()
            local headH       = self._headH or 0
            local contentH    = self._contentH or 0
            local verbResv    = self._verbStripResvH or 0
            local viewH       = newH - headH - verbResv
            local needsScroll = contentH > viewH and viewH > 0
            self._sb.visible = needsScroll
            if needsScroll then
                self._sb.width  = T.sp.scrollbarW
                self._sb.arrowH = T.sp.scrollbarW
                self._sb.x      = self:getWidth() - T.sp.scrollbarW
                -- lying over a tab at its right, the card draws its own right line inside its rect
                self._sb.inRight = (self.overlayEdge == "right") or self.overlayFrame == true
                self._sb.y      = headH
                self._sb.height = viewH
                self._sb:setBarSize(viewH / contentH)
                local maxScroll = contentH - viewH
                if self._scrollPixels > maxScroll then self._scrollPixels = maxScroll end
            else
                self._scrollPixels = 0
                self._sb:setScrollPos(0)
            end
        end
    end

    -- Card bg is transparent — the drawer surface provides the full-height background
    self.backgroundColor.a = 0
    -- No border of its own: the lines around the card are the window's (the
    -- waterfall's edge, the pane divider, the help line's line, the frame).
    -- A card laid over a tab's content draws that one edge (drawOverlayEdge).
    self.borderColor.a = 0
    ISPanel.prerender(self)
end

--- The structure line on the edge where the card lies over other content: the
--- host sets card.overlayEdge = "left" / "right" (nil: none; the window's own
--- lines bound the card). Drawn last in the card's render, from top to bottom.
function ZeD_ItemCard:drawOverlayEdge()
    local T = ZeD.T
    local bs = T.borderS
    -- Over another layer (a tab's card, the World window's tab card) the card draws the house 1 px line all round,
    -- so it reads as its own layer and does not blend into the card under it; the host sets overlayFrame (the
    -- director, Nov 26 2026: "make sure that item card has a border line so it doesnt blend into the tab card")
    if self.overlayFrame then
        local f, w, h = T.px(1), self:getWidth(), self:getHeight()
        self:drawRect(0, 0, w, f, bs.a or 1, bs.r, bs.g, bs.b)
        self:drawRect(0, h - f, w, f, bs.a or 1, bs.r, bs.g, bs.b)
        self:drawRect(0, 0, f, h, bs.a or 1, bs.r, bs.g, bs.b)
        self:drawRect(w - f, 0, f, h, bs.a or 1, bs.r, bs.g, bs.b)
        return
    end
    local edge = self.overlayEdge
    if edge ~= "left" and edge ~= "right" then return end
    local x = (edge == "left") and 0 or (self:getWidth() - T.px(1))
    self:drawRect(x, 0, T.px(1), self:getHeight(), bs.a or 1, bs.r, bs.g, bs.b)
end

-- ---------------------------------------------------------------------------
-- RENDER HELPER: build M16 zone configs from getClothingZones() output
-- ---------------------------------------------------------------------------
local function buildZoneConfigs(item)
    local T    = ZeD.T
    local zones  = getClothingZones(item)
    local cfgs   = {}
    for _, zone in ipairs(zones) do
        -- Pristine + clean zones get NO dock entry — their row shows "-" in
        -- the flag column and a greyed dock cell. Only build a dock when
        -- there IS something to communicate (TORN/WORN flag or active patch).
        local dock = nil
        if zone.condIconKey or zone.flagText then
            local dockFlag  = zone.flagText or "-"
            local dockColor = T[zone.flagColorKey] or T.textSec
            if zone.flagText == "Leather" then dockColor = T.matLeather
            elseif zone.flagText == "Denim" then dockColor = T.matDenim
            elseif zone.flagText == "Fabric" then dockColor = T.matFabric end
            -- (the dock's mark is drawn by ItemCardOrganism._drawDockCell from the zone's action)
            local dockState = (not zone.condIconKey) and "grey" or "active"
            dock = { flag = dockFlag, color = dockColor, state = dockState }
        end
        -- Per-zone soiled flags: BLOOD ONLY. Dirt + wet are item-level (vanilla
        -- exposes only getBloodlevelForPart per zone); they render as a single
        -- item-level row above the per-zone list — see drawItemSoilRow.
        local soiledCfg = nil
        if zone.bloodPct > 0 then
            soiledCfg = { blood = math.floor(zone.bloodPct * 100) }
        end
        -- Action key derived from condIconKey so render-time dispatch + greying
        -- doesn't have to re-walk getClothingZones (and double its pcall cost).
        local actionKey = nil
        if     zone.condIconKey == "fashion-004-needle" then actionKey = "repair"
        elseif zone.condIconKey == "sewing--pliers"     then actionKey = "remove-patch"
        end
        table.insert(cfgs, {
            name = zone.name, pct = math.floor(zone.zoneR * 100),
            bar = true, dock = dock, soiled = soiledCfg, action = actionKey,
        })
    end
    return cfgs
end

-- ===========================================================================
-- RENDER: three-phase pipeline — sticky head → stenciled body → scrollbar
-- ===========================================================================
function ZeD_ItemCard:render()
    local T = ZeD.T
    if not self.item then return end
    if self:getWidth() < T.px(80) then return end
    -- Body composition is ItemCardOrganism's (renderBody): back-bar, name
    -- row, flag strip, progress band, body (clothing zones / facts dispatch)
    -- and the care verbs' band. Scrollbar paint stays here so it overlays.
    self:renderBody({sourceContext = self:_effectiveContext()})
    if self._sb and self._sb.visible then self._sb:draw(self) end
    self:_pointer()   -- (every frame drawn: update() runs only every 100 ms)
end


-- ---------------------------------------------------------------------------
-- SCROLL HANDLERS (both modes — body content below sticky head)
-- ---------------------------------------------------------------------------

function ZeD_ItemCard:onMouseWheel(del)
    if self._sb and self._sb.visible then
        self._sb:handleMouseWheel(del)
        return true
    end
    return false
end

function ZeD_ItemCard:onMouseDown(x, y)
    if self._sb and self._sb.visible and x >= self._sb.x then
        self._sb:handleMouseDown(y - self._sb.y)
        return true
    end
    -- Consume all clicks when card has an item — prevent bleed-through to tabs
    if self.item then return true end
    return false
end

function ZeD_ItemCard:onMouseUp(x, y)
    if self._sb then self._sb:handleMouseUp() end
end

function ZeD_ItemCard:onMouseUpOutside(x, y)
    if self._sb then self._sb:handleMouseUp() end
end

function ZeD_ItemCard:calcHeight()
    local T = ZeD.T
    if not self.item then return T.px(100) end
    if self:getWidth() < T.px(80) then return T.px(100) end
    return self:_calcHeadH() + self:_calcBodyH()
end

-- ---------------------------------------------------------------------------
-- GAMEPAD RING API
-- Exposes the card's buttons as focusable elements + disclosure scroll.
-- The window reads these into its focus ring each frame. Rects come from
-- the previous frame's render (toggleRects / verbRects); bounds are at most
-- 1 frame stale, acceptable for cone nav.
-- ---------------------------------------------------------------------------

-- Return the card's focusable elements, in order: the progress band's
-- Cancel (while an action runs), the header verbs (the primary is where the
-- controller lands), the name row, the folded row and its greyed verbs, the
-- mark chips (FAV / PROTECT / UNWANTED), an add-on's marks (addMark), then the care verbs.
function ZeD_ItemCard:getActionStripElements()
    if not self.item then return {} end
    local els  = {}
    local item = self.item
    local card = self

    -- Progress Band cancel as a leading focusable. Only present
    -- when an action is active (Manager.getActiveAction != nil); it heads the
    -- list, and A on it cancels (a move into the card still lands on the
    -- primary verb, Focus.landOnPrimary). Every rect here is ABSOLUTE, like
    -- toggleRects / verbRects / the zone docks; the window converts them to
    -- drawer-local.
    if self._cancelRect and ZeD.ItemActionManager
       and ZeD.ItemActionManager.getActiveAction
       and ZeD.ItemActionManager.getActiveAction(item) then
        local cr = self._cancelRect
        local eid = "cancel_band"
        els[#els + 1] = {
            x = cr.x, y = cr.y, w = cr.w, h = cr.h,
            id = eid,
            onFocus    = function() card._gpFocusedBtnId = eid end,
            onActivate = function() card:_dispatchProgressCancel() end,
        }
    end

    -- Header verbs (Eat / Wear / Drop ...): the card's main actions. Back-bar
    -- rects are card-local (the pointer poll adds the origin), so lift them here.
    -- They are the card's action strip (isStrip); the card's
    -- main button (the CTA: Eat, Take, Wear...) is isPrimary, where the
    -- controller lands when the card opens (else the first of them).
    local hb = self._backBarRects
    if hb and hb.verbs and self._lastHeaderVerbs then
        local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
        local firstStrip, anyPrimary, moreEl = nil, false, nil
        for i, r in ipairs(hb.verbs) do
            local v = self._lastHeaderVerbs[i]
            if r and r.x and v and v.label then
                local eid, label = "hverb_" .. i, (v.id or v.label)
                local run = function() card:_dispatchHeaderVerb(label) end
                els[#els + 1] = {
                    x = ax + r.x, y = ay + r.y, w = r.w, h = r.h,
                    id = eid,
                    isStrip = true,
                    isPrimary = v.primary and true or nil,
                    onFocus    = function() card._gpFocusedBtnId = eid end,
                    onActivate = run,
                }
                -- (Nov 14 2026, punch list 225, the design lead's "Eat on a hold": a controller eats on A held,
                -- never a tap, so the press that opened the card can't eat; the footer says "Eat (hold)")
                -- (Nov 14 2026, punch list 228q: every verb that puts something in the character is a hold: Drink (a
                -- bottle at A, A drank bleach or petrol), and Use, the game's double-click, which takes pills and
                -- smokes; HOLD_VERBS)
                if HOLD_VERBS[label] then
                    local e = els[#els]
                    e.onActivate, e.onHoldActivate, e.promptHold = nil, run, v.label
                end
                firstStrip = firstStrip or els[#els]
                if v.isMore then moreEl = els[#els] end
                if v.primary then anyPrimary = true end
            end
        end
        -- with no main verb the pad lands on More, never on Drop (A on the row opened the card, A again dropped it);
        -- with no More either, nothing is pre-selected (QA K2 review)
        if firstStrip and not anyPrimary and moreEl then moreEl.isPrimary = true end
    end

    -- The name row: A renames through the prompt (the controller keyboard
    -- types into its field; the card's own inline field is never used)
    local nr = self._nameRowRect
    if nr and nr.x and not self._renaming and ZeD.ItemMenu and ZeD.ItemMenu.rename then
        local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
        els[#els + 1] = {
            x = ax + nr.x, y = ay + nr.y, w = nr.w, h = nr.h,
            id = "name_row",
            onFocus    = function() card._gpFocusedBtnId = "name_row" end,
            onActivate = function() ZeD.ItemMenu.rename(item, card.playerNum or 0, card) end,
        }
    end

    -- The folded row of care verbs the character can't do yet (A opens or
    -- folds it), then, while open, each of them greyed (A: the character says
    -- what it needs). Rects are absolute, stamped by renderBody.
    local mr = self._moreRowRect
    if mr and mr.x then
        els[#els + 1] = {
            x = mr.x, y = mr.y, w = mr.w, h = mr.h,
            id = "more_row",
            onFocus    = function() card._gpFocusedBtnId = "more_row" end,
            onActivate = function() card:_toggleMoreRow() end,
        }
        for i, hv in ipairs(self._moreVerbs or {}) do
            local r = self._moreVerbRects and self._moreVerbRects[i]
            if r then
                local eid, vkey = "more_" .. tostring(hv.key), hv.key
                els[#els + 1] = {
                    x = r.x, y = r.y, w = r.w, h = r.h,
                    id = eid,
                    onFocus    = function() card._gpFocusedBtnId = eid end,
                    onActivate = function()
                        local handler = VERB_DISPATCH[vkey]
                        if handler then handler(card, hv) end
                    end,
                }
            end
        end
    end

    local DEFS = ZeD.ActionStrip.TOGGLE_DEFS
    for i, def in ipairs(DEFS) do
        local r = self.toggleRects and self.toggleRects[i]
        if r then
            local tkey = def.key
            local eid  = "toggle_" .. tkey
            els[#els + 1] = {
                x = r.x, y = r.y, w = r.w, h = r.h,
                id = eid,
                onFocus = function() card._gpFocusedBtnId = eid end,
                onActivate = function()
                    local cur = ZeD.ActionStrip.getState(item, tkey, card.playerNum)
                    ZeD.ActionStrip.setState(item, tkey, not cur, card.playerNum)
                end,
            }
        end
    end

    -- an add-on's marks (ZeD.ItemCard.addMark): A is its activate, as a press is
    for _, def in ipairs(ZeD.ItemCard._marks and ZeD.ItemCard._marks.list or {}) do
        local r = self._markRects and self._markRects[def.id]
        if r then
            local eid, mid = def._stopId, def.id
            els[#els + 1] = {
                x = r.x, y = r.y, w = r.w, h = r.h,
                id = eid,
                onFocus = function() card._gpFocusedBtnId = eid end,
                onActivate = function() ZeD.ItemCard.activateMark(card, mid, true) end,
            }
        end
    end

    for i, vdef in ipairs(self._verbDefs or {}) do
        local r = self.verbRects and self.verbRects[i]
        if r then
            local vkey    = vdef.key
            local vactive = vdef.active
            local eid     = "verb_" .. vkey
            els[#els + 1] = {
                x = r.x, y = r.y, w = r.w, h = r.h,
                id = eid,
                isFooter = true,   -- (the footer: Up from the top button at the card's top comes here)
                onFocus = function() card._gpFocusedBtnId = eid end,
                onActivate = function()
                    if not vactive then return end
                    local handler = VERB_DISPATCH[vkey]
                    if handler then handler(card, vdef) end
                end,
            }
        end
    end

    return els
end

-- The card's D-pad, shared by both windows' card zones (zoneName). The strip
-- must be easy to get back to, so Up from any
-- control in the card goes straight to the action strip, onto its primary
-- button; on the strip, Up scrolls the card back up by a section. Down goes
-- to the next control below in the card; past the last one it scrolls the
-- card on by a section, so the whole card can be read. Left / Right return
-- false: the window's spatial move (along a row; off the card at its edge).
function ZeD_ItemCard:gpDpad(w, e, dir, zoneName)
    if dir == "left" or dir == "right" then return false end
    local F = ZeD.Input and ZeD.Input.Focus
    if dir == "up" then
        -- (a watch's alarm being set: Up from an hour key goes to the key that ends the setting when that is above it,
        -- and Up again to the strip. Up went to the strip only and Left to Speed: back to SET was a way round by the
        -- strip, the name and the marks, six presses as QA walked it. Dec 24 2026)
        local pre = e and string.match(tostring(e.id), "^(.-)watch_set[du][np]$")   -- (on the Equip tab's card "equipcard:watch_setdn")
        if pre and F and F.focusWhere then
            local y = e.y
            if F.focusWhere(w, zoneName, function(x) return x.id == pre .. "watch_set" and x.y < y end)
                or F.focusWhere(w, zoneName, function(x) return x.id == pre .. "watch_crown" and x.y < y end) then return true end
        end
        if e and not e.isStrip and F and F.focusWhere then
            if F.focusWhere(w, zoneName, function(x) return x.isPrimary end) then return true end
        end
        -- (Nov 14 2026, punch list 195, the director's pick: on the top button with the card at its top, Up goes
        -- to the footer's verbs, so Up switches between the two however long the card is)
        local atTop = not (self._sb and self._sb.visible) or (self._scrollPixels or 0) <= 0
        if e and e.isStrip and atTop and F and F.focusWhere then
            if F.focusWhere(w, zoneName, function(x) return x.isFooter end) then return true end
        end
        self:scrollToPrevDisclosure()
        return true
    end
    -- (Nov 16 2026, punch list 258: the footer's verbs wait until the card is read to its foot. Down goes to the next
    -- control of the card's own below; with none, the card scrolls on, a section or else a step (the pad scroll's,
    -- FocusManager.lua), and only once its foot shows does Down go on to the verbs.)
    local maxScroll = 0
    if self._sb and self._sb.visible then maxScroll = math.max(0, (self._contentH or 0) - self:viewH()) end
    local cur = self._scrollPixels or 0
    local more = cur < maxScroll - 0.5
    local z = F and F.getFocusedZone and F.getFocusedZone(w)
    local N = ZeD.SpatialNav
    if e and z and z.elements and N then
        -- (a control the reading scrolled out above the card's head lies over the action strip: from there the
        -- strip is no move down, the next control under it is, picked here as the spatial move would)
        local hidden = false
        for _, x in ipairs(z.elements) do
            if x.isStrip and x ~= e and not e.isStrip and N.cost(e, x, "down") then hidden = true end
        end
        local best, bt, bc = nil, nil, nil
        for _, x in ipairs(z.elements) do
            if x ~= e and not (more and x.isFooter) and not (hidden and x.isStrip) then
                local t, c = N.cost(e, x, "down")
                if t then
                    if not hidden then return false end
                    if not bt or t < bt or (t == bt and c < bc) then best, bt, bc = x, t, c end
                end
            end
        end
        if best and F and F.focusWhere then
            if F.focusWhere(w, zoneName, function(x) return x == best end) then
                pcall(function() ZeD.uiSound("UISelectListItem") end)
                return true
            end
            return false
        end
    end
    if not more then return false end
    self:scrollToNextDisclosure()
    if (self._scrollPixels or 0) <= cur + 0.5 and F and F.padScroll then
        local card = self
        F.padScroll(F.scrollView("itemcard", 0, self:viewH(), cur, maxScroll, function(n)
            card._scrollPixels = n
            card._sb:setScrollPos(n / maxScroll)
        end), "down")
    else
        pcall(function() ZeD.uiSound("UISelectListItem") end)
    end
    return true
end

-- Return focusable elements for the clothing detail zone's structural docks.
-- One element per zone whose dock is actionable (a hole to repair, or a patch
-- to remove). Greyed/pristine zones are skipped — they're not in _zoneDockRects.
-- Element id is "dock_<zoneIdx>" matching the render-side stamping.
function ZeD_ItemCard:getZoneDockElements()
    if not self.item then return {} end
    local els  = {}
    local card = self
    for _, rect in ipairs(self._zoneDockRects or {}) do
        local eid     = rect.id or ("dock_" .. rect.zoneIdx)
        local zIdx    = rect.zoneIdx
        local zone    = rect.zone
        els[#els + 1] = {
            x = rect.x, y = rect.y, w = rect.w, h = rect.h,
            id = eid,
            onFocus    = function() card._gpFocusedBtnId = eid end,
            onActivate = function() card:_onZonePress(zIdx, zone, rect) end,
        }
    end
    -- the watch's keys on its face (ZeD.Watch.drawCard): A presses the key, as a click does. Only the keys inside
    -- the body's view are stops, as the recipe rows below.
    for _, rect in ipairs(self._watchRects or {}) do
        local eid, key = rect.id, rect.key
        if rect.inView then els[#els + 1] = {
            x = rect.x, y = rect.y, w = rect.w, h = rect.h,
            id = eid,
            onFocus    = function() card._gpFocusedBtnId = eid end,
            onActivate = function() if ZeD.Watch and ZeD.Watch.cardPress then ZeD.Watch.cardPress(card, key) end end,
        } end
    end
    -- the recipes it makes: A opens the recipe, as a press does. Only the rows inside the body
    -- (drawMakes stamps inView): one scrolled out of sight is no stop, so Down scrolls the card on (gpDpad) and
    -- the next rows join as they come into view.
    for _, rect in ipairs(self._makeRects or {}) do
        local eid, press = rect.id, rect.press
        if rect.inView then els[#els + 1] = {
            x = rect.x, y = rect.y, w = rect.w, h = rect.h,
            id = eid,
            onFocus    = function() card._gpFocusedBtnId = eid end,
            onActivate = function() if press then press() end end,
        } end
    end
    return els
end

--- The focus mark's opts for the card's element `id` when the controller is on
--- it: this card's window has the focus, the controller is in use
--- (Focus.liveZone), the focus is in the card's zone and on that element.
--- Both windows have a card (charItemCard / worldItemCard); the Equip tab's
--- lives in charTabContent (self._gpZone). Else nil.
local _cardFocus = {}
function ZeD_ItemCard:focusFor(id)
    if id == nil then return nil end
    -- The Equip tab's back key is a stop of the window's own, not a card button: it has
    -- no button id here, the window names it by its slot ("__card_back").
    local backStop = (id == "back" and self._gpZone ~= nil)
    if not backStop and self._gpFocusedBtnId ~= id then return nil end
    local Focus = ZeD and ZeD.Input and ZeD.Input.Focus
    local w     = Focus and Focus.getFocusedWindow and Focus.getFocusedWindow(self.playerNum)   -- (the card's own player's window)
    local zone  = (w and Focus.liveZone) and Focus.liveZone(w) or nil
    if not zone then return nil end
    if self._gpZone then
        if zone.zone ~= self._gpZone then return nil end
        if w._gpFocusedEquipSlot ~= "__card_" .. tostring(id) then return nil end
    elseif zone.zone ~= "charItemCard" and zone.zone ~= "worldItemCard" then
        return nil
    end
    if not ZeD.Atoms.isAncestor(w, self) then return nil end
    _cardFocus.win, _cardFocus.zone = w, zone.zone
    return _cardFocus
end

--- Open or fold the card's folded row (remembered per item category for the session)
function ZeD_ItemCard:_toggleMoreRow()
    self._model = nil   -- the card's model is built again on the next frame
    if self._moreKey and ZeD.Disclose then ZeD.Disclose.toggle(self._moreKey) end
end

-- Return disclosure-header content-Y positions (section header top edges),
-- in render order. "Content-Y" = panel-local Y with _scrollPixels removed, so
-- scrollTo math is independent of current scroll position.
-- Empty list for items without disclosures: everything but clothing, since
-- only the clothing body stamps fold rects (its zones, and its facts at 220w).
function ZeD_ItemCard:getDisclosureYs()
    local ys = {}
    local ay = self:getAbsoluteY()
    local scrollOff = self._scrollPixels or 0
    for _, rect in ipairs(self._foldHitRects or {}) do
        local panelY   = rect.y - ay
        local contentY = panelY + scrollOff
        ys[#ys + 1] = contentY
    end
    -- the "Used to make" section's title (absolute, stamped by drawMakes)
    if self._makesSecY then ys[#ys + 1] = self._makesSecY - ay + scrollOff end
    table.sort(ys)
    return ys
end

-- Set scroll so the given content-Y is just below the sticky head (top of
-- visible body). Clamps to [0, maxScroll]. No-op when body fits without scrolling.
function ZeD_ItemCard:scrollToContentY(contentY)
    if not self._sb or not self._sb.visible then return end
    local maxScroll = math.max(0, self._contentH - self:viewH())
    if maxScroll <= 0 then return end
    local target = contentY - self._headH
    if target < 0 then target = 0 end
    if target > maxScroll then target = maxScroll end
    self._scrollPixels = target
    self._sb:setScrollPos(target / maxScroll)
end

-- Jump scroll to the first disclosure header below the current scroll position.
-- No-op when already past the last disclosure, or when body isn't scrollable.
function ZeD_ItemCard:scrollToNextDisclosure()
    local ys = self:getDisclosureYs()
    if #ys == 0 then return end
    local cur = self._scrollPixels or 0
    for _, y in ipairs(ys) do
        local yScroll = y - self._headH
        if yScroll > cur + 1 then
            self:scrollToContentY(y)
            return
        end
    end
end

-- Jump scroll to the last disclosure header above the current scroll position,
-- or to the top if none. No-op when not scrollable.
function ZeD_ItemCard:scrollToPrevDisclosure()
    if not self._sb or not self._sb.visible then return end
    local ys = self:getDisclosureYs()
    local cur = self._scrollPixels or 0
    local targetY = nil
    for _, y in ipairs(ys) do
        local yScroll = y - self._headH
        if yScroll < cur - 1 then
            targetY = y
        else
            break
        end
    end
    if targetY then
        self:scrollToContentY(targetY)
    else
        self._scrollPixels = 0
        self._sb:setScrollPos(0)
    end
end

-- ===========================================================================
-- PUBLIC NAMESPACE: ZeD.ItemDetail
-- Shared by ZeD_ItemCard (drawer card for inv items) AND the Equip tab
-- (selected-item view for equipped items). The equipment drawer IS the
-- inspector — there is no separate inspect window. Both render sites consume
-- the same detail-zone primitives.
-- ===========================================================================
ZeD                = ZeD or {}
ZeD.ItemDetail = ZeD.ItemDetail or {}

ZeD.ItemDetail.getZones        = getClothingZones
ZeD.ItemDetail.buildConfigs    = buildZoneConfigs
ZeD.ItemDetail.buildItemSoil   = buildItemSoilCfg
ZeD.ItemDetail.drawSoilRow     = drawItemSoilRow
ZeD.ItemDetail.findMaterials   = findClothingMaterials

-- One-call repair / remove-patch dispatch for a given item + part. Mirrors
-- the one-press fallback of ZeD_ItemCard:_onZonePress so the Equip tab gets
-- the same behavior.
function ZeD.ItemDetail.dispatchZoneAction(player, item, part, action)
    if not (player and item and part) then return end
    if action == "repair" then
        local needle, thread, fabric = findClothingMaterials(player)
        if needle then
            -- vanilla's repairClothing brings the materials and garment out of bags first (beast W2)
            ISInventoryPaneContextMenu.repairClothing(player, item, part, fabric, thread, needle)
        end
    elseif action == "remove-patch" then
        local inv = player:getInventory()
        local needle = inv:getFirstTagRecurse(ItemTag.SEWING_NEEDLE)
                    or inv:getItemFromType("Needle", true, true)
        if needle then
            -- (the game's own, which brings the needle and the garment out of bags first; Dec 22 2026, c10-B9)
            ISInventoryPaneContextMenu.removePatch(player, item, part, needle)
        end
    end
end
