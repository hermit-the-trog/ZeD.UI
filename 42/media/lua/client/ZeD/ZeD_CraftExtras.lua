-- ZeD-UI/42/media/lua/client/ZeD/ZeD_CraftExtras.lua
-- ============================================================================
-- WHAT OTHER MODS ADD TO THE GAME'S CRAFTING AND BUILDING WINDOWS (client; Dec 10 2026, 1.2)
-- ZeD's Craft and Build tabs stand in for the game's windows, so what a mod put on those never showed. Three pieces:
--
--   a button    a mod adds to a recipe's header (ISWidgetTitleHeader): on ZeD's recipe card, in a row under the time
--               badge. The game's own header is made for the recipe, out of sight, the mod adds its button to it, and
--               a press (a click, or the controller's A) presses that button. No list of mods. A mod whose button is
--               on the window itself is offered by a support file: CX.add(id, read).
--   XP          with a mod on that writes a recipe's XP in the game's list (XP_MODS), the card says it too.
--   hidden      a recipe a mod takes out of the game's list (ISHandCraftPanel.refreshRecipeList) is not in ZeD's.
--               The game's own function is run once a game on a stand-in window, and what it leaves out is kept.
--   ingredients a mod brings to the game's window from somewhere else (ISHandCraftPanel.updateContainers, Useful
--               Pallets): the Craft tab counts them. A craft ZeD's own start refuses, for want of those or past its
--               count, the mod's start makes (ISEntityUI.HandcraftStartMultiple), and the most a batch makes is the
--               mod's where its Max says more (ISWidgetHandCraftControl.onButtonClick, Break Big Rocks).
--
-- Each is told by whose file the game's function is in now (ZeD.StepAside.ownerOfFn), asked once a game: with no such
-- mod that is all it costs. A mod's error is caught and said once; after FAILS of them it is left alone.
--
-- Test: ZeDUI/tools/qa/craft_extras_sim.lua
-- ============================================================================

require "ZeD/Tokens"
require "ZeD/Molecules"
require "ZeD/ZeD_StepAside"

ZeD = ZeD or {}
ZeD.CraftExtras = ZeD.CraftExtras or {}
local CX = ZeD.CraftExtras

local FAILS = 3
local MOST = 4        -- the most buttons on a card
local XP_MODS = { CraftingXPDisplay = true, IntuitiveCrafting = true, EURY_CRAFTING = true }

CX.sources = CX.sources or {}   -- support files' buttons, in order: { id =, read = }

local fails, said = {}, {}
-- (printed here: another mod's error does not count toward ZeD's safe mode)
local function failed(id, err)
    fails[id] = (fails[id] or 0) + 1
    if not said[id] then said[id] = true; print("[ZeD] CraftExtras: " .. tostring(id) .. ": " .. tostring(err)) end
end
local function off(id) return (fails[id] or 0) >= FAILS end

-- what is asked once a game
local modList, headerMod, xpOn, hidden
local function ownerOf(fn)
    modList = modList or ZeD.StepAside.mods()
    return ZeD.StepAside.ownerOfFn(fn, modList)
end

-- ---------------------------------------------------------------------------
-- the buttons
-- ---------------------------------------------------------------------------
local function words(s) return type(s) == "string" and s ~= "" and s or nil end
local function isTex(v)
    local t = type(v)
    if v == nil or t == "table" or t == "string" or t == "number" or t == "boolean" or t == "function" then return false end
    local ok, r = pcall(instanceof, v, "Texture")
    return ok and r == true
end
local NOT_ITS = { joypadTexture = true, textureBackground = true, textureOverride = true, iconRight = true }
-- the field a button keeps its picture in (its picture can change: read again when drawn)
local function picField(b)
    if isTex(b.image) then return "image" end
    local best
    for k, v in pairs(b) do
        if type(k) == "string" and not NOT_ITS[k] and isTex(v) and (not best or k < best) then best = k end
    end
    return best
end

