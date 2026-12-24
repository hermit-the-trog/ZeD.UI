-- ZeDUI/tools/qa/words_in_place_sim.lua  (Dec 24 2026; QA's F6 and F21): words that must fit where they stand
-- With no game running.
--   * F6 a recipe not yet learned, on its preview: "With to know the recipe you could make it." The two functions that
--     make the sentence are cut from Molecules.lua and run with every language's own UI.json, and what comes out is held
--     against the sentence as it should read
--   * F21 the button Open said "is open" in many languages: every press asks for ZeD's own verb now (UI_ZeD_Open), and
--     the game's IGUI_Open is left to the chicken hutch's state and to the icons of the game's own menus
-- What it can't show: the words drawn on a card, how a line breaks (in the game).
-- Run from the repo root:  lua51 ZeDUI/tools/qa/words_in_place_sim.lua
-- It prints FAIL lines and a last line "words_in_place_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]words_in_place_sim%.lua$", "")
local LUA = ROOT .. "42/media/lua/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function read(p) local f = assert(io.open(ROOT .. p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r\n", "\n")) end
local function cut(src, from) local a = assert(src:find(from, 1, true), from); local b = select(2, src:find("\nend\n", a, true)); return src:sub(a, b) end
local LANGS = { "AR", "CA", "CH", "CN", "CS", "DA", "DE", "EN", "ES", "ES_CL", "ES_MX", "FI", "FR", "HU", "ID", "IT", "JP", "KO", "NL", "NO", "PL",
    "PT", "PTBR", "RO", "RU", "TH", "TR", "UA" }
local TEXT = {}
for _, l in ipairs(LANGS) do
    local t = {}
    for k, v in read("42/media/lua/shared/Translate/" .. l .. "/UI.json"):gmatch('\n%s*"([%w_]+)": "([^\n]*)",?%s*%f[\n]') do t[k] = v end
    TEXT[l] = t
end

-- ---------------------------------------------------------------------------
-- F6: "With <what is needed> you could <do it>." and "<Craft> needs <what is needed>.": one word stands in both
-- ---------------------------------------------------------------------------
do
    local lang
    ZeD = { tr = function(k, ...)
        local s = TEXT[lang][k] or k
        for i, v in ipairs({ ... }) do s = s:gsub("%%" .. i, (tostring(v):gsub("%%", "%%%%"))) end
        return s
    end, btnCase = function(s) return s end }
    local mo = read("42/media/lua/client/ZeD/Molecules.lua")
    local DS = {}
    assert(loadstring("local DS = ...\n" .. cut(mo, "function DS.needsLine(v)") .. cut(mo, "function DS.rowText(hidden)")))(DS)
    -- the verb as the preview card makes it (ObjectCardPreview.lua, def.refresh)
    local pv = read("42/media/lua/client/ZeD/ObjectCardPreview.lua")
    check("F6 the preview asks for these words", pv:find('if rd and rd.learned == false then needs = ZeD.tr("UI_ZeD_Preview_NeedLearn")', 1, true)
        and pv:find('needs = needs, hint = ZeD.tr("UI_ZeD_Preview_HintGo")', 1, true))
    local READS = {
        AR = { "Con la receta aprendida podrías fabricarlo.", "X requiere la receta aprendida." },
        CA = { "Amb la recepta apresa podries fer-ho.", "X: cal la recepta apresa." },
        CH = { "有 已學會的配方 就能合成。", "X 需要 已學會的配方。" },
        CN = { "有 已学会的配方 就能制作。", "X 需要 已学会的配方。" },
        CS = { "S tímto (znát recept) by šlo: vyrobit to.", "X vyžaduje: znát recept." },
        DA = { "Med kendskab til opskriften kunne du lave den.", "X kræver kendskab til opskriften." },
        DE = { "Hättest du Kenntnis des Rezepts, könntest du es herstellen.", "X braucht Kenntnis des Rezepts." },
        EN = { "With the recipe learned you could make it.", "X needs the recipe learned." },
        ES = { "Con la receta aprendida podrías fabricarlo.", "X requiere la receta aprendida." },
        ES_CL = { "Con la receta aprendida podrías fabricarlo.", "X requiere la receta aprendida." },
        ES_MX = { "Con la receta aprendida podrías fabricarlo.", "X requiere la receta aprendida." },
        FI = { "Jos sinulla olisi reseptin osaaminen, voisit tehdä sen.", "X: tarvitaan reseptin osaaminen." },
        FR = { "Avec la connaissance de la recette, vous pourriez le fabriquer.", "X nécessite la connaissance de la recette." },
        HU = { "Ha van megtanult recept, elkészítheted.", "X: kell hozzá megtanult recept." },
        ID = { "Dengan resep yang sudah dipelajari Anda bisa membuatnya.", "X butuh resep yang sudah dipelajari." },
        IT = { "Con la ricetta appresa potresti crearlo.", "X richiede la ricetta appresa." },
        JP = { "習得済みのレシピがあれば、作ることができます。", "Xには習得済みのレシピが必要です。" },
        KO = { "배운 레시피 있으면 만들기 가능.", "X: 배운 레시피 필요." },
        NL = { "Met kennis van het recept kun je het maken.", "X vereist kennis van het recept." },
        NO = { "Med kjennskap til oppskriften kunne du lage den.", "X trenger kjennskap til oppskriften." },
        PL = { "Gdy masz: znajomość przepisu, możesz: zrobić to.", "X, potrzebne: znajomość przepisu." },
        PT = { "Com a receita aprendida poderias fazê-lo.", "X requer a receita aprendida." },
        PTBR = { "Com a receita aprendida você poderia fazê-lo.", "X exige a receita aprendida." },
        RO = { "Cu rețeta cunoscută ai putea face asta.", "X cere rețeta cunoscută." },
        RU = { "Нужно: знать рецепт. Тогда можно: сделать это.", "X. Нужно: знать рецепт." },
        TH = { "ถ้ามี ความรู้เรื่องสูตรนี้ คุณจะ ทำมัน ได้", "X ต้องใช้ ความรู้เรื่องสูตรนี้" },
        TR = { "yapmak için gereken: tarifi bilmek.", "X: tarifi bilmek gerekir." },
        UA = { "Щоб зробити це, потрібно: знати рецепт.", "X - потрібно: знати рецепт." },
    }
    for _, l in ipairs(LANGS) do
        lang = l
        local v = { label = "X", needs = ZeD.tr("UI_ZeD_Preview_NeedLearn"), hint = ZeD.tr("UI_ZeD_Preview_HintGo") }
        local folded, line = DS.rowText({ v }), DS.needsLine(v)
        check("F6 " .. l .. ": the folded row reads as a sentence", folded == READS[l][1], folded)
        check("F6 " .. l .. ": the line under the grayed button too", line == READS[l][2], line)
    end
