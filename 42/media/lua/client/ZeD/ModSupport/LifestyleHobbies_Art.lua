-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_Art.lua
-- ============================================================================
-- LIFESTYLE: HOBBIES' ART REVIEW IN ZeD (punch list 284, piece 6; mod id LifestyleHobbies, Workshop 3403870858).
-- Client; a card kind (the World window's object cards) and two of the game's questions.
--
-- The mod's Artwork Review window (LSArtMenu) did two jobs:
--   * Artwork Details on a painting or sculpture in the world showed its picture, title, default name, beauty,
--     quality, style, author and description, and closed past 4 tiles;
--   * after a new piece was made it asked for a title and a description (a Confirm button), the item's name.
-- (The director, Dec 3 2026: "Card and question".) Here:
--   * Artwork Details opens the piece's card in the World window: its picture beside the facts in the game's own
--     card layout, the title in the header, the quality as the header's tag, the description under the facts; the
--     card closes past the mod's 4 tiles;
--   * a new piece asks the game's text question twice (ZeD draws it): first its title (the mod's own words, "Name
--     this creation", the made name filled in), then its description (four lines, may be left empty). OK on the
--     title and either answer on the description names it the mod's own way (the server's ModifyItemData in
--     multiplayer, the item's data alone); Cancel on the title leaves it as made, as the mod's close did.
--     In single player the mod never asks (its "name it" message travels only in multiplayer); ZeD asks anyway,
--     right after the piece is made (the director, Dec 4 2026), and asks once for a piece either way.
-- With ZeD's windows in their safe mode (or no World window) the mod's own window opens, as before.
-- ============================================================================

local MOD_ID = "LifestyleHobbies"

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

require "ZeD/ObjectCards"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local LA = {}
ZeD.ModSupport.LifestyleArt = LA

if ZeD.trDefaults then
    ZeD.trDefaults({
        UI_ZeD_Art_DefaultName = "Made as",
        UI_ZeD_Art_Description = "Description",
        UI_ZeD_Art_Describe = "Describe this piece (you can leave it empty):",
    })
end
local function tr(k, ...) return ZeD.tr(k, ...) end

local OC = ZeD.ObjectCards
local function call(o, m, ...)
    if o == nil then return nil end
    local f = o[m]
    if not f then return nil end
    local ok, r = pcall(f, o, ...)
    if ok then return r end
    return nil
end

LA.LEASH = 4                     -- tiles: the mod's window closed past 4 (the card's leash, OC.tick)
LA.TITLE_MAX, LA.DESC_MAX, LA.DESC_LINES = 35, 160, 4   -- the mod's limits

--- ZeD shows it (false: the mod's own window, as before).
function LA.inZeD()
    if ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on("windows") then return false end
    return OC ~= nil and ZeD_WorldWindow ~= nil and ZeD_WorldWindow.openObjectCard ~= nil
end

-- ---------------------------------------------------------------------------
-- the piece's facts, as the mod's window read them
-- ---------------------------------------------------------------------------
--- The object's made name (the mod's getObjName: the tile's group and custom names, in the game's words).
function LA.madeName(spriteName)
    local spr = spriteName and getSprite and getSprite(spriteName)
    local props = spr and call(spr, "getProperties")
    if not props then return "" end
    local group = call(props, "has", "GroupName") and call(props, "get", "GroupName") or nil
    local custom = call(props, "has", "CustomName") and call(props, "get", "CustomName") or "Moveable object"
    local name = (group and (group .. " ") or "") .. custom
    if Translator and Translator.getMoveableDisplayName then
        local ok, s = pcall(Translator.getMoveableDisplayName, name)
        if ok and s and s ~= "" then return s end
    end
    return name
end

--- "(good)" -> "Good": the mod's quality words without their brackets.
function LA.qualityWord(key)
    if not key then return nil end
    local s = getText(key)
    s = s:gsub("^%s*%(", ""):gsub("%)%s*$", "")
    return OC.cap and OC.cap(s) or s
end

