-- ZeDUI/tools/qa/lifestyle_art_sim.lua  (Dec 3 2026, Build; punch list 284 piece 6, Lifestyle: Hobbies)
-- The mod's Artwork Review in ZeD: the piece's card in the World window and the game's two questions for a new one.
-- With no game running, the real ModSupport/LifestyleHobbies_Art.lua runs on stubs. It checks:
--   without the mod on the file does nothing; ZeD's words are in its English file;
--   the facts as the mod reads them (made name from the tile, the title, beauty, the quality's words without their
--   brackets and its tone, style, author, description); not one of the mod's pieces: no card;
--   the card kind: registered, the mod's 4-tile leash, its title, icon, tag and body (the picture, the facts, the
--   description; the made name only when it differs from the title);
--   Artwork Details opens the card (the mod's window not made); in safe mode, or with no World window, the mod's;
--   a new piece: the title question (the mod's words, the made name filled in, 35 characters), OK goes on to the
--   description (four lines, 160 characters), OK names it (title and description, the item's data and name),
--   Cancel on the description names the title only, Cancel on the title leaves it; in multiplayer the server's
--   ModifyItemData; both bags refreshed; wrapping twice wraps once;
--   single player (Dec 4 2026, the director's call): the mod's "name it" message, sent where it only travels in
--   multiplayer, asks right away; once a piece (the mod's own message after it asks nothing more); every send goes
--   on to the game's function as it came; not caught in multiplayer or in safe mode.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/lifestyle_art_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]lifestyle_art_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end

local EN = { IGUI_PaintingAddName = "Name this creation", IGUI_PaintingBeauty = "Beauty", IGUI_PaintingQuality = "Quality",
             IGUI_PaintingStyle = "Style", IGUI_PaintingAuthor = "Author", IGUI_PaintingStyleCubism = "Cubism",
             IGUI_PaintingQuality_Good = "(good)", IGUI_PaintingQuality_Poor = "(poor)", IGUI_PaintingQuality_Normal = "(normal)",
             ContextMenu_Painting_CheckArtInfo = "Artwork Details" }
getText = function(k) return EN[k] or k end
local defaults = {}
ZeD = { tr = function(k, a)
    local v = defaults[k] or k
    if a ~= nil then v = v:gsub("%%1", tostring(a)) end
    return v
end }
ZeD.trDefaults = function(t) for k, v in pairs(t) do defaults[k] = v end end
require = function() end

local supp = ROOT .. "42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_Art.lua"
local MODS = {}
getActivatedMods = function()
    return { size = function() return #MODS end, get = function(_, i) return MODS[i + 1] end }
end
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(supp)
check("with the mod off the file does nothing", not ZeD.ModSupport)

-- the game's pieces
local STARTS = {}
Events = { OnGameStart = { Add = function(fn) STARTS[#STARTS + 1] = fn end } }
local OPENED, KINDS = {}, {}
ZeD.ObjectCards = { register = function(d) KINDS[d.id] = d end, cap = function(s) return (s:gsub("^%l", string.upper)) end,
    ui = { fill = function() end }, spriteIcon = function() return nil end }
ZeD.ObjectCards.open = function(player, kind, obj)
    local d = KINDS[kind]
    local t = d and d.resolve(player, obj)
    if not t then return false end
    OPENED[#OPENED + 1] = { kind = kind, t = t }
    return true
end
ZeD_WorldWindow = { openObjectCard = function() return true end }
local SAFE = false
ZeD.Safe = { on = function(k) return SAFE and k == "windows" end }
getTexture = function(p) return { path = p } end
local PROPS = { GroupName = "Small", CustomName = "Painting" }
getSprite = function(n) return { getProperties = function() return {
    has = function(_, k) return PROPS[k] ~= nil end, get = function(_, k) return PROPS[k] end } end } end
Translator = { getMoveableDisplayName = function(s) return s end }
local CLIENT = false
isClient = function() return CLIENT end
isServer = function() return false end
local SSC = {}
local function gameSend(...) SSC[#SSC + 1] = { n = select("#", ...), args = { ... } } end
sendServerCommand = gameSend
local SENT = {}
sendClientCommand = function(p, mod, cmd, args) SENT[#SENT + 1] = { mod = mod, cmd = cmd, args = args } end
local REFRESH = 0
getPlayerData = function() return { playerInventory = { refreshBackpacks = function() REFRESH = REFRESH + 1 end },
    lootInventory = { refreshBackpacks = function() REFRESH = REFRESH + 1 end } } end
local player = { getPlayerNum = function() return 0 end, getX = function() return 10 end, getY = function() return 10 end,
                 getZ = function() return 0 end }
getSpecificPlayer = function() return player end
local BOXES = {}
ISTextBox = {}
function ISTextBox:new(x, y, w, h, text, def, target, onclick, pn, p1, p2, p3, p4)
    local b = { text = text, def = def, onclick = onclick, target = target, p = { p1, p2, p3, p4 } }
    function b:setMultipleLine(v) self.multi = v end
    function b:setNumberOfLines(n) self.lines = n end
    function b:setMaxLines(n) self.maxLines = n end
    function b:initialise() end
    function b:addToUIManager() BOXES[#BOXES + 1] = self end
    return b
end
local function answer(box, internal, text)
    local btn = { internal = internal, parent = { entry = { getText = function() return text end } } }
    box.onclick(box.target, btn, box.p[1], box.p[2], box.p[3], box.p[4])
end

-- the mod's openers
local MODWIN = 0
ArtCardContextMenu = { onAction = function() MODWIN = MODWIN + 1 end }
AuthorPainting = { createPaintingName = function() MODWIN = MODWIN + 1 end }

MODS = { "LifestyleHobbies" }
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(supp)
local LA = ZeD.ModSupport and ZeD.ModSupport.LifestyleArt
check("with the mod on the file loads", LA ~= nil)
if not LA then print("lifestyle_art_sim: " .. checks .. " checks, " .. failed .. " failed"); os.exit(1) end

local f = io.open(ROOT .. "42/media/lua/shared/Translate/EN/UI.json", "rb")
local en = f and f:read("*a") or ""
if f then f:close() end
for k, v in pairs(defaults) do check("English file has " .. k, en:find('"' .. k .. '": "' .. v:gsub("%p", "%%%0") .. '"') ~= nil) end

-- a piece in the world
local NEXTID = 0
local function piece(mv)
    local md = { movableData = mv }
    NEXTID = NEXTID + 1
    local id = NEXTID
    return { getID = function() return id end, getModData = function() return md end, getSquare = function() return {} end, getObjectIndex = function() return 3 end,
             getX = function() return 12 end, getY = function() return 10 end, getZ = function() return 0 end,
             getName = function() return "Small Painting" end, md = md }
end
local art = piece({ artBeauty = 12, artQuality = "IGUI_PaintingQuality_Good", artStyle = "Cubism", artAuthor = "Angel Cross",
                    artName = "Gas Station at Dusk", artDescription = "The pumps, the sky, the long road home." })
local d = LA.facts(art, "lsart_01")
check("facts: the made name from the tile", d.made == "Small Painting", d.made)
check("facts: the title", d.title == "Gas Station at Dusk")
check("facts: beauty", d.beauty == "12")
check("facts: the quality without brackets", d.quality == "Good", d.quality)
check("facts: a high quality is green", LA.qualityTone("IGUI_PaintingQuality_Good") == "positive")
check("facts: a low quality is red", LA.qualityTone("IGUI_PaintingQuality_Poor") == "danger")
check("facts: a middling quality is plain", LA.qualityTone("IGUI_PaintingQuality_Normal") == nil)
check("facts: the style", d.style == "Cubism")
check("facts: the author", d.author == "Angel Cross")
check("facts: the description", d.description == "The pumps, the sky, the long road home.")
check("facts: no title: the made name", LA.facts(piece({ artBeauty = 3 }), "x").title == "Small Painting")
check("facts: not one of the mod's pieces", LA.facts(piece({}), "x") == nil and LA.facts({ getModData = function() return {} end }, "x") == nil)

-- the card kind
local def = KINDS.lsart
check("the card kind is registered", def ~= nil)
check("the card: the mod's 4-tile leash", def.leash == 4)
local t = def.resolve(player, { obj = art, sprite = "lsart_01" })
def.refresh(t, player)
check("the card: its title is the piece's", def.title(t) == "Gas Station at Dusk")
check("the card: its icon is the piece", def.icon(t).path == "lsart_01")
ZeD.T = { px = function(v) return v end, fontF1 = "F1", fontF2 = "F2", accent = { r = 1, g = 0.5, b = 0 }, text = { r = 1, g = 1, b = 1 },
          borderS = {}, positive = { name = "positive" }, danger = { name = "danger" } }
local pw, pc = def.pill(t)
check("the card: the quality is its tag, green", pw == "Good" and pc and pc.name == "positive")
check("the card: no resolve for a plain object", def.resolve(player, { obj = piece({}), sprite = "x" }) == nil)
check("the card: in the world while on its square", def.valid(t))
local TXT, TEX = {}, {}
ZeD.TM = { getFontHeight = function() return 16 end, MeasureStringX = function(_, _, s) return #s * 8 end }
ZeD.Atoms = { truncateText = function(s) return s end, frame = function() end, drawStatusDot = function() end,
              wrapText = function(s) return { s } end }
local card = { drawText = function(_, s) TXT[#TXT + 1] = s end, drawTextureScaledAspect = function(_, tex) TEX[#TEX + 1] = tex end }
local h = def.body(card, 0, 0, 452, t, player)
local all = table.concat(TXT, "|")
check("the body: the picture", TEX[1] and TEX[1].path == "lsart_01")
check("the body: the facts", all:find("Beauty|12", 1, true) and all:find("Quality|Good", 1, true) and all:find("Style|Cubism", 1, true)
    and all:find("Author|Angel Cross", 1, true) ~= nil, all)
check("the body: the made name when it differs", all:find("Made as|Small Painting", 1, true) ~= nil)
check("the body: the description under it", all:find("Description|The pumps", 1, true) ~= nil)
check("the body: its height covers the picture", h >= 234, h)
TXT = {}
local t2 = def.resolve(player, { obj = piece({ artBeauty = 1 }), sprite = "x" }); def.refresh(t2, player)
def.body(card, 0, 0, 452, t2, player)
check("the body: no made name line when it is the title", not table.concat(TXT, "|"):find("Made as", 1, true))

-- Artwork Details
ArtCardContextMenu.onAction({}, player, art, "lsart_01")
check("Artwork Details opens the card", #OPENED == 1 and OPENED[1].kind == "lsart" and MODWIN == 0)
SAFE = true
ArtCardContextMenu.onAction({}, player, art, "lsart_01")
check("in safe mode the mod's window", MODWIN == 1 and #OPENED == 1)
SAFE = false
local WW = ZeD_WorldWindow; ZeD_WorldWindow = nil
ArtCardContextMenu.onAction({}, player, art, "lsart_01")
check("with no World window the mod's window", MODWIN == 2)
ZeD_WorldWindow = WW
ArtCardContextMenu.onAction({}, player, piece({}), "x")
check("not one of the mod's pieces: the mod's window", MODWIN == 3)

-- naming a new piece
local item = piece({ artBeauty = 5 })
AuthorPainting.createPaintingName(0, item, "lsart_02")
local b1 = BOXES[#BOXES]
check("new piece: the title question in the mod's words", b1 and b1.text == "Name this creation:" and MODWIN == 3)
check("new piece: the made name filled in", b1.def == "Small Painting")
check("new piece: 35 characters", b1.maxChars == 35)
answer(b1, "OK", "Sunset Pumps")
local b2 = BOXES[#BOXES]
check("OK goes on to the description", b2 ~= b1 and b2.text == defaults.UI_ZeD_Art_Describe)
check("the description: four lines, 160 characters", b2.multi and b2.lines == 4 and b2.maxLines == 4 and b2.maxChars == 160)
check("nothing named yet", item.md.movableData.artName == nil)
REFRESH = 0
answer(b2, "OK", "Orange sky over the Fossoil.")
check("OK names it: the title", item.md.movableData.artName == "Sunset Pumps" and item.md.name == "Sunset Pumps")
check("OK names it: the description", item.md.movableData.artDescription == "Orange sky over the Fossoil.")
check("both bags refreshed", REFRESH == 2)
local item2 = piece({ artBeauty = 5 })
AuthorPainting.createPaintingName(0, item2, "x")
answer(BOXES[#BOXES], "OK", "Just a title")
answer(BOXES[#BOXES], "CANCEL", "ignored")
check("Cancel on the description names the title only", item2.md.movableData.artName == "Just a title" and item2.md.movableData.artDescription == nil)
local item3 = piece({ artBeauty = 5 })
local n = #BOXES
AuthorPainting.createPaintingName(0, item3, "x")
answer(BOXES[#BOXES], "CANCEL", "nope")
check("Cancel on the title leaves it as made", item3.md.movableData.artName == nil and #BOXES == n + 1)
CLIENT = true
local item4 = piece({ artBeauty = 5 })
AuthorPainting.createPaintingName(0, item4, "x")
answer(BOXES[#BOXES], "OK", "MP Title")
answer(BOXES[#BOXES], "OK", "")
local s = SENT[#SENT]
check("multiplayer: the server's ModifyItemData", s and s.mod == "LS" and s.cmd == "ModifyItemData" and s.args[1] == item4
    and s.args[2].artName == "MP Title" and s.args[3].name == "MP Title" and s.args[2].artDescription == nil)
check("multiplayer: the item's data left to the server", item4.md.movableData.artName == nil)
CLIENT = false
SAFE = true
AuthorPainting.createPaintingName(0, item, "x")
check("a new piece in safe mode: the mod's window", MODWIN == 4)
SAFE = false

-- single player: the mod's "name it" message, caught where it is sent (it only travels in multiplayer)
check("the game's send is wrapped", sendServerCommand ~= gameSend)
local item5 = piece({ artBeauty = 5 })
local nb, mw = #BOXES, MODWIN
sendServerCommand(player, "LS", "OpenArtworkReview", { 0, item5, "lsart_03" })
check("single player: the mod's message asks the title right away", #BOXES == nb + 1
    and BOXES[#BOXES].text == "Name this creation:" and BOXES[#BOXES].p[2] == item5)
check("single player: the send still goes on to the game's own, as it came", SSC[#SSC] and SSC[#SSC].n == 4
    and SSC[#SSC].args[3] == "OpenArtworkReview" and SSC[#SSC].args[4][2] == item5)
AuthorPainting.createPaintingName(0, item5, "lsart_03")
check("once a piece: the mod's own message for it after asks nothing more", #BOXES == nb + 1 and MODWIN == mw)
answer(BOXES[#BOXES], "OK", "Night Shift")
answer(BOXES[#BOXES], "OK", "")
check("single player: OK names it", item5.md.movableData.artName == "Night Shift")
nb = #BOXES
sendServerCommand("LS", "SyncSomething", { 1 })
check("another send passes as it came (three arguments stay three)", SSC[#SSC].n == 3 and SSC[#SSC].args[2] == "SyncSomething"
    and #BOXES == nb)
CLIENT = true
sendServerCommand(player, "LS", "OpenArtworkReview", { 0, piece({}), "x" })
check("multiplayer: not caught at the send (the client's handler asks)", #BOXES == nb)
CLIENT = false
SAFE = true
sendServerCommand(player, "LS", "OpenArtworkReview", { 0, piece({}), "x" })
check("single player in safe mode: the mod's way, nothing asks", #BOXES == nb and MODWIN == mw)
SAFE = false

-- wrapped once
local sscWrapped = sendServerCommand
for _, fn in ipairs(STARTS) do fn() end
LA.wrap()
LA.catchReview()
local before = MODWIN
ArtCardContextMenu.onAction({}, player, piece({}), "x")
check("wrapped once: the mod's window once", MODWIN == before + 1)
check("wrapped once: the send", sendServerCommand == sscWrapped)

print("lifestyle_art_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
