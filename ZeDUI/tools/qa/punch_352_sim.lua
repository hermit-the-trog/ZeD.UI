-- Punch 352 (the director's three answers, Dec 23 2026): a saved outfit or sandbox preset of the same name asks before it is
-- replaced; an animal's page shows the traits the game acts on and no others; the chat menu's Name color is a palette again.
-- The real functions are cut out of their files and run over stand-ins.
local ROOT = (debug.getinfo(1, "S").source:sub(2):gsub("\\", "/"):match("^(.*)/ZeDUI/tools/qa/") or ".") .. "/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function read(path)
    local f = io.open(path, "rb"); if not f then return "" end
    local s = f:read("*a"); f:close(); return (s:gsub("\r\n", "\n"))
end
local function cut(src, pat, name)
    local body = src:match(pat)
    check(name .. " found", body ~= nil)
    return body or ""
end
local Z = ROOT .. "42/media/lua/client/ZeD/"
local PZ = os.getenv("PZ_LUA") or "E:/Project Zomboid/steamapps/common/ProjectZomboid/media/lua"

local typed, shown = "", false
local function newField()
    return { setText = function(_, t) typed = t end, getText = function() return typed end, setVisible = function(_, v) shown = v end,
             focus = function() end, isFocused = function() return false end, unfocus = function() end }
end
local strip          -- the last band drawn: { ask =, [id] = { fn, kind } }
local function stripSpecs(self, _, _, _, left, right, ask)
    strip = { ask = ask }
    for _, t in ipairs({ left, right }) do for _, b in ipairs(t) do strip[b[1]] = { fn = b[3], kind = b[4], label = b[2] } end end
    self._specs = {}
    return 0
end
local stop           -- the name's controller stop in the last band drawn
UI = { stripSpecs = stripSpecs, styleEntry = function() end, fieldStop = function(_, _, id) stop = id end }
MM = { ctx = {}, clickSound = function() end }
ZeD = { T = { px = function(n) return n end }, tr = function(k, a) return a and (k .. ":" .. a) or k end }
getText = function(k) return k end

-- ---------------------------------------------------------------------------------------------- outfits
do
    local src = read(Z .. "ZeD_MainMenuLooks.lua")
    local code = cut(src, "(function ZeD_MMLooks:saveOutfit.-\nend\n)", "saveOutfit")
        .. cut(src, "(function ZeD_MMLooks:renameOutfit.-\nend\n)", "renameOutfit")
        .. cut(src, "(function ZeD_MMLooks:commitText[^\n]*\n)", "commitText")
        .. cut(src, "(local SAFE_ANSWER = .-\nfunction ZeD_MMLooks:setConfirm.-\nend\n)", "setConfirm")
        .. cut(src, "(function ZeD_MMLooks:buildStrip.-\nend\n)", "buildStrip")
        .. cut(src, "(function ZeD_MMLooks:joyB%(%).-\nend\n)", "joyB") .. cut(src, "(function ZeD_MMLooks:keyEscape.-\nend\n)", "keyEscape")
    ZeD_MMLooks = {}
    local file, writes = { Mine = "a", Work = "b" }, {}
    local V = { savedBuilds = { options = { "Mine", "Work" }, selected = 1 } }
    function V:saveBuildValidate(t) return t ~= "" and not t:find("[/\\:;\"]") end
    function V:saveBuildStep2(btn) local n = btn.parent.entry:getText(); file[n] = "new"; writes[#writes + 1] = n end
    looks = function() return V end
    CharacterCreationMain = { readSavedOutfitFile = function() local t = {}; for k, v in pairs(file) do t[k] = v end; return t end }
    assert(loadstring(code, "@looks"))()
    local w = setmetatable({ field = newField(), confirm = false, focusId = "outfits" }, { __index = ZeD_MMLooks })
    w:setConfirm("save")
    check("the loaded outfit's name is offered", typed == "Mine", typed)
    w:commitText()          -- (Return in the field)
    check("a name in use asks first, nothing written", w.confirm == "replace" and #writes == 0, w.confirm)
    check("the question lands on Cancel, the field away", w.focusId == "confirm:no" and shown == false, w.focusId)
    w:buildStrip(0, 40, 800)
    check("the band names the outfit", strip.ask == "UI_ZeD_Looks_AskReplaceOutfit:Mine", strip.ask)
    check("Replace is red, Cancel is there", strip["confirm:yes"] and strip["confirm:yes"].kind == "danger" and strip["confirm:no"] ~= nil)
    typed = ""
    strip["confirm:no"].fn()
    check("Cancel goes back to the name, still typed", w.confirm == "save" and typed == "Mine" and shown == true, typed)
    w:saveOutfit(); w:buildStrip(0, 40, 800); strip["confirm:yes"].fn()
    check("Replace writes it once and shuts the band", #writes == 1 and file.Mine == "new" and w.confirm == false, #writes)
    check("the stop it was asked from comes back", w.focusId == "outfits", w.focusId)
    w:setConfirm("save"); typed = "Sunday"; w:saveOutfit()
    check("a new name saves at once", #writes == 2 and writes[2] == "Sunday" and w.confirm == false)
    w:setConfirm("save"); typed = "a/b"; w:saveOutfit()
    check("a name the game refuses writes nothing and asks nothing", #writes == 2 and w.confirm == "save")
    -- B and Escape on the question: one step back, as its Cancel; once more shuts the band
    for _, key in ipairs({ "joyB", "keyEscape" }) do
        w:setConfirm("save"); typed = "Work"; w:saveOutfit(); typed = ""
        w[key](w)
        check(key .. " on the question goes back to the name, still typed", w.confirm == "save" and typed == "Work", tostring(w.confirm) .. " " .. typed)
        w[key](w)
        check(key .. " on the name shuts the band, the outfit as it was", w.confirm == false and file.Work == "b" and #writes == 2 and w.focusId == "outfits", w.focusId)
    end
    w:setConfirm("save"); stop = nil; w:buildStrip(0, 40, 800)
    check("a controller reaches the name", stop == "field:band", stop)
    w:setConfirm(false)
end

-- The Is Your Life's page: the same functions, its own band
do
    local src = read(Z .. "ModSupport/TIYL_Looks.lua")
    local code = cut(src, "(function ZeD_TIYLLooks:buildFoot.-\nend\n)", "buildFoot")
    ZeD_TIYLLooks = {}
    Z_ = { btn = function(id, label, fn, kind) return { id = id, label = label, fn = fn, kind = kind } end }
    MM.ui, MM.bandH, MM.bandFieldX = UI, function() return 40 end, function() return 10 end
    looks = function() return nil end
    assert(loadstring("local Z = Z_\n" .. code, "@tiyl"))()
    local foot
    local said = {}
    local w = setmetatable({ confirm = "replace", _replaceName = "Mine", width = 800, height = 600, _specs = {}, drawFoot = function(_, btns, ask) foot = { btns = btns, ask = ask } end,
        saveOutfit = function(_, yes) said[#said + 1] = yes and "replaced" or "asked" end, renameOutfit = function() said[#said + 1] = "back" end }, { __index = ZeD_TIYLLooks })
    w:buildFoot()
    check("its band asks too", foot and foot.ask == "UI_ZeD_Looks_AskReplaceOutfit:Mine" and #foot.btns == 2, foot and foot.ask)
    if foot and #foot.btns == 2 then foot.btns[1].fn(); foot.btns[2].fn() end
    check("with Cancel back to the name and a red Replace", said[1] == "back" and said[2] == "replaced" and foot.btns[2].kind == "danger")
    w.confirm, w.field, w.stripH, stop = "save", newField(), function() return 48 end, nil
    w:buildFoot()
    check("a controller reaches the name there too", stop == "field:band", stop)
    local tr2 = read(Z .. "ModSupport/TIYL_Traits.lua")
    check("its Traits page steps back from the question the same way", tr2:find('function ZeD_TIYLTraits:back()\n    if self.confirm == "replace" then self:renameBuild(); return end', 1, true) ~= nil
        and tr2:find('function ZeD_TIYLTraits:keyEscape()\n    if self.confirm == "replace" then self:renameBuild(); return true end', 1, true) ~= nil)
end

-- ---------------------------------------------------------------------------------------------- sandbox presets
do
    local src = read(Z .. "ZeD_MainMenuSandbox.lua")
    local code = cut(src, "(local function ownPreset.-\nend\n)", "ownPreset")
        .. cut(src, "(local function goodName.-\nend\n)", "goodName") .. cut(src, "(local function asFiled.-\nlocal function holds.-\nend\n)", "holds")
        .. cut(src, "(function ZeD_MMSandbox:savePreset.-\nend\n)", "savePreset")
        .. cut(src, "(function ZeD_MMSandbox:commitText.-\nend\n)", "commitText")
        .. cut(src, "(local SAFE_ANSWER = .-\nfunction ZeD_MMSandbox:setConfirm.-\nend\n)", "setConfirm")
        .. cut(src, "(function ZeD_MMSandbox:buildStrip.-\nend\n)", "buildStrip")
        .. cut(src, "(function ZeD_MMSandbox:renamePreset.-\nend\n)", "renamePreset")
        .. cut(src, "(function ZeD_MMSandbox:joyB%(%).-\nend\n)", "joyB") .. cut(src, "(function ZeD_MMSandbox:keyEscape.-\nend\n)", "keyEscape")
    ZeD_MMSandbox = {}
    local writes = {}
    local S = { presets = { { name = "Apocalypse", userDefined = false }, { name = "Mine", userDefined = true } }, presetList = { selected = 2 } }
    function S:settingsFromUI() end
    function S:onPresetChange() end
    function S:loadPresets()
        local n = writes[#writes]
        for _, p in ipairs(self.presets) do if p.userDefined and p.name == n then return end end
        self.presets[#self.presets + 1] = { name = n, userDefined = true }
    end
    sand = function() return S end
    comboText = function(_, i) return S.presets[i].name end
    SandboxOptions = { isValidPresetName = function(n) return n ~= "" and not n:find("[/\\:]") end }
    ZeD.Compat = { newSandboxOptions = function() return { savePresetFile = function(_, n) writes[#writes + 1] = n end, getNumOptions = function() return 0 end } end,
                   refuses = function() return false end, isRefused = function() return false end }
    assert(loadstring(code, "@sandbox"))()
    local w = setmetatable({ field = newField(), confirm = false, focusId = "presets", commitCell = function() end, refreshDiff = function() end,
                             preset = function() return S.presets[S.presetList.selected] end }, { __index = ZeD_MMSandbox })
    w:setConfirm("save")
    check("your picked preset's name is offered", typed == "Mine", typed)
    w:commitText()
    check("a preset of yours by that name asks first", w.confirm == "replace" and #writes == 0 and w.focusId == "confirm:no", w.confirm)
    w:buildStrip(0, 40, 800)
    check("the band names the preset, Replace red", strip.ask == "UI_ZeD_Sandbox_AskReplace:Mine" and strip["confirm:yes"].kind == "danger", strip.ask)
    typed = ""; strip["confirm:no"].fn()
    check("Cancel goes back to the name, still typed", w.confirm == "save" and typed == "Mine", typed)
    -- a preset is a file: "mine" is "Mine" to Windows
    typed = "mine"; w:savePreset(); w:buildStrip(0, 40, 800)
    check("another spelling of it asks about the one that would go", w.confirm == "replace" and strip.ask == "UI_ZeD_Sandbox_AskReplace:Mine", strip.ask)
    strip["confirm:yes"].fn()
    check("Replace writes that one and picks it", #writes == 1 and writes[1] == "Mine" and S.presetList.selected == 2 and w.confirm == false, writes[1])
    w:setConfirm("save"); typed = "Apocalypse"; w:savePreset()
    check("a built-in's name asks nothing: no file of yours is lost", #writes == 2 and w.confirm == false and S.presetList.selected == 3, S.presetList.selected)
    w:setConfirm("save"); typed = "Winter"; w:savePreset()
    check("a new name saves at once", #writes == 3 and w.confirm == false)
    for _, key in ipairs({ "joyB", "keyEscape" }) do
        w:setConfirm("save"); typed = "winter"; w:savePreset(); typed = ""
        w[key](w)
        check(key .. " on the question goes back to the name, still typed", w.confirm == "save" and typed == "winter" and #writes == 3, tostring(w.confirm) .. " " .. typed)
        w[key](w)
        check(key .. " on the name shuts the band", w.confirm == false)
    end
    stop = nil; w:setConfirm("save"); w:buildStrip(0, 40, 800); w:setConfirm(false)
    check("a controller reaches the name", stop == "field:band", stop)
    -- a PC that tells capitals apart can hold both: the one of the same letters is the one asked about
    S.presets[#S.presets + 1] = { name = "mine", userDefined = true }
    w:setConfirm("save"); typed = "mine"; w:savePreset()
    check("the preset of the same letters goes first", w.confirm == "replace" and w._replaceName == "mine", w._replaceName)
    w:setConfirm(false)
    -- the windows built on this one never save a preset, or know the question
    for _, f in ipairs({ "ZeD_MainMenuServer.lua", "ZeD_SandboxInGame.lua" }) do
        local s = read(Z .. f)
        check(f .. " has its own band and never saves a preset", s:find(":buildStrip(", 1, true) ~= nil and s:find("savePreset", 1, true) == nil and s:find('setConfirm("save")', 1, true) == nil)
    end
end

-- the words, in every language
do
    local n, bad = 0, {}
    for _, l in ipairs({ "AR", "CA", "CH", "CN", "CS", "DA", "DE", "EN", "ES", "ES_CL", "ES_MX", "FI", "FR", "HU", "ID", "IT", "JP", "KO", "NL", "NO", "PL", "PT", "PTBR", "RO", "RU", "TH", "TR", "UA" }) do
        local s = read(ROOT .. "42/media/lua/shared/Translate/" .. l .. "/UI.json")
        for _, k in ipairs({ "UI_ZeD_Looks_AskReplaceOutfit", "UI_ZeD_Sandbox_AskReplace", "UI_ZeD_Traits_Replace" }) do
            local v = s:match('"' .. k .. '": "([^"]*)"')
            if not v or (k ~= "UI_ZeD_Traits_Replace" and not v:find("%1", 1, true)) then bad[#bad + 1] = l .. " " .. k end
        end
        n = n + 1
    end
    check("the question is there in 28 languages", n == 28 and #bad == 0, table.concat(bad, ", "))
end

-- ---------------------------------------------------------------------------------------------- animals
do
    local keep = ZeD
    ZeD = {}
    dofile(Z .. "AnimalsDisorderCatalog.lua")
    local DC = ZeD.AnimalsDisorderCatalog
    local n = 0
    for _ in pairs(DC.CATALOG) do n = n + 1 end
    check("eighteen traits, the ones the game's code reads", n == 18, n)
    for _, k in ipairs({ "strong", "bully", "weak", "bony", "growSlow", "slowWalking", "brave", "idiot", "feeble", "blind" }) do
        check(k .. " does nothing and does not show", DC.lookup(k) == nil)
    end
    -- each row is a name the game still has
    local defs = read(PZ .. "/shared/Definitions/animal/AnimalGenomeDefinitions.lua"):lower()
    if defs ~= "" then
        for k in pairs(DC.CATALOG) do check(k .. " is one of the game's", defs:find('geneticdisorder["' .. k .. '"]', 1, true) ~= nil) end
    end
    -- two lines said what the game does not do (punch 353, A11): "fidget" cuts the wait between two walks to a tenth
    -- (BaseAnimalBehavior.pickRandomWanderInterval), and "smallEggs" takes 5 to 20 percent of an egg's hunger off (IsoAnimal.createEgg)
    local far, slight = {}, {}
    for l, old in pairs({ AR = "Se aleja", CA = "lluny", CH = "範圍", CN = "范围", CS = "dál", DA = "længere", DE = "weiter", EN = "farther", ES = "Se aleja", ES_CL = "Se aleja", ES_MX = "Se aleja",
        FI = "kauemmas", FR = "loin", HU = "messzebb", ID = "jauh", IT = "Vaga più della", JP = "遠く", KO = "멀리", NL = "verder", NO = "lengre", PL = "dalej", PT = "longe", PTBR = "longe", RO = "departe",
        RU = "дальше", TH = "ไกล", TR = "uzağa", UA = "далі" }) do
        local s = read(ROOT .. "42/media/lua/shared/Translate/" .. l .. "/UI.json")
        local v = s:match('"UI_ZeD_Animals_Dis_Restless_Desc": "([^"]*)"')
        if not v or v:find(old, 1, true) then far[#far + 1] = l end
        v = s:match('"UI_ZeD_Animals_Dis_SmallEggs_Desc": "([^"]*)"')
        if not v or v == "Negligible hunger value" or v:find("Negligible", 1, true) or v:find("Apenas", 1, true) or v:find("kaum", 1, true) or v:find("négligeable", 1, true)
            or v:find("Ничтожн", 1, true) or v:find("Мізерн", 1, true) or v:find("trascurabile", 1, true) or v:find("ごくわずか", 1, true) or v:find("微乎其微", 1, true) then slight[#slight + 1] = l end
    end
    table.sort(far); table.sort(slight)
    check("Restless wanders more often, not farther, in every language", #far == 0, table.concat(far, " "))
    check("Small eggs are a little less filling, not next to nothing", #slight == 0, table.concat(slight, " "))
    ZeD = keep
end

-- ---------------------------------------------------------------------------------------------- the chat's Name color
do
    local src = read(Z .. "ZeD_Chat.lua")
    local code = cut(src, "(C%.PALETTE = %b{})", "PALETTE") .. "\n" .. cut(src, "(function C%.myColor.-\nend\n)", "myColor")
        .. cut(src, "(function C%.setMyColor.-\nend\n)", "setMyColor") .. cut(src, "(function C%.menuItems.-\nend\n)", "menuItems")
    -- (the color kept by ZeD: the block runs as the file loads)
    local keep = 'local COLOR_FILE = "c.txt"\n' .. cut(src, "(function C%.keepColor.-)\n%-%- the chat window's menu: Name color", "keepColor and what runs as the file loads")
    local files = {}
    local function run(version, refuse)
        local core = { c = { r = 0.1, g = 0.1, b = 0.1 }, saves = 0 }
        core.getGameVersion = function() return { getMajor = function() return 42 end, getMinor = function() return version end } end
        core.getMpTextColor = function() local c = core.c; return { getR = function() return c.r end, getG = function() return c.g end, getB = function() return c.b end } end
        core.setMpTextColor = function(_, c) core.c = c end
        core.saveOptions = function() if refuse then error("Core.saveOptions is not available to mods") end; core.saves = core.saves + 1 end
        getCore = function() return core end
        ColorInfo = { new = function(r, g, b) return { r = r, g = g, b = b } end }
        getPlayer = function() return nil end
        ZeD = { logOnce = function(k, e) error(k .. " " .. tostring(e)) end }
        dofile(ROOT .. "42/media/lua/shared/ZeD/GameCompat.lua")
        ZeD.Compat.fileWriter = function(n) local s = ""; return { write = function(_, t) s = s .. t end, close = function() files[n] = s end } end
        ZeD.Compat.fileReader = function(n) local s = files[n]; if not s then return nil end
            return { readLine = function() return (s:gsub("[\r\n]+$", "")) end, close = function() end } end
        C = { _names = {} }
        assert(loadstring("local tr = function(k) return k end\nlocal safe = function(f, d) local ok, r = pcall(f); if ok then return r end; return d end\ngetTextOrNull = function() return nil end\n" .. code .. "\n" .. keep, "@chat"))()
        return core
    end
    for _, v in ipairs({ 22, 23 }) do
        local core = run(v, false)
        local m = C.menuItems()
        check("42." .. v .. ": Name color opens the palette", #m == 1 and m[1].children and #m[1].children == 9 and m[1].onFire == nil)
        m[1].children[6].onFire()
        check("42." .. v .. ": a color is set and saved there and then", core.saves == 1 and core.c.b > 0.9 and C.menuItems()[1].children[6].checked() == true, core.saves)
    end
    -- the game forgets the color at every start: ZeD's file gives it back as the chat's file loads, before anything asks
    do
        MainOptions = nil
        files = {}
        local core = run(23, false)
        check("no pick: the game's own color is left alone", core.c.r == 0.1 and files["c.txt"] == nil, core.c.r)
        C.menuItems()[1].children[5].onFire()
        local e = C.PALETTE[5]
        core = run(23, false)
        check("a picked color is there at the next start", math.abs(core.c.r - e.r) < 0.001 and math.abs(core.c.g - e.g) < 0.001 and math.abs(core.c.b - e.b) < 0.001, core.c.r)
        -- Options' Apply: a color changed there is kept, an Apply that leaves it alone writes nothing
        local pick
        MainOptions = { apply = function(_, close) if pick then getCore():setMpTextColor(pick) end; return close end }
        files = {}
        run(23, false)
        check("Options' Apply hands on what it was given and answers", MainOptions:apply("x") == "x" and files["c.txt"] == nil)
        pick = { r = 0.25, g = 0.5, b = 0.75 }
        MainOptions:apply()
        check("a color changed in Options is kept too", files["c.txt"] ~= nil)
        MainOptions = nil
        core = run(23, false)
        check("and there at the next start", core.c.r == 0.25 and core.c.g == 0.5 and core.c.b == 0.75, core.c.r)
        -- a server gives every new character a color of its own: yours is sent once it has
        do
            local clock, sent, online = 10000, 0, true
            local head = { r = 0.25, g = 0.5, b = 0.75 }
            local me = { getSpeakColour = function() return { getR = function() return head.r end, getG = function() return head.g end, getB = function() return head.b end } end,
                         setSpeakColourInfo = function(_, i) head = { r = i:getR(), g = i:getG(), b = i:getB() } end }
            getTimestampMs, isClient, sendPersonalColor = function() return clock end, function() return online end, function(p) assert(p == me); sent = sent + 1 end
            getPlayer = function() return me end
            local function secs(n) for _ = 1, n * 10 do clock = clock + 100; C.tellColor() end end
            secs(5); check("the same color already: nothing is sent", sent == 0, sent)
            head = { r = 0.9, g = 0.6, b = 0.6 }
            secs(5); check("the server's random color: yours is set and sent, once", sent == 1 and head.r == 0.25 and head.b == 0.75, sent)
            local old = me.setSpeakColourInfo
            me.setSpeakColourInfo = function() end; head = { r = 0.9, g = 0.6, b = 0.6 }
            secs(20); check("a server that insists has the last word", sent == 3, sent)
            local first = me
            me = { getSpeakColour = first.getSpeakColour, setSpeakColourInfo = old }
            secs(3); check("a new character after a death gets yours again", sent == 4 and head.r == 0.25, sent)
            online, head = false, { r = 0.9, g = 0.6, b = 0.6 }
            secs(5); check("in single player nothing is sent", sent == 4, sent)
            online, C._kept = true, nil
            secs(5); check("with no color picked the server's stays", sent == 4 and head.r == 0.9, sent)
            getPlayer = function() return nil end
        end
        files["c.txt"] = "garbage"
        core = run(23, false)
        check("a spoiled file changes nothing", core.c.r == 0.1)
    end
    -- a game that refuses it (42.23's release candidates): found out on the first try, then Options as before
    run(23, true)
    C.menuItems()[1].children[1].onFire()
    local m = C.menuItems()
    check("where the game refuses to save it, Name color opens Options from then on", m[1].children == nil and m[1].onFire ~= nil)
    check("the other calls keep their place on the list", ZeD.Compat.refuses("savePresetFile") and ZeD.Compat.refuses("deleteSave") and ZeD.Compat.refuses("quitToDesktop"))
end

print(("punch_352_sim: %d checks, %d failed"):format(checks, failed))
if failed > 0 then os.exit(1) end
