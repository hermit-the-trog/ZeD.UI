-- ZeD-UI/42/media/lua/client/ZeD/ZeD_HairBeard.lua
-- ============================================================================
-- HAIR AND BEARD — the Identity tab's section under the license. Client side;
-- not a class: the tab calls HB.layout, HB.draw, HB.onClick and HB.focusables.
--
-- The game keeps haircuts and beard trims behind the Hair and Beard buttons of
-- its Character screen (ISCharacterScreen:hairMenu / beardMenu), which ZeD never
-- shows. This section asks those same two functions for their choices: they run
-- against a stand-in screen whose context menu only writes the options down, so
-- whatever the game (or a hair mod that replaces those menus) would offer lands
-- here, with its own wording, its own greyed reasons and its own handler
-- (ISCharacterScreen.onCutHair / onTrimBeard: the hat comes off, the tool goes
-- into the hand, the timed action is queued). Nothing about the rules is copied.
--   * Spongie's Hairstyle Unlocker (SpnHairAPI) replaces hairMenu: its extra rows
--     (styles at the current length) carry a small tag with the mod's name.
--   * Improved Hair Menu (improvedhairmenubuild42) and NeatUI Hairstyler
--     (NeatUI_Hairstyler) turn the menu into "Tie Hair" / "Cut Hair" / "Trim Beard"
--     entries that open their picture windows; their lists of choices are read
--     into rows here. Every row already shows the style on the character, so
--     their picture window is not offered from here.
-- What the character cannot do now (a row that needs a tool they lack, a style the
-- hair is too short for) folds under one quiet row, by ZeD setup's Hidden actions
-- (ZeD.Disclose); opened, those rows show grayed with the reason. While nothing at
-- all can be done the row opens by itself, so the list is never empty under its
-- count. One press does it (no confirm).
-- Each row, and the Now and After heads, show the game's own 3D figure of the
-- character wearing that style (AVATARS below).
-- Make-up belongs with the hair, not in a window of its own: a third part, Make
-- Up, sits beside Hair and Beard while the character carries or wears
-- make-up. Its rows (ZeD_MakeUp.lua) are the spots
-- the carried make-up can do, by the game's categories, and the make-up worn
-- under Remove; the figures wear the row's make-up; the verb button is Apply
-- (the game's ISApplyMakeUp action) or Remove. The make-up item's Make Up option
-- opens the Identity tab on this part (Overrides/MakeUp.lua).
-- ============================================================================

require "ISUI/ISUI3DModel"
require "ZeD/Tokens"
require "ZeD/Atoms"
require "ZeD/AtomExtensions"
require "ZeD/Molecules"
require "ZeD/Tr"
require "ZeD/ZeD_MakeUp"
pcall(require, "XpSystem/ISUI/ISCharacterScreen")

ZeD = ZeD or {}
ZeD.HairBeard = ZeD.HairBeard or {}
local HB = ZeD.HairBeard

-- design units: a group's head row, one of the Now lines, the Now / After head frames, the Now
-- lines' label column
local GH_H, CUR_H, HEAD_W, HEAD_H, CUR_K = 15, 28, 68, 76, 56
local THUMB, THUMB_PAD = 42, 6     -- a row's figure frame and its inset (the row is as tall as both)
local READ_MS = 500                -- ms between reads of the tools, the make-up and the game's menus (performance mode
                                   -- stretches it). It was every 30 frames, so ten times a second at 300 (Dec 22 2026)

local function tr(k, ...) return ZeD.tr(k, ...) end
local function F(n) return ZeD.TM:getFontHeight(ZeD.T["fontF" .. n]) end

-- ---------------------------------------------------------------------------
-- the hair mods (fixed for a session)
-- ---------------------------------------------------------------------------
local _mods
local function mods()
    if _mods then return _mods end
    _mods = {}
    local list = getActivatedMods and getActivatedMods()
    if list then
        for i = 0, list:size() - 1 do
            local id = tostring(list:get(i)):gsub("^\\", "")
            _mods[id] = true
        end
    end
    return _mods
end
local function modName(id)
    local mi = getModInfoByID and getModInfoByID(id)
    return (mi and mi:getName()) or id
end
function HB.spongieOn() return mods().SpnHairAPI == true end
function HB.picturesMod()
    local m = mods()
    if m.NeatUI_Hairstyler then return "NeatUI_Hairstyler" end
    if m.improvedhairmenubuild42 then return "improvedhairmenubuild42" end
    return nil
end

-- ---------------------------------------------------------------------------
-- the tools (the game's predicates, ISCharacterScreen.lua)
-- ---------------------------------------------------------------------------
-- What an item's type alone decides of them (its tags and its type name are the script's), and whether it is a bag: asked
-- once a type. Every thing carried was asked eleven questions at each read, and all but a few answer no to all
-- (Dec 22 2026). Only "broken" is the item's own, asked where a type passes.
local _kinds = {}
local function kindOf(it)
    local ft = it:getFullType()
    local k = _kinds[ft]
    if not k then
        local ty = it:getType()
        k = { razor = it:hasTag(ItemTag.RAZOR) or ty == "Razor", scissors = it:hasTag(ItemTag.SCISSORS) or ty == "Scissors",
              gel = ty == "Hairgel", spray = ty == "Hairspray2", bag = instanceof(it, "InventoryContainer") and true or false }
        k.hairdo = it:hasTag(ItemTag.DO_HAIRDO) or k.gel or k.spray
        k.any = k.razor or k.scissors or k.gel or k.spray or k.hairdo
        _kinds[ft] = k
    end
    return k
end