-- the header a mod put buttons on, made for this recipe and never shown
local function headerButtons(recipe, playerObj)
    local out = {}
    local H = ISWidgetTitleHeader
    local h = H:new(0, 0, 10, 10, recipe, nil, nil, false)   -- (no player yet: the game's labels want its window's logic)
    h.showPropertyIcons = false
    h:initialise()
    h:instantiate()
    h.player = playerObj
    local list = {}
    for _, c in pairs(h.children or {}) do
        if type(c) == "table" and c.Type == "ISButton" and c ~= h.favouritesIcon and type(c.onclick) == "function" then list[#list + 1] = c end
    end
    table.sort(list, function(a, b) return (tonumber(a.ID) or 0) < (tonumber(b.ID) or 0) end)
    for _, c in ipairs(list) do
        local m = ownerOf(c.onclick) or headerMod
        local title = words(c.title)
        local pic = picField(c)
        out[#out + 1] = {
            src = "header", btn = c, pic = pic,
            label = title or (not pic and m.name) or nil,
            hint = words(c.tooltip) or title or m.name,
            press = function()
                local a = c.onClickArgs or {}
                c.onclick(c.target, c, a[1], a[2], a[3], a[4])
            end,
        }
    end
    return out
end

--- A support file's button: read(recipe, playerObj, prefix) gives { label =, hint =, press = fn } for a recipe, or nil.
--- prefix: "craft" or "build".
function CX.add(id, read)
    for _, s in ipairs(CX.sources) do if s.id == id then s.read = read; return end end
    CX.sources[#CX.sources + 1] = { id = id, read = read }
end

local kept = {}   -- [player number .. prefix] = { recipe, list, who }
--- The mods' buttons for this recipe (kept until another recipe is asked for); nil when there are none.
function CX.buttons(recipe, playerObj, prefix)
    if headerMod == nil then
        headerMod = ISWidgetTitleHeader and ownerOf(ISWidgetTitleHeader.createChildren) or false
    end
    local fromHeader = headerMod and not off("header")
    if not recipe or not playerObj or (not fromHeader and #CX.sources == 0) then return nil end
    local key = playerObj:getPlayerNum() .. prefix
    local k = kept[key]
    if k and k.recipe == recipe and k.who == playerObj then return k.list end   -- (a new character: new buttons)
    local list = {}
    if fromHeader then
        local ok, r = pcall(headerButtons, recipe, playerObj)
        if ok then list = r else failed("header", r) end
    end
    for _, s in ipairs(CX.sources) do
        if not off(s.id) then
            local ok, b = pcall(s.read, recipe, playerObj, prefix)
            if not ok then failed(s.id, b)
            elseif b then b.src = s.id; list[#list + 1] = b end
        end
    end
    while #list > MOST do list[#list] = nil end
    if #list == 0 then list = nil end
    kept[key] = { recipe = recipe, list = list, who = playerObj }
    return list
end

--- Presses one (the card's click, the controller's A).
function CX.press(b)
    if not b or off(b.src) or (b.btn and b.btn.enable == false) then return end
    if ZeD.uiSound then ZeD.uiSound("UIActivateButton") end
    local ok, err = pcall(b.press)
    if not ok then failed(b.src, err) end
    if b.btn then b.pic = picField(b.btn) end
end

-- ---------------------------------------------------------------------------
-- the recipe card (CC.renderCraftCard)
-- ---------------------------------------------------------------------------
local function xpModOn()
    if xpOn == nil then
        xpOn = false
        local ok, err = pcall(function()
            local l = getActivatedMods()
            for i = 0, l:size() - 1 do
                if XP_MODS[(tostring(l:get(i)):gsub("^\\", ""))] then xpOn = true; return end
            end
        end)
        if not ok then failed("xp", err) end
    end
    return xpOn
end

--- "Carpentry +5 XP, Maintenance +1 XP", as the recipe awards it; nil when it awards none.
function CX.xpText(recipe)
    local parts = {}
    pcall(function()
        for i = 0, recipe:getXPAwardCount() - 1 do
            local a = recipe:getXPAward(i)
            local n = tonumber(a:getAmount()) or 0
            if n > 0 then
                if n == math.floor(n) then n = string.format("%d", n) end
                parts[#parts + 1] = ZeD.tr("UI_ZeD_Halo_XP", tostring(a:getPerk():getName()), tostring(n))
            end
        end
    end)
    if #parts == 0 then return nil end
    return table.concat(parts, ", ")
end

local function btnW(b)
    if not b.label then return ZeD.T.buttonH end
    return ZeD.Molecules.buttonW(b.label)
end

--- What the card needs under its badges for this recipe, in px (0: nothing); drawn by CX.drawCard.
function CX.cardH(state, config, entry, playerObj, w)
    local prefix = config.prefix
    local on = not config.readOnly and entry.recipe and (prefix == "craft" or prefix == "build")
    local list = on and CX.buttons(entry.recipe, playerObj, prefix) or nil
    state._modBtns, state._modBtnN = list, list and #list or 0
    local lines = nil
    if on and xpModOn() then
        if entry._xpText == nil then entry._xpText = CX.xpText(entry.recipe) or false end
        if entry._xpText then
            local T = ZeD.T
            local wrapW = math.max(T.px(40), w - T.sp.scrollbarW - T.px(12))
            if entry._xpW ~= wrapW or entry._xpF ~= T.fontF5 then
                lines = ZeD.Atoms.wrapText(entry._xpText, T.fontF5, wrapW)
                if type(lines) ~= "table" then lines = { entry._xpText } end
                entry._xpW, entry._xpF, entry._xpLines = wrapW, T.fontF5, lines
            end
            lines = entry._xpLines
        end
    end
    state._xpLines = lines
    if not (list or lines) then return 0 end
    local T = ZeD.T
    local h = 0
    if lines then h = h + T.px(4) + #lines * (ZeD.TM:getFontHeight(T.fontF5) + T.px(1)) end
    if list then
        local x, rows = 0, 1
        local room = w - T.sp.scrollbarW - T.px(12)
        for _, b in ipairs(list) do
            local bw = math.min(room, btnW(b))
            if x > 0 and x + bw > room then rows, x = rows + 1, 0 end
            b.cx, b.row, b.cw = x, rows - 1, bw
            x = x + bw + T.px(4)
        end
        h = h + T.px(4) + rows * (T.buttonH + T.px(4))
    end
    return h
end

local _opts = {}
--- Draws it, with a zone for each button (type "modBtn").
function CX.drawCard(panel, x, y, state, config)
    local T, A, M = ZeD.T, ZeD.Atoms, ZeD.Molecules
    local lines, list = state._xpLines, state._modBtns
    if lines then
        local step = ZeD.TM:getFontHeight(T.fontF5) + T.px(1)
        local c = T.textSec
        y = y + T.px(4)
        for i, l in ipairs(lines) do panel:drawText(l, x + T.px(6), y + (i - 1) * step, c.r, c.g, c.b, c.a or 1, T.fontF5) end
        y = y + #lines * step
    end
    if not list then return end
    y = y + T.px(4)
    local h = T.buttonH
    for i, b in ipairs(list) do
        local bx, by, bw = x + T.px(6) + b.cx, y + b.row * (h + T.px(4)), b.cw
        local o = _opts
        o.hover = A.mouseIn(panel, bx, by, bw, h)
        o.focus = (state._gpFocusedId == (tostring(config.prefix) .. ":modBtn:" .. i)) or nil
        o.disabled = b.btn and b.btn.enable == false or nil
        o.hint, o.help, o.id = nil, nil, nil
        if b.label then
            o.help = b.hint ~= b.label and b.hint or nil
            M.drawButton(panel, bx, by, bw, h, b.label, "default", false, nil, o)
        else
            o.hint, o.id = b.hint, "modBtn" .. i
            M.drawIconButton(panel, bx, by, h, b.btn[b.pic], o)
        end
        state.zones[#state.zones + 1] = { type = "modBtn", id = i, btn = b, x = bx, y = by, w = bw, h = h, _scrolled = true }
    end
end

-- ---------------------------------------------------------------------------
-- the ingredients and the start
-- ---------------------------------------------------------------------------
local modsFn = {}   -- [class .. name] = is that function a mod's
local function isMods(class, name)
    local key = class .. "." .. name
    if modsFn[key] == nil then
        local c = _G[class]
        local fn = type(c) == "table" and c[name]
        modsFn[key] = type(fn) == "function" and ownerOf(fn) ~= nil
    end
    return modsFn[key] and not off(key)
end

--- The containers the game's crafting window would count with a mod's in them; nil when no mod adds any.
function CX.containers(playerObj)
    if not isMods("ISHandCraftPanel", "updateContainers") then return nil end
    local got = nil
    local ok, err = pcall(ISHandCraftPanel.updateContainers, {
        player = playerObj, logic = { setContainers = function(_, c) got = c; return false end },
    })
    if not ok then failed("ISHandCraftPanel.updateContainers", err); return nil end
    return got
end

--- The most a batch of logic's recipe makes: most, or a mod's Max where it is more.
function CX.most(logic, most)
    if not logic or not isMods("ISWidgetHandCraftControl", "onButtonClick") then return most end
    local max, got = {}, nil
    local ok, err = pcall(ISWidgetHandCraftControl.onButtonClick, {
        logic = logic, player = logic:getPlayer(), buttonMax = max,
        entryBox = { getInternalText = function() return "" end },
        setCraftQuantity = function(_, n) got = n end,
    }, max)
    if not ok then failed("ISWidgetHandCraftControl.onButtonClick", err); return most end
    return math.max(most or 1, tonumber(got) or 0)
end

--- A mod's craft actions for logic's recipe, qty of them, not queued yet; nil when no mod starts crafts or it makes none.
function CX.start(playerObj, logic, qty)
    if not isMods("ISEntityUI", "HandcraftStartMultiple") then return nil end
    local ok, list = pcall(ISEntityUI.HandcraftStartMultiple, playerObj, logic, false, qty, false)
    if not ok then failed("ISEntityUI.HandcraftStartMultiple", list); return nil end
    if type(list) ~= "table" or #list == 0 then return nil end
    return list
end
function CX.starts() return isMods("ISEntityUI", "HandcraftStartMultiple") end

-- ---------------------------------------------------------------------------
-- the recipes a mod hides
-- ---------------------------------------------------------------------------
local function noop() end
local function readHidden()
    hidden = {}
    local fn = ISHandCraftPanel and ISHandCraftPanel.refreshRecipeList
    if type(fn) ~= "function" or not ownerOf(fn) then return end
    local all = ScriptManager.instance:getAllCraftRecipes()
    local last = all
    local logic = setmetatable({
        setRecipes = function(_, l) if l then last = l end end,
        getRecipeList = function() return { getAllRecipes = function() return last end } end,
    }, { __index = function() return noop end })
    local ok, err = pcall(fn, {
        logic = logic, updateContainers = function() return true end,
        craftBench = { getRecipes = function() return all end },
    }, true)
    if not ok then print("[ZeD] CraftExtras: reading the hidden recipes: " .. tostring(err)) end
    if last == all then return end
    local left, gone, n = {}, {}, all:size()
    for i = 0, last:size() - 1 do left[last:get(i)] = true end
    local out = 0
    for i = 0, n - 1 do
        local r = all:get(i)
        if not left[r] then gone[r] = true; out = out + 1 end
    end
    if out * 2 < n then hidden = gone end   -- (half the game's recipes gone is not a mod hiding a few)
end

--- Has a mod taken this recipe out of the game's crafting list?
function CX.hidden(recipe)
    if hidden == nil then
        local ok, err = pcall(readHidden)
        if not ok then hidden = {}; failed("hidden", err) end
    end
    return hidden[recipe] == true
end

if Events and Events.OnGameStart then
    Events.OnGameStart.Add(function()
        modList, headerMod, xpOn, hidden = nil, nil, nil, nil
        kept, fails, modsFn = {}, {}, {}
    end)
end

return CX