-- the quality's colour, by the mod's own ladder (its review sheet's colours): low red, middling plain, high green
local LOW = { IGUI_PaintingQuality_Awful = true, IGUI_PaintingQuality_Poor = true, IGUI_PaintingQuality_Shoddy = true }
local HIGH = { IGUI_PaintingQuality_Good = true, IGUI_PaintingQuality_Excellent = true, IGUI_PaintingQuality_Impressive = true,
               IGUI_PaintingQuality_Wondrous = true, IGUI_PaintingQuality_Masterpiece = true }
function LA.qualityTone(key)
    if LOW[key] then return "danger" end
    if HIGH[key] then return "positive" end
    return nil
end

--- The facts of a piece (an IsoObject in the world, or a made item): nil when it is not one of the mod's.
function LA.facts(obj, spriteName)
    local md = obj and call(obj, "getModData")
    local mv = md and md.movableData
    if not (mv and mv.artBeauty ~= nil) then return nil end
    local made = LA.madeName(spriteName)
    local d = {
        made = made,
        title = (mv.artName and mv.artName ~= "") and tostring(mv.artName) or made,
        beauty = tostring(mv.artBeauty),
        qualityKey = mv.artQuality,
        quality = LA.qualityWord(mv.artQuality),
        style = mv.artStyle and getText("IGUI_PaintingStyle" .. tostring(mv.artStyle)) or nil,
        author = mv.artAuthor and tostring(mv.artAuthor) or nil,
        description = (mv.artDescription and mv.artDescription ~= "") and tostring(mv.artDescription) or nil,
    }
    return d
end

-- ---------------------------------------------------------------------------
-- THE CARD (Artwork Details)
-- ---------------------------------------------------------------------------
local def = { id = "lsart", leash = LA.LEASH }

-- what = { obj = the piece in the world, sprite = the sprite the mod drew }
function def.resolve(player, what)
    local obj = what and what.obj
    if not obj then return nil end
    if not LA.facts(obj, what.sprite) then return nil end
    local sq = call(obj, "getSquare")
    return { obj = obj, sq = sq, sprite = what.sprite, key = "lsart:" .. tostring(obj) }
end

function def.valid(t)
    local o = t.obj
    return o ~= nil and call(o, "getSquare") ~= nil and (call(o, "getObjectIndex") or 0) >= 0
end

function def.refresh(t, player)
    t.d = LA.facts(t.obj, t.sprite)
    t.verbs = {}
end

function def.title(t) return t.d and t.d.title or getText("ContextMenu_Painting_CheckArtInfo") end
function def.icon(t)
    local tex = t.sprite and getTexture(t.sprite)
    return tex or (OC.spriteIcon and OC.spriteIcon(t.obj)) or nil
end
function def.pill(t)
    local T = ZeD.T
    if not (t.d and t.d.quality) then return nil end
    local tone = LA.qualityTone(t.d.qualityKey)
    return t.d.quality, tone and T[tone] or nil
end

-- the label column's words (the mod's own keys; the ones it wrote in English are ZeD's)
local function lab(k) return (string.gsub(getText(k), ":%s*$", "")) end

function def.body(card, x, y, w, t, player)
    local T, tm, A = ZeD.T, ZeD.TM, ZeD.Atoms
    local UI = OC.ui
    local d = t.d
    if not d then return 0 end
    -- the picture: the mod's 164 x 234 frame, beside the facts when they have room, else above them
    local pw = math.min(T.px(164), w)
    local ph = math.floor(pw * 234 / 164)
    local beside = w >= pw + T.px(14) + T.px(180)
    local px = beside and x or (x + math.floor((w - pw) / 2))
    UI.fill(card, px, y, pw, ph, "surf2")
    local tex = t.sprite and getTexture(t.sprite)
    if tex then card:drawTextureScaledAspect(tex, px + T.px(4), y + T.px(4), pw - T.px(8), ph - T.px(8), 1, 1, 1, 1) end
    A.frame(card, px, y, pw, ph, T.borderS)

    local fx = beside and (px + pw + T.px(14)) or x
    local fy = beside and y or (y + ph + T.px(12))
    local right = x + w
    local f1, f2 = T.fontF1, T.fontF2
    local rowH = T.px(24)
    local labW = T.px(84)
    local function fact(label, value, tone)
        if value == nil or value == "" then return end
        local ac = T.accent
        local l1 = A.truncateText(label, f1, labW - T.px(6))
        card:drawText(l1, fx, fy + math.floor((rowH - tm:getFontHeight(f1)) / 2), ac.r, ac.g, ac.b, 1, f1)
        local vx = fx + labW
        if tone then
            A.drawStatusDot(card, vx, fy + math.floor((rowH - T.px(6)) / 2), T[tone], T.px(6))
            vx = vx + T.px(12)
        end
        local v1 = A.truncateText(tostring(value), f2, math.max(0, right - vx))
        local c = T.text
        card:drawText(v1, vx, fy + math.floor((rowH - tm:getFontHeight(f2)) / 2), c.r, c.g, c.b, c.a or 1, f2)
        fy = fy + rowH
    end
    if d.made ~= "" and d.made ~= d.title then fact(tr("UI_ZeD_Art_DefaultName"), d.made) end
    fact(lab("IGUI_PaintingBeauty"), d.beauty)
    fact(lab("IGUI_PaintingQuality"), d.quality, LA.qualityTone(d.qualityKey))
    fact(lab("IGUI_PaintingStyle"), d.style)
    fact(lab("IGUI_PaintingAuthor"), d.author)
    local bottom = beside and math.max(y + ph, fy) or fy
    -- the description, under it all, in the body's face
    if d.description then
        local dy = bottom + T.px(12)
        local ac = T.accent
        card:drawText(tr("UI_ZeD_Art_Description"), x, dy, ac.r, ac.g, ac.b, 1, f1)
        dy = dy + tm:getFontHeight(f1) + T.px(4)
        local lines = A.wrapText(d.description, f2, w) or { d.description }
        local c = T.text
        for _, ln in ipairs(lines) do
            card:drawText(ln, x, dy, c.r, c.g, c.b, c.a or 1, f2)
            dy = dy + tm:getFontHeight(f2)
        end
        bottom = dy
    end
    return bottom - y + T.px(4)
end

OC.register(def)
LA.def = def

--- Artwork Details: the card (true), or false to let the mod's window open.
function LA.openCard(player, Art, spriteName)
    if not LA.inZeD() then return false end
    return OC.open(player, "lsart", { obj = Art, sprite = spriteName }) == true
end

-- ---------------------------------------------------------------------------
-- NAMING A NEW PIECE (the game's text question, twice)
-- ---------------------------------------------------------------------------
--- Name it the mod's way (LSArtMenu:onClick's Confirm): the server's ModifyItemData in multiplayer, else the item's
--- data; both bags refreshed. title / desc: nil or "" leave that part as it is.
function LA.applyName(player, item, title, desc)
    if not (player and item) then return end
    local hasT = title ~= nil and title ~= ""
    local hasD = desc ~= nil and desc ~= ""
    if not (hasT or hasD) then return end
    if isClient and isClient() then
        local movableData, data
        if hasT then movableData = { artName = title }; data = { name = title } end
        if hasD then movableData = movableData or {}; movableData.artDescription = desc end
        sendClientCommand(player, "LS", "ModifyItemData", { item, movableData, data })
    else
        local md = item:getModData()
        md.movableData = md.movableData or {}
        if hasT then md.movableData.artName = title; md.name = title end
        if hasD then md.movableData.artDescription = desc end
    end
    local pdata = getPlayerData and getPlayerData(player:getPlayerNum())
    if pdata then
        pcall(function() pdata.playerInventory:refreshBackpacks() end)
        pcall(function() pdata.lootInventory:refreshBackpacks() end)
    end
end

-- the second question: the description (its answer, either way, names the piece)
function LA.onDescribe(target, button, player, item, title)
    local desc = nil
    if button and button.internal == "OK" and button.parent and button.parent.entry then
        desc = button.parent.entry:getText()
    end
    LA.applyName(player, item, title, desc)
end

function LA.askDescription(player, item, title)
    local box = ISTextBox:new(0, 0, 300, 160, tr("UI_ZeD_Art_Describe"), "", nil, LA.onDescribe, player:getPlayerNum(), player, item, title)
    box.maxChars = LA.DESC_MAX
    box:setMultipleLine(true)
    box:setNumberOfLines(LA.DESC_LINES)
    box:setMaxLines(LA.DESC_LINES)
    box:initialise()
    box:addToUIManager()
    LA._last = box
    return box
end

-- the first question: the title; OK goes on to the description, Cancel leaves the piece as made
function LA.onTitle(target, button, player, item)
    if not (button and button.internal == "OK") then return end
    local title = button.parent and button.parent.entry and button.parent.entry:getText() or ""
    if title == "" then title = nil end
    LA.askDescription(player, item, title)
end

--- A new piece (the mod's AuthorPainting.createPaintingName): the questions (true), or false for the mod's window.
LA._asked = {}
function LA.askName(playerNum, item, spriteName)
    if not LA.inZeD() then return false end
    local player = getSpecificPlayer(type(playerNum) == "number" and playerNum or 0)
    if not (player and item) then return false end
    -- (once a piece: the single-player catch below and the mod's own message never both ask)
    local id = call(item, "getID")
    if id ~= nil then
        if LA._asked[id] then return true end
        LA._asked[id] = true
    end
    local box = ISTextBox:new(0, 0, 300, 120, getText("IGUI_PaintingAddName") .. ":", tostring(call(item, "getName") or ""),
        nil, LA.onTitle, player:getPlayerNum(), player, item)
    box.maxChars = LA.TITLE_MAX
    box:initialise()
    box:addToUIManager()
    LA._last = box
    return true
end

-- ---------------------------------------------------------------------------
-- THE MOD'S OPENERS, wrapped (each once; the mod's own when ZeD says no)
-- ---------------------------------------------------------------------------
function LA.wrap()
    if ArtCardContextMenu and ArtCardContextMenu.onAction and not ArtCardContextMenu._zedWrapped then
        local orig = ArtCardContextMenu.onAction
        ArtCardContextMenu._zedWrapped = true
        ArtCardContextMenu.onAction = function(worldobjects, player, Art, spriteName)
            local ok, done = pcall(LA.openCard, player, Art, spriteName)
            if ok and done then return end
            if not ok and ZeD.logOnce then ZeD.logOnce("Lifestyle art card", done) end
            return orig(worldobjects, player, Art, spriteName)
        end
    end
    if AuthorPainting and AuthorPainting.createPaintingName and not AuthorPainting._zedWrapped then
        local orig = AuthorPainting.createPaintingName
        AuthorPainting._zedWrapped = true
        AuthorPainting.createPaintingName = function(playerNum, item, spriteName)
            local ok, done = pcall(LA.askName, playerNum, item, spriteName)
            if ok and done then return end
            if not ok and ZeD.logOnce then ZeD.logOnce("Lifestyle art name", done) end
            return orig(playerNum, item, spriteName)
        end
    end
end

-- Single player: the mod makes the piece on its own server side, then sends "name it" (OpenArtworkReview) back with
-- sendServerCommand, which only travels in multiplayer, so in single player nothing asked. The director, Dec 4 2026:
-- ZeD asks anyway, right after the piece is made. The message is caught where the mod sends it, in single player
-- only (in multiplayer it still reaches the client, whose handler asks through the wrap above); every call goes on
-- to the game's own function as it came.
function LA.catchReview()
    if LA._sscOrig or sendServerCommand == nil then return end
    local orig = sendServerCommand
    LA._sscOrig = orig
    sendServerCommand = function(...)
        local _, mod, cmd, args = ...
        if mod == "LS" and cmd == "OpenArtworkReview" and type(args) == "table"
            and not (isClient and isClient()) and not (isServer and isServer()) then
            local ok, e = pcall(LA.askName, args[1], args[2], args[3])
            if not ok and ZeD.logOnce then ZeD.logOnce("Lifestyle art name, single player", e) end
        end
        return orig(...)
    end
end

LA.wrap()
LA.catchReview()
if Events and Events.OnGameStart then
    Events.OnGameStart.Add(LA.wrap)
    Events.OnGameStart.Add(LA.catchReview)
end
