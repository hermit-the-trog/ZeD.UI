-- ZeDUI/tools/qa/trailer_rows_sim.lua  (Dec 23 2026, Build; punch 353, B1)
-- The rows of Load from here on an animal trailer's page: an animal's name, its size, Put in, and where it stands.
-- "1 tile from the back" ran over the size and under Put in. The real MechTrailer.lua draws its sections on stubs,
-- with the texts of every language (UI.json) and the widths of the mod's own letters (42/media/fonts/*.fnt, the 100%
-- size), at both text sizes, in the list's two widths (beside the picture, and over it on the half card).
--   APART   no word runs over another or over a button, and nothing leaves the list
--   WHOLE   where it stands reads whole for 1 to 9 tiles, "At the back" and "In your hands"
--   FOOT    a controller's stop on Put in knows where its row ends
--   LINES   Put in stands 6 units clear of the rows' lines; a row's line comes after its last words
--   MEAL    the animal's card: a long bag's name stops before the Water button
--   LID     the trailer's own rows beside its picture (QA's F11, Dec 24 2026), with the game's words for the trunk lid,
--           Food and Close, on the full card and the half one: the trunk lid's name and the Food and Egg rows' run over
--           nothing; the state is whole; Food and Eggs are whole where the row has the room, the bar makes way; English
--           is as it was
--   ABOARD  the same page with animals in the trailer, every row of it: thirsty ones and watered ones, more than it
--           holds, a dead one, none: nothing runs over anything; Space and Thirsty give their numbers whole where the row
--           has the room, else what is before the bar ("2 of 2"), and pointing anywhere on the row says it all
-- What it can't show: the letters of Chinese, Japanese, Korean and Thai, which the game's own fonts draw (counted here
-- as a full square each), and the real drawing.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/trailer_rows_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]trailer_rows_sim%.lua$", "")
local print, checks, failed = print, 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function readFile(p)
    local f = assert(io.open(ROOT .. p, "rb"), p)
    local s = f:read("*a"); f:close()
    return s
end

-- the letters' widths
local function code(ch)
    local a, b, c, d = ch:byte(1, 4)
    if a < 0x80 then return a end
    if a < 0xE0 then return (a - 0xC0) * 64 + (b - 0x80) end
    if a < 0xF0 then return (a - 0xE0) * 4096 + (b - 0x80) * 64 + (c - 0x80) end
    return (a - 0xF0) * 262144 + (b - 0x80) * 4096 + (c - 0x80) * 64 + (d - 0x80)
end
local FACES = {}
local function face(name)
    local e = { w = {} }
    for l in io.lines(ROOT .. "42/media/fonts/" .. name .. ".fnt") do
        local id, adv = l:match("^char id=(%d+).-xadvance=(%d+)")
        if id then e.w[tonumber(id)] = tonumber(adv) end
        e.h = e.h or tonumber(l:match("^common lineHeight=(%d+)"))
    end
    FACES[name] = e
    return name