end

-- ---------------------------------------------------------------------------
-- F21: the press Open is a verb, and every press asks for it
-- ---------------------------------------------------------------------------
do
    local VERB = { AR = "Abrir", CA = "Obrir", CH = "開啟", CN = "打开", CS = "Otevřít", DA = "Åbn", DE = "Öffnen", EN = "Open", ES = "Abrir",
        ES_CL = "Abrir", ES_MX = "Abrir", FI = "Avaa", FR = "Ouvrir", HU = "Nyitás", ID = "Buka", IT = "Apri", JP = "開く", KO = "열기",
        NL = "Openen", NO = "Åpne", PL = "Otwórz", PT = "Abrir", PTBR = "Abrir", RO = "Deschide", RU = "Открыть", TH = "เปิด", TR = "Aç", UA = "Відкрити" }
    -- what the game's IGUI_Open says in 42.23, where it is a state ("is open"; JP and KO "open or shut")
    local STATE = { ES = "Abierto", ES_MX = "Abierto", HU = "Kinyitva", IT = "Aperto", JP = "開閉状態", KO = "개폐 상태", PL = "Otwarte", PTBR = "Aberto",
        RU = "Открыто", TR = "Açık", UA = "Відкрито" }
    for _, l in ipairs(LANGS) do
        local w = TEXT[l]["UI_ZeD_Open"]
        check("F21 " .. l .. ": the press is a verb", w == VERB[l] and w ~= STATE[l], w)
    end
    -- every place that asks for the word, comments left out: [file] = how many times
    local PRESS = { ["FacePop.lua"] = 1, ["InventoryRenderer.lua"] = 1, ["MechTrailer.lua"] = 3, ["ObjectCardDishwasher.lua"] = 1,
        ["ObjectCardLaundry.lua"] = 1, ["Organisms.lua"] = 3, ["ZeD_MainMenuDesktop.lua"] = 1, ["ZeD_MainMenuDocs.lua"] = 2,
        ["ZeD_MainMenuMemoriam.lua"] = 2, ["ZeD_MainMenuNotes.lua"] = 1 }
    local function count(s, what) local n = 0; for _ in s:gmatch('"' .. what .. '"') do n = n + 1 end return n end
    for name, n in pairs(PRESS) do
        local s = read("42/media/lua/client/ZeD/" .. name):gsub("%-%-[^\n]*", "")
        check("F21 " .. name .. ": its presses ask for ZeD's word", count(s, "UI_ZeD_Open") == n, count(s, "UI_ZeD_Open"))
        check("F21 " .. name .. ": and not for the game's", count(s, "IGUI_Open") == 0, count(s, "IGUI_Open"))
    end
    local hutch = read("42/media/lua/client/ZeD/ObjectCardHutch.lua")
    check("F21 the chicken hutch's tag is a state and stays the game's word", hutch:find('return ZeD.tr("IGUI_Open"), T.positive', 1, true) ~= nil)
end

print("words_in_place_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