-- The first of each tool the character carries, bags included. One walk in Lua over the
-- inventory, each item asked for all five: the container's own items first, then each
-- bag's (the order the game's getFirstEvalRecurse uses). Why not getFirstEvalRecurse:
-- handing these tests to it means Java calls back into Lua for every item, and that
-- made Kahlua itself throw "Cannot assign field callFrame because a is null" at
-- ReturnValues.put with nine popular mods on together (each half alone did not); the walk
-- makes no such call back, and goes over the inventory once instead of five times.
-- Every item in a container and its bags, in the game's search order, handed to visit(item);
-- visit returns true to stop. Returns true when stopped. (Lua only: nothing is handed to Java.)
local function walkItems(inv, visit, depth)
    depth = depth or 0
    if not inv or depth > 6 then return false end   -- (a bag in a bag in a bag: six deep is plenty)
    local items = inv:getItems()
    local bags = nil
    for i = 0, items:size() - 1 do
        local it = items:get(i)
        if it then
            if visit(it) then return true end
            if instanceof(it, "InventoryContainer") then bags = bags or {}; bags[#bags + 1] = it end
        end
    end
    for _, bag in ipairs(bags or {}) do
        if walkItems(bag:getInventory(), visit, depth + 1) then return true end
    end
    return false
end
local function toolWalk(inv, out, depth)
    if not inv or depth > 6 then return false end
    local items = inv:getItems()
    local bags = nil
    for i = 0, items:size() - 1 do
        local it = items:get(i)
        if it then
            local k = kindOf(it)
            if k.any then
                if (k.razor and not out.razor or k.scissors and not out.scissors) and not it:isBroken() then
                    if k.razor and not out.razor then out.razor = it end
                    if k.scissors and not out.scissors then out.scissors = it end
                end
                if k.gel and not out.gel then out.gel = it end
                if k.spray and not out.spray then out.spray = it end
                if k.hairdo and not out.hairdo then out.hairdo = it end
                if out.razor and out.scissors and out.gel and out.spray and out.hairdo then return true end
            end
            if k.bag then bags = bags or {}; bags[#bags + 1] = it end
        end
    end
    for _, bag in ipairs(bags or {}) do
        if toolWalk(bag:getInventory(), out, depth + 1) then return true end
    end
    return false
end
local function tools(p)
    local out = {}
    local ok, err = pcall(toolWalk, p:getInventory(), out, 0)
    if not ok and not HB._toolsWarned then
        HB._toolsWarned = true
        print("[ZeD] Hair and beard: reading the tools failed: " .. tostring(err))
    end
    return out
end

-- Doing a cut or a trim. The game's handlers (ISCharacterScreen.onCutHair / onTrimBeard) find
-- the tool with getFirstEvalRecurse, the Java-calls-Lua-back search above; with some mod sets
-- that call fails for everyone (the same nine mods; vanilla's own car spawn failed the same way)
-- and the handler stops before the action is queued. These are the same steps, the tool found by
-- ZeD's walk. They stand in only for the game's own handlers: a hair mod that put its own
-- handler in place keeps it (the game's are kept here as the file loads, before any mod's).
local VANILLA_CUT = ISCharacterScreen and ISCharacterScreen.onCutHair
local VANILLA_TRIM = ISCharacterScreen and ISCharacterScreen.onTrimBeard

function HB.cutHair(p, style, time)
    local hs = p:isFemale() and getHairStylesInstance():FindFemaleStyle(style) or getHairStylesInstance():FindMaleStyle(style)
    if p:getClothingItem_Head() ~= nil then
        ISTimedActionQueue.add(ISUnequipAction:new(p, p:getClothingItem_Head(), 50))
    end
    local tl = tools(p)
    local scissors, razor = tl.scissors, tl.razor
    local name = hs and hs:getName() or style
    if name ~= "Bald" and not (hs and hs:isAttachedHair()) and not p:getVisual():getNonAttachedHair() then
        if not getDebug() then ISWorldObjectContextMenu.equip(p, p:getPrimaryHandItem(), scissors or razor, true) end
    end
    if name == "Bald" then
        if scissors then ISWorldObjectContextMenu.equip(p, p:getPrimaryHandItem(), scissors, true)
        elseif razor then ISWorldObjectContextMenu.equip(p, p:getPrimaryHandItem(), razor, true) end
    end
    ISTimedActionQueue.add(ISCutHair:new(p, style, scissors or razor, time))
end

function HB.trimBeard(p, style)
    local tl = tools(p)
    local tool = tl.razor or tl.scissors
    if tool then ISWorldObjectContextMenu.equip(p, p:getPrimaryHandItem(), tool, true) end
    ISTimedActionQueue.add(ISTrimBeard:new(p, style, tool))
end

-- the cut or trim a row runs: ZeD's steps for the game's own handler, else whatever handler is there
local function cutVia(p, style, time)
    local fn = ISCharacterScreen.onCutHair
    if fn == VANILLA_CUT then return HB.cutHair(p, style, time) end
    return fn(p, style, time)
end
local function trimVia(p, style)
    local fn = ISCharacterScreen.onTrimBeard
    if fn == VANILLA_TRIM then return HB.trimBeard(p, style) end
    return fn(p, style)
end
local function runOption(o)
    if o.onSelect == VANILLA_CUT then return HB.cutHair(o.target, o.param1, o.param2) end
    if o.onSelect == VANILLA_TRIM then return HB.trimBeard(o.target, o.param1) end
    return o.onSelect(o.target, o.param1, o.param2, o.param3, o.param4, o.param5, o.param6)
end

local function has(req, tl)
    if req == "none" then return true end
    if req == "rs" then return tl.razor ~= nil or tl.scissors ~= nil end
    if req == "s" then return tl.scissors ~= nil end
    if req == "gs" then return tl.hairdo ~= nil end
    if req == "g" then return tl.gel ~= nil end
    if req == "sp" then return tl.spray ~= nil end
    return false
end

local ITEM = { razor = "Base.Razor", scissors = "Base.Scissors", gel = "Base.Hairgel", spray = "Base.Hairspray2" }
local _itemNames = {}
local function itemWord(k)
    local n = _itemNames[k]
    if not n then
        local ok, s = pcall(getItemNameFromFullType, ITEM[k])
        n = (ok and s and s ~= "") and s or ITEM[k]
        _itemNames[k] = n
    end
    return n
end
local function toolWords(req)
    if req == "rs" then return tr("UI_ZeD_Hair_ToolOr", itemWord("razor"), itemWord("scissors")) end
    if req == "s" then return itemWord("scissors") end
    if req == "gs" then return tr("UI_ZeD_Hair_ToolOr", itemWord("gel"), itemWord("spray")) end
    if req == "g" then return itemWord("gel") end
    if req == "sp" then return itemWord("spray") end
    return tr("UI_ZeD_Hair_NoTool")
end

-- ---------------------------------------------------------------------------
-- styles (the game's hairStyles.xml / beardStyles.xml as loaded)
-- ---------------------------------------------------------------------------
local function hairStyle(female, name)
    if not name then return nil end
    local hs = getHairStylesInstance()
    if female then return hs:FindFemaleStyle(name) end
    return hs:FindMaleStyle(name)
end
local function allHair(female)
    local list = female and getHairStylesInstance():getAllFemaleStyles() or getHairStylesInstance():getAllMaleStyles()
    local out = {}
    for i = 0, list:size() - 1 do out[#out + 1] = list:get(i) end
    return out
end
local function hairWord(name)
    if not name or name == "" then return getText("IGUI_Hair_Bald") end
    local k = "IGUI_Hair_" .. name
    local s = getText(k)
    if s == k then return name end
    return s
end
local function beardWord(name)
    if not name or name == "" then return getText("IGUI_Beard_None") end
    local k = "IGUI_Beard_" .. name
    local s = getText(k)
    if s == k then return name end
    return s
end
local function has_(s, sub) return s and string.find(s, sub, 1, true) ~= nil end

-- the tool a hair style needs: Spongie's Hairstyle Unlocker's rule when it is on, else the game's
local _spongieAPI
local function hairReq(name, attached)
    if attached then return "none" end
    if name == "Bald" then return "rs" end
    if HB.spongieOn() then
        if _spongieAPI == nil then
            local ok, api = pcall(require, "SpongieHairUnlocker/SpongieHairAPI")
            _spongieAPI = (ok and type(api) == "table") and api or false
        end
        if _spongieAPI then
            local ok1, gel = pcall(_spongieAPI.NeedHairGel, _spongieAPI, name)
            local ok2, spray = pcall(_spongieAPI.NeedHairSpray, _spongieAPI, name)
            gel, spray = ok1 and gel, ok2 and spray
            if gel and spray then return "gs" end
            if gel then return "g" end
            if spray then return "sp" end
            return "s"
        end
    end
    if (has_(name, "Mohawk") and name ~= "MohawkFlat") or has_(name, "Spike") then return "gs" end
    if has_(name, "GreasedBack") then return "g" end
    if has_(name, "Buffont") then return "sp" end
    return "s"
end

-- ---------------------------------------------------------------------------
-- reading the game's menus: hairMenu / beardMenu against a stand-in screen
-- ---------------------------------------------------------------------------
local function newRecorder()
    local rec = { options = {}, numOptions = 0 }
    function rec:addOption(name, target, onSelect, p1, p2, p3, p4, p5, p6)
        local o = { name = name, target = target, onSelect = onSelect,
                    param1 = p1, param2 = p2, param3 = p3, param4 = p4, param5 = p5, param6 = p6 }
        self.options[#self.options + 1] = o
        self.numOptions = self.numOptions + 1
        return o
    end
    function rec:addOptionOnTop(...) return self:addOption(...) end
    function rec:addDebugOption(...) local o = self:addOption(...); o.debug = true; return o end
    function rec:getNew() return self end
    function rec:addSubMenu() end
    function rec:setOptionChecked() end
    return setmetatable(rec, { __index = function() return function() end end })
end

-- The game's menus ask the character's inventory, per style, whether a razor, scissors or a
-- hairdo item is on hand (containsEvalRecurse with a Lua test the game calls back for every
-- item: the same call back that threw with the nine-mod set on, see the tools walk above).
-- While ZeD reads a menu, the character it is given answers those from one Lua walk
-- over the inventory (the items gathered once per read); everything else goes to the real
-- character. The options keep the real character (put back after the read: see harvest).
local function forwarder(real)
    -- anything not named goes to the real object, as a method call on it
    return function(t, k)
        local f = real[k]
        if type(f) ~= "function" then return f end
        return function(me, ...) if me == t then return f(real, ...) end return f(me, ...) end
    end
end
local function invStandIn(p)
    local real = p:getInventory()
    local list = nil
    local function all()
        if not list then list = {}; walkItems(real, function(it) list[#list + 1] = it; return false end) end
        return list
    end
    -- (each test's answer is kept for the read: the menu asks the same few tests once per style, and the things carried
    -- do not change under it. Every style over every thing was the frame that hitched: tab speed, Dec 10 2026)
    local found, tagged = {}, {}
    local function first(test)
        local v = found[test]
        if v == nil then
            v = false
            for _, it in ipairs(all()) do if test(it) then v = it; break end end
            found[test] = v
        end
        return v
    end
    local inv = {
        containsEvalRecurse = function(_, test) return first(test) ~= false end,
        getFirstEvalRecurse = function(_, test) return first(test) or nil end,
        containsEval = function(_, test) return first(test) ~= false end,
        getFirstEval = function(_, test) return first(test) or nil end,
        -- (Dec 22 2026: the two the hair menu asks for an ordinary cut and for a buffont. They went to the real inventory
        -- once a style, and the scissors one called back into Lua for each item: what this stand-in is here to avoid)
        -- (its answer is kept for the read as the others': the menu asks for scissors once a style. QA's guide-1)
        containsTagEvalRecurse = function(_, tag, test)
            local by = tagged[tag] or {}
            tagged[tag] = by
            local k = test or "any"
            by[k] = by[k] or function(it) return it:hasTag(tag) and (test == nil or test(it)) end
            return first(by[k]) ~= false
        end,
        containsTypeRecurse = function(_, t)
            if type(t) ~= "string" or t:find("/", 1, true) then return real:containsTypeRecurse(t) end
            local full = t:find(".", 1, true) ~= nil
            for _, it in ipairs(all()) do
                if (full and it:getFullType() or it:getType()) == t then return true end
            end
            return false
        end,
    }
    return setmetatable(inv, { __index = forwarder(real) })
end
local function charStandIn(p)
    local inv = invStandIn(p)
    -- (the calls the game's hairMenu / beardMenu make, written out: a method read off a Java
    -- object by name can come back nil even when calling it directly works, so the known calls
    -- are spelled out; anything else a hair mod's menu asks is forwarded)
    local c = {
        getInventory   = function() return inv end,
        getHumanVisual = function() return p:getHumanVisual() end,
        getVisual      = function() return p:getVisual() end,
        isFemale       = function() return p:isFemale() end,
        getPlayerNum   = function() return p:getPlayerNum() end,
        getJoypadBind  = function() return p:getJoypadBind() end,
    }
    return setmetatable(c, { __index = forwarder(p) })
end

local function standIn(p, playerNum)
    local s = { char = p, playerNum = playerNum }
    -- the game's addTooltip greys the option and gives its reason; this one writes both down
    s.addTooltip = function(self, option, text)
        option.notAvailable = true
        option.reason = text
    end
    return setmetatable(s, { __index = ISCharacterScreen })
end

local BUTTON = { getAbsoluteX = function() return 0 end, getAbsoluteY = function() return 0 end,
                 getHeight = function() return 0 end, getWidth = function() return 0 end }

local function harvest(p, which)
    if not (ISCharacterScreen and ISContextMenu) then return {} end
    local fn = which == "hair" and ISCharacterScreen.hairMenu or ISCharacterScreen.beardMenu
    if not fn then return {} end
    local rec = newRecorder()
    local orig = ISContextMenu.get
    ISContextMenu.get = function() return rec end
    -- playerNum -100: the menu's "give the pad to the menu" step finds no pad there
    local proxy = charStandIn(p)
    local screen = standIn(proxy, -100)
    local ok, err = pcall(fn, screen, BUTTON)
    ISContextMenu.get = orig
    if not ok then ZeD.logOnce("hairbeard harvest " .. which, err) end
    -- the read is done: the screen and every option get the real character back (the game's
    -- options carry it as their target, and a picture mod's lists may carry it one level in)
    screen.char = p
    local function real(v) if v == proxy then return p end return v end
    for _, o in ipairs(rec.options) do
        o.target = real(o.target)
        for i = 1, 6 do
            local k = "param" .. i
            o[k] = real(o[k])
            if type(o[k]) == "table" then for kk, vv in pairs(o[k]) do if vv == proxy then o[k][kk] = p end end end
        end
    end
    return rec.options
end

-- ---------------------------------------------------------------------------
-- rows
-- ---------------------------------------------------------------------------
-- (make-up's groups are the game's categories and its Remove, in the game's words)
local GROUPS = { "Tie", "Shave", "Cut", "Style", "Trim", "FullFace", "Eyes", "EyesShadow", "Lips", "Remove" }
local GROUP_KEY = { Tie = "UI_ZeD_Hair_GrpTie", Shave = "UI_ZeD_Hair_GrpShave", Cut = "UI_ZeD_Hair_GrpCut",
                    Style = "UI_ZeD_Hair_GrpStyle", Trim = "UI_ZeD_Hair_GrpTrim",
                    FullFace = "MakeUpCategory_FullFace", Eyes = "MakeUpCategory_Eyes", EyesShadow = "MakeUpCategory_EyesShadow",
                    Lips = "MakeUpCategory_Lips", Remove = "IGUI_RemoveMakeUp" }
local VERB_KEY = { Tie = "UI_ZeD_Hair_VerbTie", Untie = "UI_ZeD_Hair_VerbUntie", Shave = "UI_ZeD_Hair_VerbShave",
                   Cut = "UI_ZeD_Hair_VerbCut", Style = "UI_ZeD_Hair_VerbStyle", Trim = "UI_ZeD_Hair_VerbTrim",
                   Apply = "UI_btn_apply", Remove = "UI_btn_remove" }

-- the parts the switch offers: Hair, Beard (not for a woman), Make Up (while make-up is carried or worn)
local function partsOf(st)
    local out = { "hair" }
    if not st.female then out[#out + 1] = "beard" end
    if st.hasMakeUp then out[#out + 1] = "makeup" end
    return out
end
HB.partsOf = partsOf

local function reasonFor(req)
    if req == "rs" then return getText("Tooltip_requireRazorOrScissors") end
    if req == "s" then return getText("Tooltip_RequireScissors") end
    if req == "gs" then return getText("Tooltip_requireHairGelOrHairSpray") end
    if req == "g" then return getText("Tooltip_requireHairGel") end
    if req == "sp" then return getText("Tooltip_requireHairSpray") end
    return nil
end

-- a hair row from a style name, its label, whether it can be done and its handler
local function hairRow(p, cur, name, label, ok, reason, run, kind)
    local female = p:isFemale()
    local hs = hairStyle(female, name)
    local attached = hs and hs:isAttachedHair() or false
    local req = (kind == "untie") and "none" or hairReq(name, attached)
    local grp
    if kind == "untie" or attached then grp = "Tie"
    elseif name == "Bald" then grp = "Shave"
    elseif req == "s" then grp = "Cut"
    else grp = "Style" end
    local verb = (kind == "untie") and "Untie" or grp
    return { key = "h:" .. tostring(kind) .. ":" .. tostring(name), part = "hair", style = name, label = label,
             ok = ok, reason = reason, run = run, req = req, grp = grp, verb = verb, kind = kind,
             level = hs and hs:getLevel() or 0, attached = attached }
end

local function beardRow(name, label, ok, reason, run)
    local shave = (name == nil or name == "")
    local grp = shave and "Shave" or "Trim"
    return { key = "b:" .. tostring(name or ""), part = "beard", style = name or "", label = label, ok = ok,
             reason = reason, run = run, req = "rs", grp = grp, verb = shave and "Shave" or "Trim", kind = "beard" }
end

-- the styles the game's own menu offers from here (for the hair mods' tag)
local function vanillaSet(p, cur)
    local set = {}
    if not cur then return set end
    for _, hs in ipairs(allHair(p:isFemale())) do
        if not hs:isAttachedHair() and not hs:isNoChoose() and hs:getLevel() < cur:getLevel() then set[hs:getName()] = true end
    end
    local tc = cur:getTrimChoices()
    for i = 0, tc:size() - 1 do set[tc:get(i)] = true end
    return set
end

-- the game's "... into %1" wording; a mod that rewords the key without the %1 (Improved Hair Menu
-- makes ContextMenu_TieHair its "Tie Hair" heading) still gets the style named
local function intoLabel(key, word)
    local s = getText(key, word)
    if not string.find(s, word, 1, true) then s = s .. ": " .. word end
    return s
end

-- the picture-window entries of Improved Hair Menu / NeatUI Hairstyler: one list per option
local function isPicList(o)
    return type(o.param1) == "table" and o.param1[1] ~= nil and type(o.param1[1]) == "table" and o.param1[1].id ~= nil
end
local function reqsOk(r)
    if r == nil then return true end
    local any, okAny = false, false
    for _, v in pairs(r) do any = true; if v then okAny = true end end
    return (not any) or okAny
end

local function buildRows(win, p, part)
    local st = win._hb
    local female = p:isFemale()
    local hv = p:getHumanVisual()
    local rows, pics = {}, {}
    if part == "hair" then
        local cur = hairStyle(female, hv:getHairModel())
        local opts = harvest(p, "hair")
        local vset = HB.spongieOn() and vanillaSet(p, cur) or nil
        local untieWord = getText("ContextMenu_UntieHair")
        for _, o in ipairs(opts) do
            local nm = tostring(o.name or "")
            if o.debug or nm:sub(1, 7) == "[DEBUG]" then
                -- the game's debug grow options stay out
            elseif isPicList(o) then
                pics[#pics + 1] = o
                -- (the picture mods' Tie entry lists attached styles only)
                local first = o.param1[1] and hairStyle(female, o.param1[1].id)
                local tie = first ~= nil and first:isAttachedHair()
                for _, e in ipairs(o.param1) do
                    local id, t = e.id, e.actionTime or (tie and 100 or 300)
                    local label
                    if tie then label = intoLabel("ContextMenu_TieHair", hairWord(id))
                    elseif id == "Bald" then label = getText("ContextMenu_ShaveHair")
                    else label = intoLabel("ContextMenu_CutHairFor", hairWord(id)) end
                    local hs = hairStyle(female, id)
                    local req = hairReq(id, hs and hs:isAttachedHair())
                    local ok = reqsOk(e.requirements)
                    local r = hairRow(p, cur, id, label, ok, (not ok) and reasonFor(req) or nil,
                        function(pl) cutVia(pl, id, t) end, tie and "tie" or "cut")
                    rows[#rows + 1] = r
                end
            elseif type(o.onSelect) == "function" then
                local style = o.param1
                local kind = (nm == untieWord) and "untie" or "cut"
                local hs = hairStyle(female, style)
                if kind == "cut" and hs and hs:isAttachedHair() then kind = "tie" end
                local reason = o.reason or (o.notAvailable and o.toolTip and o.toolTip.description) or nil
                local r = hairRow(p, cur, style, nm, not o.notAvailable, reason,
                    function() runOption(o) end, kind)
                if vset and kind == "cut" and style and not vset[style] then r.mod = "SpnHairAPI" end
                rows[#rows + 1] = r
            end
        end
    else
        local opts = harvest(p, "beard")
        for _, o in ipairs(opts) do
            local nm = tostring(o.name or "")
            if o.debug or nm:sub(1, 7) == "[DEBUG]" then
            elseif isPicList(o) then
                pics[#pics + 1] = o
                for _, e in ipairs(o.param1) do
                    local id = e.id or ""
                    local label = (id == "") and getText("ContextMenu_TrimBeard") or intoLabel("ContextMenu_TrimBeard_For", beardWord(id))
                    local ok = reqsOk(e.requirements)
                    local r = beardRow(id, label, ok, (not ok) and reasonFor("rs") or nil,
                        function(pl) trimVia(pl, id) end)
                    rows[#rows + 1] = r
                end
            elseif type(o.onSelect) == "function" then
                local reason = o.reason or (o.notAvailable and o.toolTip and o.toolTip.description) or nil
                rows[#rows + 1] = beardRow(o.param1, nm, not o.notAvailable, reason,
                    function() runOption(o) end)
            end
        end
    end
    -- grouped in GROUPS' order above, the game's order inside each group; one row per style
    local seen, out = {}, {}
    for _, g in ipairs(GROUPS) do
        for _, r in ipairs(rows) do
            if r.grp == g and not seen[r.key] then seen[r.key] = true; out[#out + 1] = r end
        end
    end
    return out, pics
end

-- what the game would not offer from here, and why
local function outRows(p, part, rows)
    local out = {}
    if part == "makeup" then return out end   -- (a spot the make-up cannot do is not a style out of reach)
    local inList = {}
    for _, r in ipairs(rows) do if r.style then inList[r.style] = true end end
    if part == "hair" then
        local female = p:isFemale()
        local hv = p:getHumanVisual()
        if hv:getNonAttachedHair() then return out end
        local cur = hairStyle(female, hv:getHairModel())
        local curLevel = cur and cur:getLevel() or 0
        local curName = cur and cur:getName() or ""
        local list = {}
        for _, hs in ipairs(allHair(female)) do
            local n = hs:getName()
            if n ~= "" and not hs:isAttachedHair() and not hs:isNoChoose() and hs:getLevel() > 0 and n ~= curName and not inList[n] then
                list[#list + 1] = hs
            end
        end
        -- (each style's word is looked up once, not at every comparison)
        local word = {}
        for _, hs in ipairs(list) do word[hs] = hairWord(hs:getName()) end
        table.sort(list, function(a, b) return word[a] < word[b] end)
        for _, hs in ipairs(list) do
            local n, lv = hs:getName(), hs:getLevel()
            local short = lv > curLevel or curLevel == 0
            out[#out + 1] = { key = "o:" .. n, part = "hair", style = n, label = hairWord(n), out = true,
                why = short and tr("UI_ZeD_Hair_TooShortHair" .. math.max(1, math.min(3, lv))) or tr("UI_ZeD_Hair_NotFromHair", hairWord(curName)),
                tag = short and tr("UI_ZeD_Hair_TagTooShort") or tr("UI_ZeD_Hair_TagNotFromHair") }
        end
    else
        local bs = getBeardStylesInstance()
        local cur = bs:FindStyle(p:getHumanVisual():getBeardModel())
        local curLevel = cur and cur:getLevel() or 0
        local curName = cur and cur:getName() or ""
        local all = bs:getAllStyles()
        for i = 0, all:size() - 1 do
            local s = all:get(i)
            local n, lv = s:getName(), s:getLevel()
            if n ~= "" and n ~= curName and not inList[n] then
                local short = lv > curLevel or curLevel == 0
                out[#out + 1] = { key = "ob:" .. n, part = "beard", style = n, label = beardWord(n), out = true,
                    why = short and tr("UI_ZeD_Hair_TooShortBeard" .. math.max(1, math.min(3, lv))) or tr("UI_ZeD_Hair_NotFromBeard", beardWord(curName)),
                    tag = short and tr("UI_ZeD_Hair_TagTooShort") or tr("UI_ZeD_Hair_TagNotFromBeard") }
            end
        end
    end
    return out
end

-- ---------------------------------------------------------------------------
-- state
-- ---------------------------------------------------------------------------
local function state(win)
    local st = win._hb
    if not st then
        st = { part = "hair", sel = nil, tick = 999, rows = {}, out = {}, pics = {},
               counts = { hair = 0, beard = 0 }, zones = {}, els = {} }
        win._hb = st
    end
    return st
end

-- What the game's hair and beard menus go by, in one string: while it holds, a read of them would give the same rows
-- (who, the sex, the hair and beard now, which tools are carried, the words). nil with a hair mod on (its own rules).
local function readKey(st, p)
    local ep = ZeD.Text.wordsEpoch()
    if not ep or HB.spongieOn() or HB.picturesMod() then return nil end
    local hv, tl = p:getHumanVisual(), st.tools
    return tostring(ep) .. "|" .. tostring(st.female) .. "|" .. tostring(hv:getHairModel()) .. "|" .. (st.female and "" or tostring(hv:getBeardModel()))
        .. "|" .. tostring(p:getVisual():getNonAttachedHair()) .. "|" .. tostring(tl.razor ~= nil) .. tostring(tl.scissors ~= nil)
        .. tostring(tl.gel ~= nil) .. tostring(tl.spray ~= nil) .. tostring(tl.hairdo ~= nil)
end

-- Reading the menus is the section's one heavy frame (every style sorted and looked up), so a read whose answer cannot
-- have changed keeps the last one's rows; every fourth is made all the same. (tab speed, Dec 10 2026)
-- (Dec 22 2026: not while both menus are the game's own functions: all they go by is in readKey, so the fourth read
-- was the same heavy frame every two seconds for the same rows. Behind another mod's menu it stays.)
local READ_KEEP = 3
local GAME_HAIR, GAME_BEARD = ISCharacterScreen and ISCharacterScreen.hairMenu, ISCharacterScreen and ISCharacterScreen.beardMenu
local _own = {}   -- a menu function -> true: the game's own (asked once a function)
local function ownMenus()
    local C, SA = ISCharacterScreen, ZeD.StepAside
    if not (C and SA and SA.ownerOfFn and GAME_HAIR and GAME_BEARD) then return false end
    if C.hairMenu ~= GAME_HAIR or C.beardMenu ~= GAME_BEARD then return false end
    for _, fn in ipairs({ GAME_HAIR, GAME_BEARD }) do
        if _own[fn] == nil then _own[fn] = SA.ownerOfFn(fn) == nil end   -- (a mod that loads before ZeD has its own here)
        if not _own[fn] then return false end
    end
    return true
end
local function refresh(win, st, p, force)
    local now = getTimestampMs()
    st.tick = (st.tick or 0) + 1
    if not force and st.player == p and st.readAt and now >= st.readAt and now - st.readAt < (ZeD.Refresh and ZeD.Refresh.ms(READ_MS) or READ_MS) then return end
    st.tick, st.readAt = 0, now   -- (tick 0: the frame of a read, for placeFigures)
    local samePlayer = st.player == p
    st.player = p
    st.female = p:isFemale()
    st.tools = tools(p)
    local rk = readKey(st, p)
    local kept = (not force and samePlayer and rk ~= nil and rk == st.readKey and ((st.readKept or 0) < READ_KEEP or ownMenus())) and st.byPart or nil
    local hr, hp, br, bp
    if kept then
        st.readKept = (st.readKept or 0) + 1
        hr, hp, br, bp = kept.hair.rows, kept.hair.pics, kept.beard.rows, kept.beard.pics
    else
        st.readKept, st.readKey = 0, rk
        hr, hp = buildRows(win, p, "hair")
        br, bp = {}, {}
        if not st.female then br, bp = buildRows(win, p, "beard") end
    end
    local mr = {}
    local okM, rowsM = pcall(ZeD.MakeUp.rows, p, st.mkPrefer)
    if okM then mr = rowsM else ZeD.logOnce("makeup rows", rowsM) end
    st.hasMakeUp = #mr > 0
    if (st.female and st.part == "beard") or (st.part == "makeup" and not st.hasMakeUp) then st.part = "hair" end
    st.counts = { hair = #hr, beard = #br, makeup = #mr }
    st.byPart = { hair = { rows = hr, pics = hp }, beard = { rows = br, pics = bp }, makeup = { rows = mr, pics = {} } }
    local cur = st.byPart[st.part]
    local sameRows = kept ~= nil and st.rows == cur.rows and st.part ~= "makeup" and st.outPart == st.part
    st.rows, st.pics = cur.rows, cur.pics
    if not sameRows then st.out, st.outPart = outRows(p, st.part, st.rows), st.part end
    -- a picked row that is gone (the hair changed) is let go
    if st.sel then
        local keep = false
        for _, r in ipairs(st.rows) do if r.key == st.sel then keep = true end end
        for _, r in ipairs(st.out) do if r.key == st.sel then keep = true end end
        if not keep then st.sel = nil end
    end
end

local function findRow(st, key)
    if not key then return nil end
    for _, r in ipairs(st.rows or {}) do if r.key == key then return r end end
    for _, r in ipairs(st.out or {}) do if r.key == key then return r end end
    return nil
end

function HB.setPart(win, part)
    local st = state(win)
    if (st.female and part == "beard") or (part == "makeup" and not st.hasMakeUp) then part = "hair" end
    if st.part == part then return end
    st.part, st.sel = part, nil
    if st.byPart then
        st.rows, st.pics = st.byPart[part].rows, st.byPart[part].pics
        if st.player then st.out, st.outPart = outRows(st.player, part, st.rows), part end
    end
end

--- The make-up item's Make Up option (ZeD_MakeUp.open): this section on its make-up part, that item's spots first, and
--- the Identity tab scrolled to it (IdentityTab asks HB.takeScroll).
function HB.showMakeUp(win, item)
    local st = state(win)
    st.mkPrefer = item
    st.readAt = nil   -- (the rows again now, with that item first)
    st.hasMakeUp = true
    st.part, st.sel, st.done = "makeup", nil, nil
    st.wantScroll = true
end
--- True once after HB.showMakeUp: the Identity tab then scrolls this section into view.
function HB.takeScroll(win)
    local st = win._hb
    if not (st and st.wantScroll) then return false end
    st.wantScroll = nil
    return true
end

-- ---------------------------------------------------------------------------
-- doing it
-- ---------------------------------------------------------------------------
local function queueHas(p)
    return ISTimedActionQueue.hasActionType(p, "ISCutHair") or ISTimedActionQueue.hasActionType(p, "ISTrimBeard")
        or ISTimedActionQueue.hasActionType(p, "ISApplyMakeUp")
end

function HB.run(win, key)
    local st = state(win)
    local p = win._playerObj
    local r = findRow(st, key or st.sel)
    if not (p and r) or r.out or not r.ok or st.busy then return false end
    -- (was: the look before it, so the end can tell a cut from one that was stopped. Read before the run: an option a hair mod
    -- put in the menu may change the look at once)
    local hv = p:getHumanVisual()
    local was
    if r.part == "beard" then was = hv:getBeardModel() elseif r.part == "hair" then was = hv:getHairModel() end
    local ok, err = pcall(r.run, p)
    if not ok then ZeD.logOnce("hairbeard run", err); return false end
    if r.instant then
        -- (taking make-up off is the game window's own step, not a timed action: done at once)
        st.busy, st.sel = nil, nil
        st.done = tr("UI_ZeD_Hair_DoneMakeUpOff", r.label)
        refresh(win, st, p, true)
        pcall(function() ZeD.uiSound("UIActivateButton") end)
        return true
    end
    st.busy = { verb = r.verb, part = r.part, t0 = getTimestampMs(), label = r.label, was = was, wear = r.mk and r.mk.wear }
    st.done, st.sel = nil, nil
    pcall(function() ZeD.uiSound("UIActivateButton") end)
    return true
end

function HB.stop(win)
    local p = win._playerObj
    local b = win._hb and win._hb.busy
    if b then b.stopped = true end
    if p then pcall(ISTimedActionQueue.clear, p) end
end

-- did what b queued really happen: the hair or beard is another one, the make-up is worn
local function didIt(b, p, hv)
    if b.part == "makeup" then
        for _, w in ipairs(ZeD.MakeUp.worn(p)) do if w.item:getFullType() == b.wear then return true end end
        return false
    end
    if b.part == "beard" then return hv:getBeardModel() ~= b.was end
    return hv:getHairModel() ~= b.was
end

local function watchBusy(win, st, p)
    local b = st.busy
    if not b then return end
    if queueHas(p) then b.seen = true; return end
    -- the hat's unequip runs first: wait up to a few seconds for the cut to be queued (make-up's action is one
    -- tick long and comes first: a moment is enough). Stop while the hat comes off empties the queue: no cut is coming
    if not b.seen and not b.stopped and getTimestampMs() - b.t0 < ((b.part == "makeup") and 400 or 3000) then return end
    local hv = p:getHumanVisual()
    local did = didIt(b, p, hv)
    -- (on a server the new look arrives a moment after the action ends)
    if not did and not b.stopped and isClient() then
        b.endAt = b.endAt or getTimestampMs()
        if getTimestampMs() - b.endAt < 2000 then return end
    end
    st.busy = nil
    -- (stopped, or knocked off by a move or a hit: nothing changed, so nothing is said to be done. QA's hunt c28-B3, Dec 22 2026)
    if not did then
        st.done = nil
    elseif b.part == "makeup" then
        st.done = tr("UI_ZeD_Hair_DoneMakeUp", b.label or "")
    elseif b.part == "beard" then
        local bs = getBeardStylesInstance():FindStyle(hv:getBeardModel())
        st.done = tr("UI_ZeD_Hair_DoneBeard", beardWord(bs and bs:getName() or ""))
    else
        st.done = tr("UI_ZeD_Hair_DoneHair", hairWord(hv:getHairModel()))
    end
    win._identityCache = nil   -- the license's Hair style / Facial hair lines follow at once
    refresh(win, st, p, true)
end

-- ---------------------------------------------------------------------------
-- AVATARS: the game's own 3D figure (ISUI3DModel, as its character creation and
-- hair menus use) for each style, the Now head and the After head. Each is the
-- player's own look (skin, body, hair colour, the clothes they wear minus what
-- covers the head) copied into a stand-in SurvivorDesc with the row's hair or
-- beard on it; the real character is never touched (the model copies the desc
-- when it is set). A 3D figure cannot sit in a stencilled panel, so the figures
-- are window children laid over the frames this section draws (a frame cut by
-- the view's edge shows the part of its figure inside the view: the figure's
-- own camera does the cut), from a small pool that grows to what shows. A layer
-- above them dims the greyed rows' figures. The figures go (removed from the
-- window) the first frame the section is not drawn.
-- ---------------------------------------------------------------------------
local AV_ZOOM, AV_YOFF = 17, -0.86            -- head and shoulders: hair rows, Now and After
local AV_ZOOM_BEARD, AV_YOFF_BEARD = 18.5, -0.83   -- beard rows: closer on the lower face, so the beard reads
local AV_DIR = IsoDirections.SE                -- hair: a slight turn, so ties and tails read and the face shows
local AV_DIR_BEARD = IsoDirections.S           -- beard: face on, so long hair does not hide it
-- The game's figure camera (UI3DModel, not isometric): an orthographic view 2 * (25 - zoom) / sqrt(2048)
-- world units tall, centred in the element, the figure moved by the y offset. A frame cut by the
-- view's edge gets a figure element only as tall as the part that shows, with the zoom and the
-- offset scaled so the figure stays where the whole frame would draw it: the cut is the camera's.
local AV_CAM, AV_S = 25, math.sqrt(2048)
local AV_MIN_H = 6                             -- a sliver shorter than this shows no figure
-- pool cap; new looks set per frame, and new figures made per frame (each builds a model: six at once was the frame that
-- hitched as the section opened, so the figures come two a frame, Dec 22 2026)
local AV_MAX, AV_DRESS_PER_FRAME, AV_MAKE_PER_FRAME = 40, 2, 2

local AV = { frame = 0, states = {} }          -- the UI frame count; every window state with figures
HB.AV = AV

local function colKey(c)
    if not c then return "-" end
    local ok, r, g, b = pcall(function() return c:getRedFloat(), c:getGreenFloat(), c:getBlueFloat() end)
    if not ok then return "-" end
    return string.format("%.3f,%.3f,%.3f", r, g, b)
end

-- what covers the hair or the beard (hats, hoods, masks, helmets, suit heads): left off the figure
local function coversHead(loc)
    local s = string.lower(tostring(loc or ""))
    return s:find("hat", 1, true) ~= nil or s:find("mask", 1, true) ~= nil or s:find("head", 1, true) ~= nil
        or s:find("helmet", 1, true) ~= nil
end

-- the look every figure shares (read with the rows): a change re-dresses them all
local function baseKeyOf(p)
    local hv = p:getHumanVisual()
    local parts = { tostring(p:isFemale()), tostring(hv:getSkinTextureIndex()), tostring(hv:getSkinTexture()),
                    colKey(hv:getHairColor()), colKey(hv:getBeardColor()), tostring(hv:getBodyHairIndex()) }
    local wi = p:getWornItems()
    for i = 0, wi:size() - 1 do
        local it = wi:getItemByIndex(i)
        if it then parts[#parts + 1] = tostring(it:getID()) end
    end
    return table.concat(parts, "|")
end

local function avState(st)
    local av = st.av
    if not av then
        -- (st.desc: the window's one stand-in. The game keeps every stand-in survivor made until the world is left, and
        -- each showing of the section made another)
        av = { pool = {}, want = 0, drawFrame = -10, veils = {}, desc = st.desc }
        st.av = av
    end
    return av
end

-- the stand-in: a copy of the player's visual and worn clothes (not what covers the head)
local function syncDesc(av, p, key)
    if av.descKey == key and av.desc then return end
    local d = av.desc
    if not d then d = SurvivorFactory.CreateSurvivor(); av.desc = d end
    d:setFemale(p:isFemale())
    d:getHumanVisual():copyFrom(p:getHumanVisual())
    local worn = d:getWornItems()
    worn:clear()
    local wi = p:getWornItems()
    for i = 0, wi:size() - 1 do
        local it = wi:getItemByIndex(i)
        local loc = it and wi:getLocation(it)
        if loc and not coversHead(loc) then worn:setItem(loc, it) end
    end
    av.descKey = key
end

local function setShown(m, on)
    if m:isVisible() ~= on then m:setVisible(on) end
    if m.javaObject:isVisible() ~= on then m.javaObject:setVisible(on) end
end

local function noMouse() return false end
local function makeModel()
    local m = ISUI3DModel:new(0, 0, 10, 10)
    m:initialise()
    m:instantiate()
    m:setState("idle")
    m:setDirection(AV_DIR)
    m:setIsometric(false)
    m:setDoRandomExtAnimations(false)
    m:setAnimateWhilePaused(true)
    m:setZoom(AV_ZOOM)
    m:setYOffset(AV_YOFF)
    m:setXOffset(0)
    -- the press, the wheel and the hover go through to the drawer below (its rows and scroll)
    m.javaObject:setConsumeMouseEvents(false)
    m.onMouseDown, m.onMouseUp, m.onMouseMove, m.onMouseWheel = noMouse, noMouse, noMouse, noMouse
    m.onMouseUpOutside, m.onMouseMoveOutside = noMouse, noMouse
    m.onRightMouseDown, m.onRightMouseUp = noMouse, noMouse   -- (B42.22: a handler that returns nothing takes the click)
    m._hbModel = true
    m:setVisible(false)
    m.javaObject:setVisible(false)
    return m
end

-- the layer over the figures (click-through): the veils over the greyed rows
local function makeLayer(win)
    local layer = ISPanel:new(0, 0, 10, 10)
    layer:initialise()
    layer:instantiate()
    layer.background = false
    layer.javaObject:setConsumeMouseEvents(false)
    layer.prerender = function() end
    layer.onMouseDown, layer.onMouseUp, layer.onMouseWheel, layer.onMouseMove = noMouse, noMouse, noMouse, noMouse
    layer.onRightMouseDown, layer.onRightMouseUp = noMouse, noMouse
    layer.render = function(self) HB.renderLayer(self, win) end
    layer._hbLayer = true
    layer:setVisible(false)
    return layer
end

-- every figure off (the window's frame, before the tab draws; the tab shows what it uses)
local function hideAll(av)
    for _, m in ipairs(av.pool) do setShown(m, false) end
    if av.layer and av.layer:isVisible() then av.layer:setVisible(false) end
end

-- the figures leave the window
local function release(win, st)
    local av = st.av
    if not av then return end
    for _, m in ipairs(av.pool) do
        setShown(m, false)
        pcall(function() win:removeChild(m) end)
    end
    if av.layer then pcall(function() win:removeChild(av.layer) end) end
    st.av = nil
    AV.states[st] = nil
end
HB.release = release

--- Every figure off. ZeD_CharacterWindow.extFrame calls it each frame before the tab draws;
--- the drawing then shows the figures it uses.
function HB.onWindowFrame(win)
    local st = win._hb
    if st and st.av then hideAll(st.av) end
end

-- before the UI draws: grow the pool to what the section asked for (a child added while the
-- window draws would upset its drawing), and release the figures of a section not drawn
local function preUI()
    AV.frame = AV.frame + 1
    for st, win in pairs(AV.states) do
        local av = st.av
        if not av or av.drawFrame < AV.frame - 1 then
            release(win, st)
        else
            local grew, made = false, 0
            while #av.pool < math.min(av.want, AV_MAX) and made < AV_MAKE_PER_FRAME do
                made = made + 1
                local m = makeModel()
                win:addChild(m)
                av.pool[#av.pool + 1] = m
                grew = true
            end
            if not av.layer then
                av.layer = makeLayer(win)
                win:addChild(av.layer)
            elseif grew then
                win:removeChild(av.layer)
                win:addChild(av.layer)
            end
        end
    end
end
Events.OnPreUIDraw.Add(preUI)


-- a figure over its frame: the whole frame, or the part of it inside the view (ct / cb: the
-- pixels cut at the top / bottom), framed by the camera as the whole frame would be
local function fitFigure(m, w, ox, oy)
    local z0 = w.close and AV_ZOOM_BEARD or AV_ZOOM
    local yo = w.close and AV_YOFF_BEARD or AV_YOFF
    local ct, cb = w.ct or 0, w.cb or 0
    local h = w.h - ct - cb
    local z = z0
    if ct > 0 or cb > 0 then
        local size = AV_CAM - z0
        z = AV_CAM - size * h / w.h
        yo = yo + (ct - cb) * size / (w.h * AV_S)
        if yo == 0 then yo = 0.0001 end   -- (0 means the game's own default offset)
    end
    if m._z ~= z then m:setZoom(z); m._z = z end
    if m._yo ~= yo then m:setYOffset(yo); m._yo = yo end
    m:setX(ox + w.x); m:setY(oy + w.y + ct)
    if m:getWidth() ~= w.w then m:setWidth(w.w) end
    if m:getHeight() ~= h then m:setHeight(h) end
    m._cut = ct + cb
end

-- the figure's pieces, for the Character view's hair and beard pictures (ZeD_MainMenuLooks.lua): a SurvivorDesc
-- answers getHumanVisual, getWornItems and isFemale as the player does
HB.AVM = { make = makeModel, fit = fitFigure, sync = syncDesc, shown = setShown, baseKey = baseKeyOf,
           dirHair = AV_DIR, dirBeard = AV_DIR_BEARD, minH = AV_MIN_H }

-- the stand-in wearing a make-up row's change for one figure (mk = { wear = fullType } or { off = fullType }); returns
-- how to put it back (the model copies the stand-in when it is set, so the change lasts only for that figure)
function HB.dressMakeUp(desc, mk)
    local worn = desc:getWornItems()
    if mk.wear then
        local it = ZeD.MakeUp.previewItem(mk.wear)
        local loc = it and it:getBodyLocation()
        if not loc then return nil end
        local prev = worn:getItem(loc)
        worn:setItem(loc, it)
        return function()
            if prev then worn:setItem(loc, prev) else worn:remove(it) end
        end
    elseif mk.off then
        for i = 0, worn:size() - 1 do
            local it = worn:getItemByIndex(i)
            if it and it:getFullType() == mk.off then
                local loc = worn:getLocation(it)
                worn:remove(it)
                return function() worn:setItem(loc, it) end
            end
        end
    end
    return nil
end

-- this frame's figures: wants = { { id, x, y, w, h, hair, beard, dim, face, close, ct, cb, mk } } in the panel's coordinates
local function placeFigures(panel, win, st, wants)
    local av = avState(st)
    local p = win._playerObj
    AV.states[st] = win
    av.drawFrame = AV.frame
    av.veils = {}
    if not p then return end
    -- (with the rows: refresh() has just read when its tick is 0)
    if not st.baseKey or st.tick == 0 then st.baseKey = baseKeyOf(p) end
    syncDesc(av, p, st.baseKey)
    st.desc = av.desc
    local ox, oy = panel:getX(), panel:getY()
    for _, m in ipairs(av.pool) do m._use = nil end
    -- a figure already wearing a wanted look keeps it
    local need = {}
    for _, w in ipairs(wants) do
        w.look = (st.baseKey or "") .. "#" .. w.hair .. "/" .. w.beard .. (w.face and "@S" or "")
            .. (w.mk and ("+" .. tostring(w.mk.wear) .. "-" .. tostring(w.mk.off)) or "")
        for _, m in ipairs(av.pool) do
            if not m._use and m._look == w.look then m._use = w; w.m = m; break end
        end
        if not w.m then need[#need + 1] = w end
    end
    -- the rest take a free figure (a few new looks a frame: each builds a model)
    local dressed = 0
    local hv = av.desc:getHumanVisual()
    for _, w in ipairs(need) do
        if dressed >= AV_DRESS_PER_FRAME then break end
        local free
        for _, m in ipairs(av.pool) do if not m._use then free = m; break end end
        if not free then break end
        hv:setHairModel(w.hair)
        if not st.female then hv:setBeardModel(w.beard) end
        local undo = w.mk and HB.dressMakeUp(av.desc, w.mk) or nil
        free:setSurvivorDesc(av.desc)
        if undo then undo() end
        free:setDirection(w.face and AV_DIR_BEARD or AV_DIR)
        free._look, free._use, w.m = w.look, w, free
        dressed = dressed + 1
    end
    av.want = #wants
    for _, w in ipairs(wants) do
        local m = w.m
        if m then
            m._id = w.id
            fitFigure(m, w, ox, oy)
            setShown(m, true)
            if w.dim then av.veils[#av.veils + 1] = w end
        end
    end
    for _, m in ipairs(av.pool) do if not m._use then m._id = nil; setShown(m, false) end end
    local layer = av.layer
    if layer then
        layer:setX(ox); layer:setY(oy)
        if layer:getWidth() ~= panel:getWidth() then layer:setWidth(panel:getWidth()) end
        if layer:getHeight() ~= panel:getHeight() then layer:setHeight(panel:getHeight()) end
        if not layer:isVisible() then layer:setVisible(true) end
    end
end

-- the figures showing now, for the test script: { id, model, x, y, w, h, look, cut, zoom, yoff }
-- in window coordinates
function HB.figures(win)
    local st = win and win._hb
    local out = {}
    local av = st and st.av
    if not av then return out end
    for _, m in ipairs(av.pool) do
        if m._id and m:isVisible() and m.javaObject:isVisible() then
            out[#out + 1] = { id = m._id, model = m, x = m:getX(), y = m:getY(), w = m:getWidth(), h = m:getHeight(), look = m._look, cut = m._cut or 0, zoom = m._z, yoff = m._yo }
        end
    end
    return out
end
-- how many figures the pool holds (for the test script too)
function HB.poolSize(win)
    local st = win and win._hb
    return (st and st.av) and #st.av.pool or 0
end

-- the frame behind a figure (drawn on the drawer, under the figure): hard corners, live tokens
local function drawFrame(panel, x, y, w, h)
    local T = ZeD.T
    local s3, bs = T.surf3, T.borderS
    panel:drawRect(x, y, w, h, s3.a or 1, s3.r, s3.g, s3.b)
    panel:drawRectBorder(x, y, w, h, bs.a or 1, bs.r, bs.g, bs.b)
end

-- the layer: veils over the greyed rows' figures (the disabled look: the figure at T.disabledAlpha)
function HB.renderLayer(layer, win)
    local st = win._hb
    local av = st and st.av
    if not av then return end
    local T = ZeD.T
    local clip = av.clip
    if clip then layer:setStencilRect(clip.x, clip.y, clip.w, clip.h) end
    local db = T.drawerBg
    local veilA = 1 - T.disabledAlpha
    for _, w in ipairs(av.veils) do
        layer:drawRect(w.x + 1, w.y + 1, w.w - 2, w.h - 2, veilA, db.r, db.g, db.b)
    end
    if clip then layer:clearStencilRect() end
end

-- what a head looks like now, or after a row
local function headLook(st, p, sel)
    local hv = p:getHumanVisual()
    local h, b = hv:getHairModel() or "", st.female and "" or (hv:getBeardModel() or "")
    if sel then
        if sel.part == "beard" then b = sel.style or "" elseif sel.part == "hair" then h = sel.style or "" end
    end
    return h, b
end

-- the hair colour's swatch on the Now lines
local function colOf(c, fb)
    if not c then return fb end
    local ok, r, g, b = pcall(function() return c:getRedFloat(), c:getGreenFloat(), c:getBlueFloat() end)
    if ok and r then return { r = r, g = g, b = b } end
    return fb
end

-- ---------------------------------------------------------------------------
-- LAYOUT (content coordinates from the section's top; x from its left)
-- ---------------------------------------------------------------------------
local function add(L, it) L.items[#L.items + 1] = it; return it end

local DS = ZeD.Disclose

-- the controller's mark options for the element with this id (the focused window, the
-- controller in use, that element), or nil
local _focusOpts = {}
local function focusOf(win, id)
    local Fo = ZeD.Input and ZeD.Input.Focus
    if Fo and Fo.isFocused and Fo.isFocused(win, nil, id) then
        _focusOpts.win = win
        return _focusOpts
    end
    return nil
end

-- a row is as tall as its figure frame and the frame's inset (the list row height is
-- the floor: a Large text size grows the token, not the figure)
local function rowHeight()
    local T = ZeD.T
    return math.max(T.rowH, T.px(THUMB) + 2 * T.px(THUMB_PAD))
end

-- the Hair | Beard radio row's height (Cut sits at its right, so the row is as tall as a button)
local function partsHeight()
    return math.max(math.max(ZeD.Atoms.radioSize(), F(2)) + ZeD.T.px(8), ZeD.T.buttonH)
end

-- Cut's width: the widest of its words (Stop and every verb in CUT_WORDS), so
-- the button keeps its size as the pick changes
local CUT_WORDS = { "Cut", "Trim", "Style", "Shave", "Tie", "Untie", "Apply", "Remove" }
local function cutW()
    local M = ZeD.Molecules
    local w = M.buttonW(tr("UI_ZeD_Hair_Stop"))
    for _, v in ipairs(CUT_WORDS) do w = math.max(w, M.buttonW(tr(VERB_KEY[v]))) end
    return w
end

-- what the line under the switch reserves: the status words and, under them, the row's NEEDS
-- line or the busy bar (a fixed height, so a pick does not move the rows under the pointer)
local function cutLineHeight()
    return F(2) + ZeD.T.px(3) + math.max(F(2), ZeD.T.fillBarH)
end

-- the key the folded row remembers its open / closed state under (one per part)
local function moreKey(st) return "hb:more:" .. tostring(st.part) end

-- The folded row opened or shut by the player (a press, or A on it): their choice holds from
-- then on, over the fold's own opening below (HB.layout).
local function toggleMore(st, key)
    DS.toggle(key)
    st.moreShut = st.moreShut or {}
    st.moreShut[key] = (not DS.isOpen(key)) or nil
    if st.moreAuto then st.moreAuto[key] = nil end
end

-- Which rows the list shows now and which the folded row keeps back, by ZeD setup's
-- "Hidden actions": a row the character can do shows; one that needs a tool, and a
-- style the hair is too short for, fold under one quiet row (or all show, greyed, or
-- are left out).
local function sortRows(st)
    local verbs = {}
    for _, r in ipairs(st.rows) do r.canDo = r.ok and true or false; verbs[#verbs + 1] = r end
    for _, r in ipairs(st.out) do r.canDo = false; verbs[#verbs + 1] = r end
    return DS.split(verbs)
end

-- The hidden actions the folded row speaks for: the verbs the character lacks a tool
-- for (Cut, Style, Shave, Trim), each with what it needs and what it would do; styles
-- the hair is too short for count as one more ("choose from more styles"). The folded
-- row (ZeD.Molecules.drawMoreRow) says "With scissors you could cut your hair." for
-- one and "3 more with the right things" for several.
local HINT_KEY = { Cut = "UI_ZeD_Hair_HintCut", Shave = "UI_ZeD_Hair_HintShave", Style = "UI_ZeD_Hair_HintStyle", Trim = "UI_ZeD_Hair_HintTrim" }
local function moreGroups(st, hidden)
    local groups, seen = {}, {}
    local outCount = 0
    for _, r in ipairs(hidden) do
        if r.out then
            outCount = outCount + 1
        elseif r.part == "makeup" then
            if not seen.makeup then
                seen.makeup = true
                local ok, mirror = pcall(getItemNameFromFullType, "Base.Mirror")
                groups[#groups + 1] = { needs = string.lower((ok and mirror) or "Mirror"), hint = tr("UI_ZeD_Hair_HintMakeUp") }
            end
        else
            local k = r.grp .. "|" .. tostring(r.req)
            if not seen[k] then
                seen[k] = true
                local hint = (r.grp == "Shave" and r.part == "beard") and tr("UI_ZeD_Hair_HintShaveBeard") or tr(HINT_KEY[r.grp] or "UI_ZeD_Hair_HintCut")
                groups[#groups + 1] = { needs = string.lower(toolWords(r.req)), hint = hint }
            end
        end
    end
    if outCount > 0 then
        groups[#groups + 1] = { needs = tr(st.part == "beard" and "UI_ZeD_Hair_NeedsLongerBeard" or "UI_ZeD_Hair_NeedsLongerHair"),
                                hint = tr("UI_ZeD_Hair_HintMoreStyles") }
    end
    return groups
end

--- Lays the section out for a width w: returns { items, h }, its pieces in content coordinates.
--- Also where the rows are read again (every READ_MS) and a running cut is watched.
function HB.layout(win, w)
    local T = ZeD.T
    local st = state(win)
    local p = win._playerObj
    local L = { items = {}, h = 0 }
    if not p then return L end
    refresh(win, st, p)
    watchBusy(win, st, p)
    -- (the last layout while what it was made from holds: the rows, the part, the fold, the width, the words and the
    -- theme. It was made again every frame, a table a row and the buttons' words measured: tab speed, Dec 10 2026)
    local ep, set = ZeD.Text.wordsEpoch(), DS.setting()
    local o = st.L
    if ep and o and o.k_ep == ep and o.k_T == T and o.k_w == w and o.k_rows == st.rows and o.k_out == st.out and o.k_part == st.part
        and o.k_set == set and o.k_open == DS.isOpen(moreKey(st)) and o.k_female == st.female and o.k_pics == st.pics then
        return o
    end
    local pad = T.sp.sm
    local cw = w - pad * 2
    local x, y = pad, T.px(12)
    -- the section head, as Identity's Traits has: 20u, sentence case, its content line under it
    add(L, { kind = "subh", text = tr("UI_ZeD_Hair_Section"), x = x, y = y, w = cw, h = T.px(20) })
    y = y + T.px(20) + T.sp.afterGroove
    local topH = math.max(T.px(HEAD_H) + T.px(3) + F(5), T.px(CUR_H) * (st.female and 2 or 3))
    add(L, { kind = "heads", x = x, y = y, w = cw, h = topH })
    y = y + topH + T.px(10)
    -- Hair | Beard at the left, Cut at the right of the same row (the verb button lives up here in
    -- the fold, not in a band at the card's foot), and under them the line Cut speaks through
    local ph = partsHeight()
    local cutw = cutW()
    add(L, { kind = "parts", x = x, y = y, w = cw - cutw - T.px(8), h = ph })
    add(L, { kind = "cut", x = x + cw - cutw, y = y, w = cutw, h = ph })
    y = y + ph + T.px(4)
    local clh = cutLineHeight()
    add(L, { kind = "cutline", x = x + T.px(8), y = y, w = cw - T.px(16), h = clh })
    y = y + clh + T.px(8)

    local shown, hidden = sortRows(st)
    local rh = rowHeight()
    local gh = T.px(GH_H)
    if #shown == 0 and #hidden == 0 then
        local text = (st.part == "beard" and tr("UI_ZeD_Hair_EmptyBeard")) or (st.part == "makeup" and tr("UI_ZeD_Hair_EmptyMakeUp"))
            or tr("UI_ZeD_Hair_EmptyHair")
        local lines = ZeD.Atoms.wrapText(text, T.fontF2, cw - T.px(16))
        local eh = #lines * (F(2) + T.px(2)) - T.px(2)
        add(L, { kind = "empty", text = text, x = x + T.px(8), y = y, w = cw - T.px(16), h = eh })
        y = y + eh
    end
    local lastGrp, odd = false, false
    for _, r in ipairs(shown) do
        if r.grp ~= lastGrp then
            lastGrp = r.grp
            if r.grp then
                local n = 0
                for _, q in ipairs(shown) do if q.grp == r.grp then n = n + 1 end end
                add(L, { kind = "gh", grp = r.grp, n = n, x = x, y = y, w = cw, h = gh })
                y = y + gh
            end
            odd = false
        end
        odd = not odd
        add(L, { kind = "row", row = r, odd = not odd, x = x, y = y, w = cw, h = rh })
        y = y + rh
    end
    if #hidden > 0 then
        local key = moreKey(st)
        -- With nothing the character can do now (no scissors, razor, gel or spray carried), the
        -- folded row would be the whole list: the switch counts the part's styles ("Hair (24)")
        -- and the line above asks to choose a row, yet none shows. So the fold opens by itself
        -- while nothing else shows (its rows grayed, each saying what it needs when picked) and
        -- shuts again once a row can be done. Opened or shut by the player, it stays as they left it;
        -- a shut holds only while nothing can be done: one made with rows showing (or kept until a
        -- row could be done) is let go, so losing every tool later opens the fold again instead of
        -- leaving "Hair (24)" over no rows.
        local auto = st.moreAuto
        if not auto then auto = {}; st.moreAuto = auto end
        if #shown == 0 then
            if not DS.isOpen(key) and not (st.moreShut and st.moreShut[key]) then
                DS.setOpen(key, true)
                auto[key] = true
            end
        else
            if st.moreShut then st.moreShut[key] = nil end
            if auto[key] then
                DS.setOpen(key, false)
                auto[key] = nil
            end
        end
        local groups = moreGroups(st, hidden)
        -- the row alone (the styles it keeps back open as rows below it, not as its own block)
        local mh = ZeD.Molecules.measureMoreRow(cw, groups, key, { closedOnly = true, inset = T.px(8) })
        add(L, { kind = "more", key = key, groups = groups, x = x, y = y, w = cw, h = mh })
        y = y + mh
        if DS.isOpen(key) then
            odd = false
            for _, r in ipairs(hidden) do
                odd = not odd
                add(L, { kind = "row", row = r, odd = not odd, x = x, y = y, w = cw, h = rh })
                y = y + rh
            end
        end
    end
    -- the hair mods
    local note
    local pm = HB.picturesMod()
    if pm and #(st.pics or {}) > 0 then
        note = tr("UI_ZeD_Hair_NotePictures", modName(pm))
    elseif st.part == "hair" and HB.spongieOn() then
        note = tr("UI_ZeD_Hair_NoteSpongie", modName("SpnHairAPI"))
    end
    if note then
        y = y + T.px(8)
        local lines = ZeD.Atoms.wrapText(note, T.fontF2, cw)
        local nh = #lines * (F(2) + T.px(2)) - T.px(2)
        add(L, { kind = "note", lines = lines, x = x, y = y, w = cw, h = nh })
        y = y + nh
    end
    L.h = y + T.sp.sm
    L.k_ep, L.k_T, L.k_w, L.k_rows, L.k_out, L.k_part = ep, T, w, st.rows, st.out, st.part
    L.k_set, L.k_open, L.k_female, L.k_pics = set, DS.isOpen(moreKey(st)), st.female, st.pics
    st.L = L
    return L
end

-- ---------------------------------------------------------------------------
-- DRAWING
-- ---------------------------------------------------------------------------

-- opts for a mod's tag (its name keeps its own capitals) and for the length meter (the framed strip)
local TAG_KEEP, SEG_FRAMED = { keepCase = true }, { framed = true }

-- the length meter: three cells (A.drawSegBar, framed) 10u tall
local function lenBar(panel, x, y, level)
    local T, A = ZeD.T, ZeD.Atoms
    local w, h = T.px(27), T.px(10)
    A.drawSegBar(panel, x, y, w, h, 3, level, T.text, nil, T.px(2), SEG_FRAMED)
    return w
end

-- a figure for this frame when any of its frame shows in the view (a frame cut by the view's
-- edge gets the part of the figure inside it: fitFigure)
local function want(wants, view, id, x, y, w, h, hair, beard, dim, face, close, mk)
    local fy0, fy1 = y + 1, y + h - 1
    local ct, cb = math.max(0, view.y0 - fy0), math.max(0, fy1 - view.y1)
    if (fy1 - fy0) - ct - cb < AV_MIN_H then return end
    wants[#wants + 1] = { id = id, x = x + 1, y = fy0, w = w - 2, h = h - 2, hair = hair or "", beard = beard or "",
                          dim = dim, face = face, close = close, ct = ct, cb = cb, mk = mk }
end

local function drawHeads(panel, win, st, it, y, wants, view)
    local T = ZeD.T
    local p = win._playerObj
    local hv = p:getHumanVisual()
    local bw, bh = T.px(HEAD_W), T.px(HEAD_H)
    local curHair, curBeard = hv:getHairModel(), (not st.female) and hv:getBeardModel() or ""
    drawFrame(panel, it.x, y, bw, bh)
    local nh, nb = headLook(st, p, nil)
    local face = st.part == "beard" or st.part == "makeup"
    want(wants, view, "now", it.x, y, bw, bh, nh, nb, false, face)
    local dim, tc = T.toneLo or T.textDim, T.text
    -- (QA's visual noise audit 40, Nov 20 2026: "Now" and "After" captioned two pictures the ">" already joins;
    -- gone. The rows at the right keep only the length bars: the card above names the style, the color and the
    -- facial hair, and a beard that is not there has no row.)
    local ax = it.x + bw + T.px(6)
    panel:drawText(">", ax, y + math.floor((bh - F(2)) / 2), dim.r, dim.g, dim.b, dim.a or 1, T.fontF2)
    local bx = ax + ZeD.TM:MeasureStringX(T.fontF2, ">") + T.px(6)
    local sel = findRow(st, st.sel)
    drawFrame(panel, bx, y, bw, bh)
    if sel and not sel.out then
        local h2, b2 = headLook(st, p, sel)
        want(wants, view, "after", bx, y, bw, bh, h2, b2, false, face, false, sel.mk)
    end
    -- what the character has now
    local cx = bx + bw + T.px(12)
    local cw = it.x + it.w - cx
    local female = st.female
    local cur = hairStyle(female, curHair)
    local rowsDef = {}
    local tiedTo = hv:getNonAttachedHair()
    local hv1 = hairWord(curHair)
    if tiedTo and cur and cur:isAttachedHair() then hv1 = hv1 .. " " .. tr("UI_ZeD_Hair_Tied", hairWord(tiedTo)) end
    rowsDef[#rowsDef + 1] = { getText("IGUI_char_HairStyle"), hv1, "len", cur and cur:getLevel() or 0 }
    if not female then
        local bs = getBeardStylesInstance():FindStyle(curBeard)
        if bs and (bs:getLevel() or 0) > 0 then
            rowsDef[#rowsDef + 1] = { getText("IGUI_char_BeardStyle"), beardWord(bs:getName() or ""), "len", bs:getLevel() }
        end
    end
    local rh = T.px(CUR_H)
    local ry = y + math.floor((it.h - rh * #rowsDef) / 2)
    local f1, f2 = T.fontF1, T.fontF2
    for i, d in ipairs(rowsDef) do
        local ty2 = ry + math.floor((rh - F(2)) / 2)
        local ty1 = ry + math.floor((rh - F(1)) / 2)
        panel:drawText(d[1], cx, ty1, dim.r, dim.g, dim.b, dim.a or 1, f1)
        local meta, mw = nil, 0
        if d[3] == "len" then
            meta = tr("UI_ZeD_Hair_Len" .. math.max(0, math.min(3, d[4])))
            mw = ZeD.TM:MeasureStringX(f1, meta) + T.px(6) + T.px(27)
        else
            meta = tr("UI_ZeD_Hair_GrowsBack")
            mw = ZeD.TM:MeasureStringX(f1, meta)
        end
        local vx = cx + T.px(CUR_K)
        local vx2 = vx
        if d[3] == "color" then
            local hc = colOf(hv:getHairColor(), { r = 0.23, g = 0.14, b = 0.09 })
            local sz = T.px(10)
            panel:drawRect(vx, ry + math.floor((rh - sz) / 2), sz, sz, 1, hc.r, hc.g, hc.b)
            panel:drawRectBorder(vx, ry + math.floor((rh - sz) / 2), sz, sz, T.borderS.a or 1, T.borderS.r, T.borderS.g, T.borderS.b)
            vx2 = vx + sz + T.px(5)
        end
        if d[3] ~= "len" then   -- (a length row: the bar and its word; the style's name is on the card above)
            local vw = cx + cw - mw - T.px(8) - vx2
            panel:drawText(ZeD.Atoms.truncateText(d[2], f2, vw), vx2, ty2, tc.r, tc.g, tc.b, tc.a or 1, f2)
        end
        local mx = cx + cw - mw
        if d[3] == "len" then
            local used = lenBar(panel, mx, ry + math.floor((rh - T.px(10)) / 2), d[4])
            panel:drawText(meta, mx + used + T.px(6), ty1, dim.r, dim.g, dim.b, dim.a or 1, f1)
        else
            panel:drawText(meta, mx, ty1, dim.r, dim.g, dim.b, dim.a or 1, f1)
        end
        if i < #rowsDef then
            local bd = T.border
            panel:drawRect(cx, ry + rh - T.px(1), cw, T.px(1), bd.a or 1, bd.r, bd.g, bd.b)
        end
        ry = ry + rh
    end
end

-- Hair | Beard: one System 7 radio button per part partsOf gives (Make Up joins while make-up is
-- carried or worn; no Beard for a woman), one of them on, each part's share of the row pressable
local function drawParts(panel, win, st, it, y, mx, my)
    local T, A = ZeD.T, ZeD.Atoms
    local halves = partsOf(st)
    local hw = math.floor(it.w / #halves)
    local rs = A.radioSize()
    local hv = T.hover
    local fo = focusOf(win, "hb:part")
    for i, part in ipairs(halves) do
        local hx = it.x + (i - 1) * hw
        local ww = (i == #halves) and (it.x + it.w - hx) or hw
        local on = st.part == part
        local hover = mx ~= nil and mx >= hx and mx < hx + ww and my >= y and my < y + it.h
        local word = (part == "hair" and getText("IGUI_char_HairStyle")) or (part == "beard" and getText("IGUI_char_BeardStyle"))
            or getText("IGUI_MakeUp")
        if hover then
            panel:drawRect(hx, y, ww, it.h, hv.a, hv.r, hv.g, hv.b)
            if ZeD.Help then ZeD.Help.set(win, tr("UI_ZeD_Hair_HelpPart", word)) end
        end
        local tc = T.text
        if fo and on and ZeD.Focus.mark(panel, hx, y, ww, it.h, fo) then tc = T.textOnFocus end
        A.drawRadio(panel, hx + T.px(8), y + math.floor((it.h - rs) / 2), on, { hover = hover })
        local label = tr("UI_ZeD_Hair_PartCount", word, st.counts[part] or 0)
        panel:drawText(A.truncateText(label, T.fontF2, ww - T.px(8) - rs - T.px(8) - T.px(6)),
            hx + T.px(8) + rs + T.px(8), y + math.floor((it.h - F(2)) / 2), tc.r, tc.g, tc.b, tc.a or 1, T.fontF2)
    end
end

-- what Cut says this frame (defined with the doing, below)
local stripState

-- Cut's button top and height in its row (row top y): the draw and the controller's stop share it,
-- so the stop is the button itself (not the whole, taller row) and cannot drift from the draw
local function cutBtnY(it, y)
    local bh = ZeD.T.buttonH
    return y + math.floor((it.h - bh) / 2), bh
end

-- Cut: the push button at the right of the Hair | Beard row. The verb of the picked row (Cut, Trim,
-- Style, Shave, Tie, Untie), greyed until a row can be done; Stop while the cut runs. st.btn keeps
-- the part of its rect inside the view (the click zone); st.cutRect its whole laid-out rect.
local _cutOpts = {}
local function drawCut(panel, win, st, it, y, mx, my, s, viewY, viewH)
    local by, bh = cutBtnY(it, y)
    local o = _cutOpts
    o.hover = mx ~= nil and mx >= it.x and mx < it.x + it.w and my >= by and my < by + bh
    o.disabled, o.focus, o.help, o.win = not s.canDo, focusOf(win, "hb:do"), s.help, win
    ZeD.Molecules.drawButton(panel, it.x, by, it.w, bh, s.label, s.stop and "default" or "primary", false, nil, o)
    local y0, y1 = math.max(viewY, by), math.min(viewY + viewH, by + bh)
    if y1 > y0 then
        local b = st.btnRect
        if not b then b = {}; st.btnRect = b end
        b.x, b.y, b.w, b.h, b.on, b.stop = it.x, y0, it.w, y1 - y0, s.canDo, s.stop and true or false
        st.btn = b
    end
end

-- the line under the switch: what the pick is (a square mark and the words), and under it what
-- it needs (a hollow square: the NEEDS line) or its notes, or the busy bar while the cut runs
local function drawCutLine(panel, it, y, s)
    local T, A = ZeD.T, ZeD.Atoms
    local sq = T.px(6)
    local x, w = it.x, it.w
    local f2h = F(2)
    if s.text and s.text ~= "" then
        local tx = x
        if s.color then
            A.drawStatusDot(panel, x, y + math.floor((f2h - sq) / 2), s.color, sq)
            tx = x + sq + T.px(6)
        end
        local tc = T.text
        panel:drawText(A.truncateText(s.text, T.fontF2, x + w - tx), tx, y, tc.r, tc.g, tc.b, tc.a or 1, T.fontF2)
    end
    local y2 = y + f2h + T.px(3)
    local h2 = math.max(f2h, T.fillBarH)
    if s.pct then
        -- the busy bar: the standard framed strip (a timed action: smooth)
        A.drawSmoothBar(panel, x, y2 + math.floor((h2 - T.fillBarH) / 2), w, s.pct, false, T.accent)
    elseif s.info then
        local tx = x
        local ty = y2 + math.floor((h2 - f2h) / 2)
        local tc = s.needs and T.text or T.textDim
        if s.needs then
            A.drawStatusHollow(panel, tx, ty + math.floor((f2h - sq) / 2), T.textDim, sq)
            tx = tx + sq + T.px(6)
        end
        panel:drawText(A.truncateText(s.info, T.fontF2, x + w - tx), tx, ty, tc.r, tc.g, tc.b, tc.a or 1, T.fontF2)
    end
end

-- a group's category row: "Cut (4)", not folding
local function drawGh(panel, win, st, it, y)
    ZeD.Molecules.drawCategoryRow(panel, it.x, y, it.w, tr(GROUP_KEY[it.grp]), it.n, true, { noArrow = true, inset = ZeD.T.px(8) })
end

-- the folded row: the library's, row only (opening it shows the styles themselves as
-- rows below, not the library's block of greyed buttons, so the layout sizes the row and
-- the rows under it before the frame draws)
local _moreOpts = { closedOnly = true }
local function drawMore(panel, win, st, it, y, mx, my)
    local T = ZeD.T
    local hover = mx ~= nil and mx >= it.x and mx < it.x + it.w and my >= y and my < y + it.h
    if hover and ZeD.Help then
        ZeD.Help.set(win, tr(DS.isOpen(it.key) and "UI_ZeD_Hair_HelpMoreOpen" or "UI_ZeD_Hair_HelpMore"))
    end
    local o = _moreOpts
    o.hover, o.focus, o.inset, o.win = hover, focusOf(win, "hb:more"), T.px(8), win
    ZeD.Molecules.drawMoreRow(panel, it.x, y, it.w, it.groups, it.key, o)
end

local function drawRow(panel, win, st, it, y, mx, my, wants, view)
    local T, A, M = ZeD.T, ZeD.Atoms, ZeD.Molecules
    local r = it.row
    local bd = T.border
    local sel = st.sel == r.key
    local hov = mx ~= nil and mx >= it.x and mx < it.x + it.w and my >= y and my < y + it.h
    if it.odd then local s = T.stripe; panel:drawRect(it.x, y, it.w, it.h, s.a or 1, s.r, s.g, s.b) end
    -- selected: the one accent wash; hover: the hover wash over it
    if sel then local ac = T.accent; panel:drawRect(it.x, y, it.w, it.h, T.selectionA or 0.30, ac.r, ac.g, ac.b) end
    if hov then
        local hv = T.hover
        panel:drawRect(it.x, y, it.w, it.h, hv.a, hv.r, hv.g, hv.b)
        if ZeD.Help then ZeD.Help.set(win, tr("UI_ZeD_Hair_HelpRow", r.label)) end
    end
    -- the controller's mark goes under the words; the words switch only when it is the wash
    local ink, dimInk = T.text, T.toneLo or T.textDim
    local swapped = false
    local fo = focusOf(win, "hb:row:" .. r.key)
    if fo and ZeD.Focus.mark(panel, it.x, y, it.w, it.h, fo) then ink, dimInk, swapped = T.textOnFocus, T.textOnFocus, true end
    panel:drawRect(it.x, y + it.h - T.px(1), it.w, T.px(1), bd.a or 1, bd.r, bd.g, bd.b)
    local greyed = r.out or not r.ok
    local nameA = (greyed and not swapped) and T.disabledAlpha or 1
    -- right side: the tool and its square, or the reason's tag
    local rx = it.x + it.w - T.px(8)
    local f1 = T.fontF1
    local ty1 = y + math.floor((it.h - F(1)) / 2)
    if r.out then
        local tw = A.tagW(r.tag)
        rx = rx - tw
        M.drawTag(panel, rx, y + math.floor((it.h - T.px(16)) / 2), r.tag, nil, { alpha = nameA })
    elseif r.tool then
        -- (a make-up row: the make-up it uses, carried: the filled square)
        local tw = ZeD.TM:MeasureStringX(f1, r.tool)
        rx = rx - tw
        panel:drawText(r.tool, rx, ty1, ink.r, ink.g, ink.b, (ink.a or 1) * nameA, f1)
        local dsz = T.px(6)
        rx = rx - T.px(6) - dsz
        A.drawStatusDot(panel, rx, y + math.floor((it.h - dsz) / 2), T.positive, dsz)
    elseif r.req ~= "none" then
        local words = toolWords(r.req)
        local tw = ZeD.TM:MeasureStringX(f1, words)
        rx = rx - tw
        panel:drawText(words, rx, ty1, ink.r, ink.g, ink.b, (ink.a or 1) * nameA, f1)
        local dsz = T.px(6)
        rx = rx - T.px(6) - dsz
        local dy = y + math.floor((it.h - dsz) / 2)
        if has(r.req, st.tools) then A.drawStatusDot(panel, rx, dy, T.positive, dsz)
        else A.drawStatusHollow(panel, rx, dy, dimInk, dsz) end
    end
    -- the hair mod's tag (its name's first word)
    if r.mod then
        local tag = modName(r.mod):match("^(%a+)") or r.mod
        local tw = A.tagW(tag, false, TAG_KEEP)
        rx = rx - T.px(8) - tw
        M.drawTag(panel, rx, y + math.floor((it.h - T.px(16)) / 2), tag, nil, TAG_KEEP)
    end
    -- the figure wearing this row's style, in its frame
    local ts, tp = T.px(THUMB), T.px(THUMB_PAD)
    local fx, fy = it.x + tp, y + math.floor((it.h - ts) / 2)
    drawFrame(panel, fx, fy, ts, ts)
    local h2, b2 = headLook(st, win._playerObj, r)
    want(wants, view, r.key, fx, fy, ts, ts, h2, b2, greyed and true or false, r.part ~= "hair", r.part == "beard", r.mk)
    local nx = fx + ts + T.px(10)
    local nw = rx - T.px(8) - nx
    panel:drawText(ZeD.Atoms.truncateText(r.label, T.fontF2, nw), nx, y + math.floor((it.h - F(2)) / 2),
        ink.r, ink.g, ink.b, (ink.a or 1) * nameA, T.fontF2)
end

--- Draws the laid-out section L on panel at (x, top), inside the view viewY..viewY + viewH, and
--- sets the 3D figures over the frames that show. Also keeps this frame's click zones.
HB._headOpts = {}   -- (the section head's draw options, kept: a frame makes no new table)
function HB.draw(panel, win, L, x, top, w, viewY, viewH)
    local T = ZeD.T
    local st = state(win)
    if not L or not win._playerObj then return end
    st.zones, st.top, st.x = {}, top, x
    st.btn = nil
    local cs = stripState(win)
    local mx, my = panel:getMouseX(), panel:getMouseY()
    local inView = mx >= x and mx < x + w and my >= viewY and my < viewY + viewH
    local Fo = ZeD.Input and ZeD.Input.Focus
    -- (the mouse's hover and cards go quiet while the controller's mark shows)
    if not inView or (Fo and Fo.cuesVisible and Fo.cuesVisible()) then mx, my = nil, nil end
    st.hover = nil
    local wants, view = {}, { y0 = viewY, y1 = viewY + viewH }
    for _, it in ipairs(L.items) do
        local y = top + it.y
        local ix = it.x + x
        local vis = y + (it.h or T.px(30)) >= viewY and y <= viewY + viewH
        local item = it
        if vis and ix ~= it.x then
            item = it.at   -- (the piece moved to this x: kept on it, the layout being kept too)
            if not item or item.x ~= ix then
                item = {}
                for k, v in pairs(it) do item[k] = v end
                item.x, item.at = ix, nil
                it.at = item
            end
        end
        local k = it.kind
        -- Cut's laid-out rect, in view or not (the controller's stop is this rect: HB.focusables)
        if k == "cut" then
            local by, bh = cutBtnY(it, y)
            local r = st.cutRect
            if not r then r = {}; st.cutRect = r end
            r.x, r.y, r.w, r.h = ix, by, it.w, bh
        end
        if vis then
            if k == "subh" then
                -- the one section style (design review D6): the tab fill's mono line, 20u, the
                -- content line under it; not folding, so no triangle
                local ho = HB._headOpts
                ho.noArrow, ho.inset, ho.h = true, 0, it.h or T.px(20)
                ZeD.Molecules.drawCategoryRow(panel, ix, y, it.w, it.text, nil, true, ho)
            elseif k == "heads" then drawHeads(panel, win, st, item, y, wants, view)
            elseif k == "parts" then drawParts(panel, win, st, item, y, mx, my)
            elseif k == "cut" then drawCut(panel, win, st, item, y, mx, my, cs, viewY, viewH)
            elseif k == "cutline" then drawCutLine(panel, item, y, cs)
            elseif k == "gh" then drawGh(panel, win, st, item, y)
            elseif k == "more" then drawMore(panel, win, st, item, y, mx, my)
            elseif k == "row" then drawRow(panel, win, st, item, y, mx, my, wants, view)
            elseif k == "empty" then
                ZeD.Molecules.drawEmptyLine(panel, ix, y, it.w, it.text)
            elseif k == "note" then
                local c = T.textDim
                for i, line in ipairs(it.lines) do
                    panel:drawText(line, ix, y + (i - 1) * (F(2) + T.px(2)), c.r, c.g, c.b, c.a or 1, T.fontF2)
                end
            end
        end
        -- click zones (only what shows) and the row under the mouse
        if (k == "row" or k == "more" or k == "parts") and vis then
            local zy0, zy1 = math.max(viewY, y), math.min(viewY + viewH, y + it.h)
            if zy1 > zy0 then
                st.zones[#st.zones + 1] = { x = ix, y = zy0, w = it.w, h = zy1 - zy0, item = it }
                if k == "row" and mx and mx >= ix and mx < ix + it.w and my >= zy0 and my < zy1 then
                    st.hover = { key = it.row.key, x = ix, y = y, w = it.w, h = it.h }
                end
            end
        end
    end
    -- the figures over the frames drawn this frame; the layer's veils stay inside the view
    placeFigures(panel, win, st, wants)
    if st.av then st.av.clip = { x = x, y = viewY, w = w, h = viewH } end
end

-- ---------------------------------------------------------------------------
-- Cut: what the picked row needs, and the button beside Hair | Beard (not a band at the card's
-- foot: the fold keeps its own controls). The line under the switch carries the
-- status words, the busy bar, the row's NEEDS line or its notes.
-- ---------------------------------------------------------------------------
local function itemName(it) return it and it:getDisplayName() or "" end

local function notesFor(st, p, r)
    local notes = {}
    if not r.ok then
        notes[#notes + 1] = r.reason or reasonFor(r.req) or ""
        return notes
    end
    local tl = st.tools
    if r.part == "makeup" then
        if r.toolItem then notes[#notes + 1] = tr("UI_ZeD_Hair_Uses", itemName(r.toolItem)) end
        return notes
    end
    if r.part == "hair" then
        local hat = p:getClothingItem_Head()
        if hat then notes[#notes + 1] = tr("UI_ZeD_Hair_HatOff", itemName(hat)) end
    end
    if r.req == "rs" then
        local t = (r.part == "beard") and (tl.razor or tl.scissors) or (tl.scissors or tl.razor)
        if t then notes[#notes + 1] = tr("UI_ZeD_Hair_ToHand", itemName(t)) end
    elseif r.req == "s" then
        if tl.scissors and not getDebug() then notes[#notes + 1] = tr("UI_ZeD_Hair_ToHand", itemName(tl.scissors)) end
    elseif r.req ~= "none" then
        local t = (r.req == "sp" and tl.spray) or (r.req == "g" and tl.gel) or tl.hairdo
        if t then notes[#notes + 1] = tr("UI_ZeD_Hair_Uses", itemName(t)) end
    else
        notes[#notes + 1] = tr("UI_ZeD_Hair_NoToolNeeded")
    end
    return notes
end

-- what Cut says this frame: { text, color } for the status words, info (the line under
-- them) with needs = a NEEDS line (hollow square) or plain notes, pct = the busy
-- bar, and the verb button's label and state
function stripState(win)
    local T = ZeD.T
    local st = state(win)
    local p = win._playerObj
    local s = { label = "", canDo = false }
    if not p then return s end
    if st.busy then
        local b = st.busy
        local key = (b.part == "makeup" and "UI_ZeD_Hair_BusyMakeUp") or (b.part == "beard") and "UI_ZeD_Hair_BusyTrim"
            or (b.verb == "Tie" and "UI_ZeD_Hair_BusyTie") or (b.verb == "Untie" and "UI_ZeD_Hair_BusyUntie") or "UI_ZeD_Hair_BusyCut"
        s.text, s.color = tr(key), T.accent
        local q = ISTimedActionQueue.getTimedActionQueue(p)
        local a = q and q.queue and q.queue[1]
        s.pct = 0
        if a and (a.Type == "ISCutHair" or a.Type == "ISTrimBeard" or a.Type == "ISApplyMakeUp") and a.getJobDelta then
            local ok, v = pcall(a.getJobDelta, a)
            if ok and v then s.pct = v end
        end
        s.stop, s.canDo = true, true
        s.label = tr("UI_ZeD_Hair_Stop")
        s.help = tr("UI_ZeD_Hair_HelpStop")
        return s
    end
    local r = findRow(st, st.sel)
    local verb = (st.part == "beard" and "Trim") or (st.part == "makeup" and "Apply") or "Cut"
    if not r then
        -- (QA's visual noise audit 40, Nov 20 2026: "Choose a row to see what it needs" sat beside a dimmed button
        -- under the rows it means; the strip stays empty until a row is picked)
        if st.done then s.text, s.color = st.done, T.positive end
    elseif r.out then
        s.text, s.info, s.needs = tr("UI_ZeD_Hair_OutTitleNA", r.label), r.why, true
    else
        s.text = r.label
        if r.mod then s.text = s.text .. " " .. tr("UI_ZeD_Hair_FromMod", modName(r.mod)) end
        verb, s.canDo = r.verb, r.ok
        if r.ok then
            s.color = T.positive
            s.info = table.concat(notesFor(st, p, r), " | ")
        else
            s.needs = true
            if r.req ~= "none" then
                s.info = DS.needsLine({ label = tr(VERB_KEY[r.verb] or "UI_ZeD_Hair_VerbCut"), needs = toolWords(r.req) })
            else
                s.info = r.reason or ""
            end
        end
    end
    s.label = tr(VERB_KEY[verb] or "UI_ZeD_Hair_VerbCut")
    s.help = s.canDo and s.info or nil
    if s.info == "" then s.info = nil end
    return s
end

-- ---------------------------------------------------------------------------
-- the hover card
-- ---------------------------------------------------------------------------
--- The shared detail card: this section's rows use it, and so do the Identity tab's traits and
--- the Traits tab that the Traits as Skills support adds. The mouse asks the window's overlay
--- for it (it appears after the shared pause); focused (the controller's focus) draws it at
--- once. Either way its balloon points at the element from beside it (rect = its place on panel).
--- body is a line of words, or a list of lines.
-- (Nov 14 2026, punch list 230, the director: a trait on the ID card showed the pad nothing. The focused one was
-- drawn at once on the drawer, where the window's later children covered it; it is asked of the window's overlay now,
-- as the pointer's is, and shows once the pad has rested on it: ZeD.Atoms' pad rule.)
local HB_SIDE = { side = "right" }
local HB_SIDE_PAD = { side = "right", pad = true }
function HB.hoverCard(panel, win, key, title, body, rect, focused)
    local lines = nil
    if type(body) == "table" then lines = body
    elseif body and body ~= "" then lines = { body } end
    local cards = win._hbCards
    if not cards then cards = {}; win._hbCards = cards end
    local card = cards[key]
    if not card or card.title ~= title or card._body ~= body then
        card = { title = title, lines = lines, side = "right", key = key, _body = body }
        cards[key] = card
    end
    ZeD.Atoms.requestDetailCard(win, key, card, panel, rect, focused and HB_SIDE_PAD or HB_SIDE)
end

--- The hover card for the row under the mouse: why it is out of reach (the game's own reason
--- where it gave one), or the tool it would use.
function HB.drawHints(panel, win)
    local st = state(win)
    local hv, focused = st.hover, false
    if not hv then
        -- (Nov 14 2026, punch list 230: the row the pad is on gets the same card, once the pad has rested on it)
        local F = ZeD.Input and ZeD.Input.Focus
        local el = F and F.liveElement and F.liveElement(win)
        local id = el and el.id
        if type(id) ~= "string" or id:sub(1, 7) ~= "hb:row:" then return end
        for _, z in ipairs(st.zones or {}) do
            if z.item and z.item.kind == "row" and "hb:row:" .. tostring(z.item.row.key) == id then
                local ph = st.padHv or {}
                st.padHv = ph
                ph.key, ph.x, ph.y, ph.w, ph.h = z.item.row.key, z.x, z.y, z.w, z.h
                hv, focused = ph, true
                break
            end
        end
        if not hv then return end
    end
    local r = findRow(st, hv.key)
    if not r then return end
    local body
    if r.out then body = r.why
    elseif not r.ok then body = r.reason or reasonFor(r.req)
    elseif r.toolItem then body = tr("UI_ZeD_Hair_Uses", itemName(r.toolItem))
    elseif r.part == "makeup" then body = nil
    elseif r.req == "none" then body = tr("UI_ZeD_Hair_NoToolNeeded")
    else
        local tl = st.tools
        local t = (r.req == "rs" and (tl.scissors or tl.razor)) or (r.req == "s" and tl.scissors)
            or (r.req == "sp" and tl.spray) or (r.req == "g" and tl.gel) or tl.hairdo
        body = t and tr("UI_ZeD_Hair_YouHave", itemName(t)) or nil
    end
    HB.hoverCard(panel, win, "hb:" .. hv.key, r.label, body, hv, focused)
end

-- ---------------------------------------------------------------------------
-- INPUT
-- ---------------------------------------------------------------------------
local function inRect(r, x, y) return r and x >= r.x and x < r.x + r.w and y >= r.y and y < r.y + r.h end

--- A click at (x, y) on the panel: Cut / Stop, a row (a second click lets it go), the folded
--- row, or a part of the Hair | Beard switch. True when the section took it.
function HB.onClick(win, x, y)
    local st = win._hb
    if not st then return false end
    if st.btn and inRect(st.btn, x, y) then
        if st.btn.stop then HB.stop(win) elseif st.btn.on then HB.run(win) end
        return true
    end
    for _, z in ipairs(st.zones or {}) do
        if inRect(z, x, y) then
            local it = z.item
            if it.kind == "row" then
                if st.sel == it.row.key then st.sel = nil else st.sel = it.row.key end   -- a second click un-picks (an and/or chain cannot yield nil, so the if/else)
                st.done = nil
            elseif it.kind == "more" then
                toggleMore(st, it.key)
            elseif it.kind == "parts" then
                local parts = partsOf(st)
                local i = math.floor((x - (it.x + st.x)) / (it.w / #parts)) + 1
                HB.setPart(win, parts[math.max(1, math.min(#parts, i))])
            end
            pcall(function() ZeD.uiSound("UIActivateButton") end)
            return true
        end
    end
    return false
end

--- The controller's stops: the Hair | Beard switch, Cut (Stop while it runs), each row, the folded row
--- (as laid out this frame; rows scrolled out of view keep their place for the d-pad's cone search).
function HB.focusables(win)
    local st = win._hb
    local L = st and st.L
    if not (L and st.top) then return {} end
    local out = {}
    for _, it in ipairs(L.items) do
        local y = st.top + it.y
        local x = it.x + (st.x or 0)
        local e
        if it.kind == "parts" then
            e = { id = "hb:part",
                dpadExits = true,   -- (its handler says false for Up / Down: the D-pad leaves)
                onDpadDir = function(w, el, dir)
                    local parts = partsOf(st)
                    local at = 1
                    for i, pt in ipairs(parts) do if pt == st.part then at = i end end
                    if dir == "left" and at > 1 then HB.setPart(w, parts[at - 1]); return true end
                    if dir == "right" and at < #parts then HB.setPart(w, parts[at + 1]); return true end
                    -- (punch list 228m (beta 19, Nov 16 2026): Left / Right stop at the switch's ends; they fell out of it)
                    if dir == "left" or dir == "right" then return true end
                    return false
                end,
                onActivate = function(w)
                    local parts = partsOf(st)
                    if #parts < 2 then return end
                    local at = 1
                    for i, pt in ipairs(parts) do if pt == st.part then at = i end end
                    HB.setPart(w, parts[at % #parts + 1])
                end }
        elseif it.kind == "cut" then
            -- Cut / Stop: A does what the button does (the picked row; Stop while the cut runs)
            e = { id = "hb:do",
                onActivate = function(w)
                    local s = stripState(w)
                    if s.stop then HB.stop(w) elseif s.canDo then HB.run(w) end
                end }
        elseif it.kind == "row" then
            local key = it.row.key
            e = { id = "hb:row:" .. key,
                onFocus = function() st.sel = key; st.done = nil end,
                onActivate = function(w)
                    st.sel = key
                    -- a cut begun from a row: focus goes to Cut (Stop while it runs), where it stays after
                    if HB.run(w, key) then
                        local Fo = ZeD.Input and ZeD.Input.Focus
                        if Fo and Fo.focusByIdSoon then Fo.focusByIdSoon(w, "charTabContent", "hb:do") end
                    end
                end }
        elseif it.kind == "more" then
            local key = it.key
            e = { id = "hb:more", onActivate = function() toggleMore(st, key) end }
        end
        if e then
            e.x, e.y, e.w, e.h, e.cy, e.hbStop = x, y, it.w, it.h, it.y, true
            -- Cut's stop is its button (the row is taller), where it is laid out even scrolled out
            -- of view; focusing it scrolls it into view (IdentityTab.followFocus)
            if it.kind == "cut" then e.y, e.h = cutBtnY(it, y) end
            e.onFocus = e.onFocus or function() end
            out[#out + 1] = e
        end
    end
    return out
end

--- What moves the stops: when this string changes, the window rebuilds the controller's list.
function HB.key(win)
    local st = win._hb
    if not st then return "" end
    return tostring(st.part) .. tostring(st.hasMakeUp) .. ":" .. tostring(DS.isOpen(moreKey(st))) .. ":" .. tostring(#(st.rows or {})) .. ":"
        .. tostring(#(st.out or {})) .. ":" .. tostring(st.busy ~= nil) .. ":" .. tostring(st.rows and st.rows[1] and st.rows[1].key)
        .. ":" .. DS.setting()
end

function HB.state(win) return state(win) end