end
local function measure(font, s)
    local w, e = 0, FACES[font]
    for ch in tostring(s):gmatch("[%z\1-\127\194-\244][\128-\191]*") do
        local c = code(ch)
        -- (Thai's vowels and tones over and under a letter take no room)
        if not (c == 0x0E31 or (c >= 0x0E34 and c <= 0x0E3A) or (c >= 0x0E47 and c <= 0x0E4E)) then w = w + (e.w[c] or e.h) end
    end
    return w
end
local MOLECULES = readFile("42/media/lua/client/ZeD/Molecules.lua"):gsub("\r\n", "\n")
local SIZES = {
    { name = "small", sc = 1,    f1 = face("sec"),   f2 = face("body"),   f3 = face("stat"),   buttonH = 26 },
    { name = "large", sc = 1.15, f1 = face("secLg"), f2 = face("bodyLg"), f3 = face("statLg"), buttonH = 30 },
}
check("the faces' widths come from the .fnt files", measure("sec", "1a") == 14 and measure("secLg", "1a") == 16)

local LANGS = {}
for l in ("AR CA CH CN CS DA DE EN ES ES_CL ES_MX FI FR HU ID IT JP KO NL NO PL PT PTBR RO RU TH TR UA"):gmatch("%S+") do
    local t = { id = l, text = {} }
    for k, v in readFile("42/media/lua/shared/Translate/" .. l .. "/UI.json"):gmatch('"(UI_ZeD_[%w_]+)": "(.-)",?\r?\n') do
        if k:find("^UI_ZeD_Veh_") or k:find("^UI_ZeD_Animals_") or k == "UI_ZeD_Bar_Help" or k == "UI_ZeD_Open" then t.text[k] = v end
    end
    LANGS[#LANGS + 1] = t
end
-- the game's own words for the trailer's rows (42.23): the trunk lid, Food, Close, Thirsty, None (Open is ZeD's own word)
for l, s in ("EN:Trunk Lid|Food|Close|Thirsty|None;AR:Puerta de baúl|Comida|Cerrar|Con sed|Ninguno;CA:Porta del maleter|Menjar|Tancar|Assedegat|Cap;"
    .. "CH:後車蓋|食物|關閉|口渴|無;CN:后车盖|食物|关闭界面|口渴|无;CS:Víko kufru|Jídlo|Zavřít|Žíznivé|Žádný;DA:Bagsmæk|Mad|Luk|Tørstig|Ingen;"
    .. "DE:Kofferraumdeckel|Nahrungsmittel|Schließen|Durstig|Keine;ES:Tapa del maletero|Comida|Cerrar|Sediento|Nada;"
    .. "ES_CL:Tapa de la Maleta|Comida|Cerrar|Sediento|Ninguno;ES_MX:Puerta de cajuela|Comida|Cerrar|Con sed|Nada;"
    .. "FI:Lavan kansi|Ruoka|Sulje|Janoinen|Ei mitään;FR:Portière de coffre|Nourriture|Fermer|A soif|Aucun;"
    .. "HU:Csomagtartó Ajtó|Étel|Bezárás|Szomjas|Nincs;ID:Pintu Bagasi|Makanan|Close|Haus|Tidak ada;"
    .. "IT:Cofano del bagagliaio|Cibo|Chiudi|Assetato|Nessuno;JP:トランクフード|食料|閉じる|喉が渇いている|なし;KO:트렁크 문|음식|닫기|목마름|없음;"
    .. "NL:Kofferbak Klep|Voedsel|Sluit|Dorstig|Geen;NO:Bagasjeromlukk|Mat|Lukk|Tørst|Ingen;PL:Klapa bagażnika|Żywność|Zamknij|Spragnione|brak;"
    .. "PT:Tampa de Bagageira|Comida|Fechar|Com muita sede|Nada;PTBR:Tampa do Porta-malas|Comida|Fechar|Com Sede|Nenhum;"
    .. "RO:Capotă Portbagaj|Mâncare|Închide|Însetat|Niciuna;RU:Крышка багажника|Еда|Закрыть|испытывает жажду|Нет;"
    .. "TH:ฝาท้าย|อาหาร|ปิด|กระหายน้ำ|ไม่มี;TR:Bagaj Kapağı|Yiyecek|Kapat|Susamış|Yok;UA:Кришка багажника|Їжа|Закрити|Спрага|Немає;"):gmatch("([%w_]+):(.-);") do
    for _, t in ipairs(LANGS) do
        if t.id == l then
            local lid, food, close, thirsty, none = s:match("^(.-)|(.-)|(.-)|(.-)|(.-)$")
            t.game = { IGUI_VehiclePartTrunkDoor = lid, IGUI_ItemCat_Food = food, UI_Close = close, IGUI_Animal_Thirsty = thirsty, IGUI_None = none }
        end
    end
end

-- ---------------------------------------------------------------------------
-- THE GAME, as far as the rows ask
-- ---------------------------------------------------------------------------
local W
local function jlist(t)
    return { size = function() return #t end, get = function(_, i) return t[i + 1] end, contains = function() return true end }
end
local col = { r = 0.5, g = 0.5, b = 0.5, a = 1 }
require = function() end
_G.print = function() end   -- (the file says it loaded, once a language)
Events = nil
getTimestampMs = function() return W.t end
getText = function(k) return k == "IGUI_FeedingTroughUI_Water" and "Water" or k end
getTextOrNull = function() return nil end
getTexture = function() return nil end
instanceof = function(o, c) return o ~= nil and o.cls == c end
CharacterStat = { THIRST = "thirst", HUNGER = "hunger", STRESS = "stress" }
AnimalContextMenu, ISVehicleMenu = {}, {}
ISTimedActionQueue = { getTimedActionQueue = function() return { queue = {} } end }
getSpecificPlayer = function() return W.chr end

local function T_of(z)
    local px = function(n) return math.floor(n * z.sc + 0.5) end
    local T = { px = px, line = px, buttonH = z.buttonH, fillBarH = 13, borderW = 1, stripH = 24,
                hair = 1, fontF1 = z.f1, fontF2 = z.f2, fontF3 = z.f3, fontF1H = FACES[z.f1].h, fontF2H = FACES[z.f2].h, fontF3H = FACES[z.f3].h,
                sp = { buttonPadX = px(14), scrollbarW = px(14), sm = px(10) }, disabledAlpha = 0.4 }
    return setmetatable(T, { __index = function() return col end })
end
local function put(kind, x, y, w, h, s) W.ink[#W.ink + 1] = { kind = kind, x = x, y = y, w = w, h = h, s = s } end
local function load(z, lang)
    W = { t = 1000, ink = {}, lines = {} }
    local T = T_of(z)
    local function trunc(s, font, maxW)
        if maxW <= 0 then return "" end   -- (as Atoms.lua's own: no room, no words; less than the dots take, the dots)
        if measure(font, s) <= maxW then return s end
        while #s > 0 and measure(font, s .. "...") > maxW do s = s:gsub("[%z\1-\127\194-\244][\128-\191]*$", "") end
        return s .. "..."
    end
    local A = setmetatable({
        truncateText = trunc, statusColor = function() return col end,
        drawTextRight = function(_, s, right, y, font) local w = measure(font, s); put("text", right - w, y, w, FACES[font].h, s) end,
        drawDividerH = function(_, _, y) W.lines[#W.lines + 1] = y end,
        drawStatusDot = function(_, x, y, _, d) put("dot", x, y, d, d, "dot") end, fillBarCompactH = function() return 7 end,
        drawFillBar = function(_, x, y, w, _, _, _, h) put("bar", x, y, w, h, "bar") end,
        mouseIn = function(_, x, y, w, h) return W.mouse ~= nil and W.mouse.x >= x and W.mouse.x < x + w and W.mouse.y >= y and W.mouse.y < y + h end,
    }, { __index = function() return function() return 0 end end })
    local M = setmetatable({
        buttonW = function(s) return math.max(measure(z.f3, s) + T.sp.buttonPadX * 2, T.px(60)) end,
        drawButton = function(_, x, y, w, h, s)
            local bh = T.buttonH - T.px(4)
            local by = y + math.floor((h - bh) / 2)
            put("button", x, by, w, bh, s)
            return x, by, w, bh
        end,
        drawNeedsLine = function(_, x, y, w, s) put("text", x, y, w, T.fontF2H, s); return T.fontF2H end,
        drawCardBackBar = function(_, _, _, _, _, _, _, _, rects) rects.back = { x = 0, y = 0, w = 1, h = 1 }; return 24 end,
        drawIconButton = function(_, x, y, sz) put("key", x, y, sz, sz, "key") end,
        drawCategoryRow = function() return 20 end, bandH = function() return 40 end,
    }, { __index = function() return function() return 0 end end })
    ZeD = {
        T = T, Atoms = A, Molecules = M, Disclose = { split = function(l) return l, {} end, needsLine = function() return "needs" end },
        TM = { MeasureStringX = function(_, f, s) return measure(f, s) end, getFontHeight = function(_, f) return FACES[f].h end },
        textCase = function(s) return s end, colorBlend = function() return col end, Help = { set = function(_, s) W.help = s end }, uiSound = function() end,
        tr = function(k, ...)
            local s = lang.text[k] or (lang.game and lang.game[k]) or k
            for i = 1, select("#", ...) do s = s:gsub("%%" .. i, (tostring(select(i, ...)):gsub("%%", "%%%%"))) end
            return s
        end,
        MechanicsTab = { _h = setmetatable({ now = function() return W.t end, stamp = function(s, id, _, y, _, h) s.byId = s.byId or {}; s.byId[id] = { y = y, h = h } end, focusFor = function() end,
            vehicleName = function(v) return v.name end, overallCond = function() return 64 end }, { __index = function() return function() return 0 end end }) },
        AnimalsData = setmetatable({ getDisplayName = function(a) return a.name end, getAnimalType = function() return "cow" end,
            isFemale = function() return true end, getHealth = function() return 80 end, getStress = function() return 0 end,
            getHealthText = function() return "ok" end, getStressText = function() return "calm" end, getAgeText = function() return "2" end, getWeight = function() return 400 end, canSee = function() return true end },
            { __index = function() return function() return nil end end }),
    }
    -- (the Overall row's own drawing, cut from Molecules.lua)
    for _, n in ipairs({ "drawStatRow", "drawStatRowDot" }) do
        assert(loadstring(MOLECULES:match("\n(function ZeD%.Molecules%." .. n .. "%(.-\nend)\n"), "@" .. n))()
    end
    assert(loadstring(readFile("42/media/lua/client/ZeD/MechTrailer.lua"), "@MechTrailer.lua"))()
    getText = function(k) return lang.game and lang.game[k] or k == "IGUI_FeedingTroughUI_Water" and "Water" or k end
    W.panel = setmetatable({
        drawText = function(_, s, x, y, _, _, _, _, font) put("text", x, y, measure(font, s), FACES[font].h, s) end,
        drawTextRight = function() error("not here") end,
    }, { __index = function() return function() return 0 end end })
    return ZeD.MechTrailer, T
end
local function apart(ink, x, w)
    for i, a in ipairs(ink) do
        if a.x < x or a.x + a.w > x + w then return false, "'" .. a.s .. "' leaves the list" end
        for j = i + 1, #ink do
            local b = ink[j]
            if a.x < b.x + b.w and b.x < a.x + a.w and a.y < b.y + b.h and b.y < a.y + a.h then
                return false, "'" .. a.s .. "' over '" .. b.s .. "'"
            end
        end
    end
    return true
end

-- the page: an animal in his hands and one at each distance, 0 to 9 tiles off (past 3 the game calls it too far)
local LIST = { { "beside the picture", 240 }, { "over the picture", 220 } }
for _, z in ipairs(SIZES) do
    for _, li in ipairs(LIST) do
        for _, lang in ipairs(LANGS) do
            local TR, T = load(z, lang)
            local at = z.name .. ", " .. li[1] .. ", " .. lang.id
            local near = {}
            for d = 0, 9 do near[#near + 1] = { name = "Bess", d = d, getAnimalID = function() return d end, getData = function() return {} end, getAnimalTrailerSize = function() return 100 end } end
            local held = { cls = "AnimalInventoryItem", getType = function() return "Animal" end,
                           getAnimal = function() return { name = "Bess", getAnimalTrailerSize = function() return 100 end } end }
            W.chr = { getPrimaryHandItem = function() return held end }
            local sq = { getAnimals = function() return jlist(near) end, getDeadBodys = function() return jlist({}) end,
                         getX = function() return 6 end, getY = function() return 6 end, getZ = function() return 0 end }
            getSquare = function(x, y) if x == 6 and y == 6 then return sq end return nil end
            local v = { getId = function() return 1 end, getSquare = function() return sq end, getPartById = function() return nil end,
                        canAddAnimalInTrailer = function() return true end, getAreaDist = function(_, _, a) return a.d end }
            local x, cw = 5, T.px(li[2]) - T.sp.scrollbarW
            local s = { collapsed = {}, trModels = {} }
            local bottom = TR.drawSections(W.panel, nil, s, x, 0, cw, v, W.chr, nil, nil)
            local rows, whole, why = {}, 0, nil
            for _, k in ipairs(W.ink) do if k.kind == "button" then rows[#rows + 1] = k end end
            local ok, d = apart(W.ink, x, cw)
            check("APART " .. at, ok and #rows == 11, d or #rows)
            local want = { ZeD.tr("UI_ZeD_Veh_InYourHands"), ZeD.tr("UI_ZeD_Veh_AtBack"), ZeD.tr("UI_ZeD_Veh_TileFromBack", 1) }
            for n = 2, 9 do want[#want + 1] = ZeD.tr("UI_ZeD_Veh_TilesFromBack", n) end
            for _, w in ipairs(want) do
                local hit = false
                for _, k in ipairs(W.ink) do if k.s == w then hit = true end end
                if hit then whole = whole + 1 else why = why or w end
            end
            check("WHOLE " .. at, whole == #want, why)
            -- (353, C8) a controller on Put in brings the whole row into sight: its stop knows the row's foot
            local feet, n = 0, 0
            for id, st in pairs(s.byId or {}) do
                if id:find("^mech:load:") then
                    n = n + 1
                    for _, ly in ipairs(W.lines) do if st.foot == ly + T.px(1) then feet = feet + 1 end end
                end
            end
            check("FOOT " .. at, n == 11 and feet == 11, feet .. " of " .. n)
            -- the lines: one under each row, 6 units clear of the button over it and of the next one
            local clear = #W.lines == 11 and W.lines[11] < bottom
            for i, r in ipairs(rows) do
                local up, dn = W.lines[i - 1], W.lines[i]
                if up and r.y - (up + 1) < T.px(6) then clear = false end
                if not dn or dn - (r.y + r.h) < T.px(6) then clear = false end
            end
            for _, k in ipairs(W.ink) do
                for _, ly in ipairs(W.lines) do if ly >= k.y and ly < k.y + k.h then clear = false end end
            end
            check("LINES " .. at, clear)
        end
    end
end

-- the animal's card: the water he carries, in a bag with a long name
for _, z in ipairs(SIZES) do
    for _, lang in ipairs(LANGS) do
        local TR, T = load(z, lang)
        local bag = { getContainingItem = function() return { getName = function() return "Large Military Backpack of the Survivor" end } end }
        local bottle = { getName = function() return "Bottle" end, getContainer = function() return bag end,
                         getFluidContainer = function() return { getAmount = function() return 1 end } end }
        local cow = { name = "Bess", getAnimalID = function() return 7 end, isDead = function() return false end,
                      getAnimalTrailerSize = function() return 100 end, getStats = function() return { get = function(_, k) return k == "stress" and 0 or 0.6 end } end }
        W.chr = { getPrimaryHandItem = function() end, getSecondaryHandItem = function() end, getPlayerNum = function() return 0 end,
                  getInventory = function() return { getAllWaterFluidSources = function() return jlist({ bottle }) end, getAllEvalRecurse = function() return jlist({}) end } end }
        local v = { getId = function() return 1 end, getPartById = function() return nil end, getAnimals = function() return jlist({ cow }) end, getAnimalTrailerSize = function() return 400 end, getCurrentTotalAnimalSize = function() return 100 end }
        local s = { collapsed = {}, cardScroll = 0, animal = cow, animalId = 7 }
        TR.drawBand = function() return 0 end
        local drew, e = pcall(TR.renderAnimal, W.panel, { playerNum = 0 }, s, 0, 0, T.px(240), 600, v, W.chr)
        local btn, ok, d = nil, drew, e
        for _, k in ipairs(W.ink) do if k.kind == "button" and k.s == "Water" then btn = k end end
        for _, k in ipairs(W.ink) do
            if btn and k ~= btn and k.y < btn.y + btn.h and btn.y < k.y + k.h and k.x + k.w > btn.x then ok, d = false, k.s end
        end
        check("MEAL " .. z.name .. ", " .. lang.id, ok and btn ~= nil, d)
    end
end

-- the trailer's own rows, as wide as each pane that holds them: the half card (220 units), the full card's right pane
-- (480 less the list's 240 and the line between) and a wide one
local function box(kg)
    local egg = { getFullType = function() return "Base.Corn" end, getType = function() return "Corn" end, getDisplayName = function() return "Corn" end }
    return { getItemContainer = function() return { getItems = function() return jlist({ egg, egg }) end, getCapacityWeight = function() return kg end } end,
             getContainerCapacity = function() return 50 end }
end
local function aboard(kind, size, thirst, dead)
    return { name = kind, getAnimalID = function() return 1 end, isDead = function() return dead == true end, getAnimalTrailerSize = function() return size end,
             getStats = function() return { get = function(_, k) return k == "thirst" and thirst or 0 end } end }
end
-- (thirst counts from 0.1, as the game offers water)
local LOADS = {
    { "two thirsty", { aboard("Bess", 200, 0.9), aboard("Woolly", 100, 0.1) }, 300, "UI_ZeD_Veh_SpaceLeft", 200, 2, 2 },
    { "one of them thirsty, one dead", { aboard("Bess", 200, 0.09), aboard("Woolly", 100, 0.4), aboard("Dolly", 80, 1, true) }, 380, "UI_ZeD_Veh_SpaceLeft", 120, 1, 2 },
    { "watered, more than it holds", { aboard("Bess", 350, 0.09), aboard("Bella", 350, 0) }, 700, "UI_ZeD_Veh_SpaceOver", 200, 0, 2 },
    { "a dead one alone", { aboard("Bess", 200, 1, true) }, 200, "UI_ZeD_Veh_SpaceLeft", 300, 0, 0 },
    { "nobody", {}, 0, "UI_ZeD_Veh_SpaceLeft", 500, 0, 0 },
}
for _, z in ipairs(SIZES) do
    for _, pw in ipairs({ 220, 239, 460 }) do
        for _, lang in ipairs(LANGS) do
            local TR, T = load(z, lang)
            local G, x, sw = lang.game, 10, T.px(pw) - T.sp.scrollbarW - 2 * T.px(10)
            local open, inside, used
            local parts = { TrailerAnimalFood = box(12.5), TrailerAnimalEggs = box(0.4),
                TrunkDoor = { getDoor = function() return { isOpen = function() return open end } end, getInventoryItem = function() return {} end } }
            local v = { getId = function() return 1 end, getPartById = function(_, id) return parts[id] end, getAnimalTrailerSize = function() return 500 end,
                        getAnimals = function() return jlist(inside) end, getCurrentTotalAnimalSize = function() return used end, getVehicleTowing = function() end,
                        getVehicleTowedBy = function() return { name = "Chevalier D6 of the Fire Department" } end }
            W.chr = { getPlayerNum = function() return 0 end }
            -- the page drawn once more, the pointer at (mx, my) or nowhere; what it wrote, and what the help line says
            local function draw(mx, my)
                local s = { trModels = {} }
                W.t, W.ink, W.help, W.mouse = W.t + 1000, {}, nil, mx and { x = mx, y = my } or nil
                TR.prepare(s, v, W.chr)
                local ok, e = pcall(TR.drawSummary, W.panel, {}, s, x, 0, sw, v, W.chr, true)
                return ok, e
            end
            for _, st in ipairs({ "open", "shut" }) do
                local at = z.name .. ", " .. pw .. ", " .. lang.id .. ", " .. st
                open, inside, used = st == "open", LOADS[1][2], LOADS[1][3]
                local ok, e = draw()
                local rows, n = {}, 0   -- (the three rows with a button; the needs line is the row's own under them)
                for _, b in ipairs(W.ink) do
                    if b.kind == "button" then
                        n = n + 1; rows[n] = {}
                        for _, k in ipairs(W.ink) do if k.y < b.y + b.h and b.y < k.y + k.h then rows[n][#rows[n] + 1] = k end end
                    end
                end
                local why = not ok and e or n ~= 3 and n .. " rows" or nil
                for i = 1, n do
                    local a, d = apart(rows[i], x, sw)
                    if not a then why = why or d end
                end
                check("LID " .. at .. ": nothing over anything", why == nil, why)
                local function has(i, s, kind) for _, k in ipairs(rows[i] or {}) do if (s and k.s == s) or (kind and k.kind == kind) then return k end end end
                local word = lang.text[open and "UI_ZeD_Veh_StOpen" or "UI_ZeD_Animals_BadgeShut"]
                check("LID " .. at .. ": the state and the button whole", has(1, word) and has(1, open and G.UI_Close or lang.text.UI_ZeD_Open), word)
                -- the names: whole where the row's words leave the room, else begun and cut (no room at all: none)
                local eggs = lang.text.UI_ZeD_Animals_Eggs
                for i, nm in ipairs({ G.IGUI_VehiclePartTrunkDoor, G.IGUI_ItemCat_Food, eggs }) do
                    local left = x + sw
                    for _, k in ipairs(rows[i] or {}) do if k.x > x and k.kind ~= "bar" and k.s ~= "Corn | 2" then left = math.min(left, k.x) end end
                    local first
                    for _, k in ipairs(rows[i] or {}) do if k.x == x then first = k.s end end
                    local fits = measure(z.f1, nm) <= left - T.px(6) - x
                    check("LID " .. at .. ": " .. nm .. (fits and " whole" or " cut"),
                        first ~= nil and (first == nm) == fits and (fits or first == "" or first:sub(-3) == "..."), first)
                end
                local lab
                for _, k in ipairs(rows[1] or {}) do if k.x == x then lab = k end end
                draw(lab and x + 1, lab and lab.y + 1)
                local says = lab and lab.s ~= G.IGUI_VehiclePartTrunkDoor and G.IGUI_VehiclePartTrunkDoor .. " " .. word or nil
                check("LID " .. at .. ": pointing at a cut name says it whole, a whole one nothing", W.help == says, W.help)
                if pw == 460 or (lang.id == "EN" and pw == 239) then
                    check("LID " .. at .. ": the bars stand", has(2, nil, "bar") and has(3, nil, "bar"))
                end
                if pw == 460 then check("LID " .. at .. ": what is inside", has(2, "Corn | 2") and has(3, "Corn | 2")) end
            end
            -- ABOARD: every row, the lid open for one load and shut for the next
            for li, ld in ipairs(LOADS) do
                local at = z.name .. ", " .. pw .. ", " .. lang.id .. ", " .. ld[1]
                open, inside, used = li % 2 == 1, ld[2], ld[3]
                local ok, e = draw()
                local a, d = apart(W.ink, x, sw)
                check("ABOARD " .. at .. ": nothing over anything, on any row", ok and a, ok and d or e)
                if lang.id == "EN" then
                    local whole = false
                    for _, k in ipairs(W.ink) do if k.s == ZeD.tr("UI_ZeD_Veh_SpaceLeft", ld[3], 500, ld[5]) then whole = true end end
                    if li < 3 then check("ABOARD " .. at .. ": what is left is said, on the half card too", whole) end
                end
                local alive = ld[7]
                local vals = { { ZeD.tr("UI_ZeD_Veh_Space"), ZeD.tr(ld[4], ld[3], 500, ld[5]), ld[4] == "UI_ZeD_Veh_SpaceOver" } }
                if alive > 0 then vals[2] = { G.IGUI_Animal_Thirsty, ld[6] > 0 and ZeD.tr("UI_ZeD_Veh_ThirstyCount", ld[6], alive) or G.IGUI_None, true } end
                local ink = W.ink
                for _, r in ipairs(vals) do
                    local name, val, dot = r[1], r[2], r[3] and T.px(5) + T.px(7) or 0
                    local short, num, lab = val:match("^(.-) | ") or val, nil, nil
                    for _, k in ipairs(ink) do if k.kind == "text" and k.x > x and (k.s == val or k.s == short) then num = k end end
                    for _, k in ipairs(ink) do if num and k.x == x and k.y < num.y + num.h and num.y < k.y + k.h then lab = k end end
                    local room = measure(z.f1, name) + T.px(4) + dot + measure(z.f3, val) <= sw   -- (a word's space between them)
                    check("ABOARD " .. at .. ": " .. name .. (room and ": all of it" or ": its number whole, the name begun"),
                        num and lab and (not room and (num.s == short and (lab.s == name or lab.s == "" or lab.s:sub(-3) == "...")) or num.s == val and lab.s == name),
                        lab and (lab.s .. " / " .. num.s) or "no row")
                    -- the pointer at the row's start, in its middle and on the number's end
                    local said, want = {}, not room and name .. " " .. val or nil
                    for _, mx in ipairs(num and { x + 1, x + math.floor(sw / 2), x + sw - 1 } or {}) do
                        draw(mx, num.y + 1)
                        said[#said + 1] = W.help or "nothing"
                    end
                    local all = #said == 3
                    -- (a value with no part to leave out, "None", stands whole: the cut name alone says it)
                    if short == val then all = all and said[1] == (want or "nothing")
                    else for _, t in ipairs(said) do all = all and t == (want or "nothing") end end
                    check("ABOARD " .. at .. ": " .. name .. (room and ": nothing more to say" or ": the help line says it whole"), all, table.concat(said, "; "))
                end
                if alive == 0 then
                    local none = true
                    for _, k in ipairs(ink) do if k.s == G.IGUI_Animal_Thirsty then none = false end end
                    check("ABOARD " .. at .. ": nobody to water, no row for it", none)
                end
            end
        end
    end
end

print("trailer_rows_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
