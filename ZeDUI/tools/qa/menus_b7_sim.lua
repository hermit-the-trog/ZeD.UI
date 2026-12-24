-- ZeDUI/tools/qa/menus_b7_sim.lua  (Nov 7 2026, Build): three menu findings from the outside review of beta 7, with no
-- game running. The real ZeD_MainMenuSandbox.lua, ZeD_MainMenuTraits.lua, ZeD_MainMenuLooks.lua, ZeD_Keyboard.lua and
-- ZeD_MainMenuOptionGroups.lua run on Lua 5.1 against stubs of the game's sandbox screen, text fields and options.
--   * #4 deleting the active custom sandbox preset: the header's base is the preset the values sit closest to
--     (Apocalypse + 1 change saved and deleted read "Six Months Later, 36 changed": vanilla's reload lands on the last)
--   * #5 a name question opens with its default selected, so typing replaces it (Sandbox Save as preset, Traits Save
--     build, Looks Save preset), and the controller's keyboard selects it again when it opens on the untouched default;
--     the keyboard's B tells its opener (onCancel) once it is put away (Nov 12 2026)
--   * #6 Options > Find shows ZeD's own options from ZeD setup (ZeD's controls), not the Mods page's drop-downs
--   * punch 353, A7: a preset's name with a letter Windows takes in no file name leaves Save gray, as "/" does
--   * punch 353, A8: a preset whose file can't be written is said, and the settings on screen stay as they were set
-- What it can't show: the selection drawn in the field, the radio rows on screen (in the game).
-- Run from the repo root:  lua51 ZeDUI/tools/qa/menus_b7_sim.lua
-- It prints FAIL lines and a last line "menus_b7_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]menus_b7_sim%.lua$", "")
local ZDIR = ROOT .. "42/media/lua/client/ZeD/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end
local function noop() end
local function load(name)
    ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
    local f, err = loadfile(ZDIR .. name)
    if not f then print("menus_b7_sim: " .. tostring(err)); os.exit(1) end
    f()
end

-- ---------------------------------------------------------------------------
-- THE STUBS
-- ---------------------------------------------------------------------------
require = noop
getText = function(k) return k end
getTextOrNull = function(k) return k end
Keyboard = { KEY_RETURN = 28, KEY_TAB = 15, KEY_ESCAPE = 1, KEY_BACK = 14, KEY_LEFT = 203, KEY_RIGHT = 205,
             KEY_UP = 200, KEY_DOWN = 208, isKeyDown = function() return false end }
local function derive(base)
    return function(self, name)
        local c = setmetatable({}, { __index = self })
        c.__index = c
        c.Type = name
        return c
    end
end
ZeD_MMOptions = { derive = derive() }
ZeD_MMWindow = { derive = derive(), new = function(cls) return setmetatable({}, cls) end }
ZeD_Window = { derive = derive(), new = function(cls) return setmetatable({}, cls) end }
local MM = { U = {}, ui = { plain = function(s) return s end }, ctx = {}, now = function() return 0 end,
             clickSound = noop, addView = noop, gamepad = function() return false end }
ZeD = {
    MainMenu = MM,
    tr = function(k, ...) local p = { k } for _, v in ipairs({ ... }) do p[#p + 1] = tostring(v) end return table.concat(p, "|") end,
    btnCase = function(s) return s end,
    T = { px = function(v) return v end },
}

-- a text field as the game's ISTextEntryBox behaves here: setText puts the caret at the end with nothing selected;
-- selectAll selects the whole text
local function newField(text)
    local f = { text = text or "", sel = false, focused = false, visible = false, javaObject = {} }
    function f:setText(t) self.text = tostring(t or ""); self.sel = false end
    function f:getText() return self.text end
    function f:getInternalText() return self.text end
    function f:selectAll() self.sel = true end
    function f:focus() self.focused = true end
    function f:unfocus() self.focused = false end
    function f:isFocused() return self.focused end
    function f:setVisible(v) self.visible = v end
    function f:isMasked() return false end
    function f:isMultipleLine() return false end
    -- a key typed: replaces the selection, or goes on at the caret (the end)
    function f:type(s) if self.sel then self.text = s else self.text = self.text .. s end; self.sel = false end
    return f
end

-- SandboxOptions: a set of named options with string values
local function newOpts(vals)
    local o = { names = {}, vals = {} }
    for _, kv in ipairs(vals or {}) do o.names[#o.names + 1] = kv[1]; o.vals[kv[1]] = kv[2] end
    function o:getNumOptions() return #self.names end
    function o:getOptionByIndex(i)
        local n = self.names[i + 1]
        local me = self
        return { getName = function() return n end, getValueAsString = function() return me.vals[n] end }
    end
    function o:getOptionByName(n)
        if self.vals[n] == nil then return nil end
        local me = self
        return { getName = function() return n end, getValueAsString = function() return me.vals[n] end }
    end
    return o
end
local NAMES = {}
for i = 1, 40 do NAMES[i] = "Opt" .. i end
-- the five built-in presets: Apocalypse is all "a"; each other one differs from it in more and more options
local function builtIn(diffs, mark)
    local t = {}
    for i, n in ipairs(NAMES) do t[#t + 1] = { n, (i <= diffs) and mark or "a" } end
    return newOpts(t)
end
local BUILTIN = { { "Apocalypse", builtIn(0, "a") }, { "Outbreak", builtIn(5, "o") }, { "Extinction", builtIn(10, "e") },
                  { "Rising", builtIn(20, "r") }, { "SixMonthsLater", builtIn(36, "s") } }
local userFiles = {}   -- name -> options

SandboxOptions = { new = function() return newOpts() end, isValidPresetName = function(n) return n ~= nil and n ~= "" end }
deleteSandboxPreset = function(name) userFiles[name] = nil end

-- vanilla's SandboxOptionsScreen, as far as ZeD uses it (loadPresets / onPresetChange as in SandboxOptions.lua)
local screen = { controls = {}, presetList = { selected = 1, options = {} }, presets = {}, ui = newOpts() }
for _, n in ipairs(NAMES) do screen.controls[n] = true end
local function copyOpts(src)
    local t = {}
    for _, n in ipairs(src.names) do t[#t + 1] = { n, src.vals[n] } end
    return newOpts(t)
end
function screen:settingsFromUI(o) local c = copyOpts(self.ui); o.names, o.vals = c.names, c.vals end
function screen:settingsToUI(o) self.ui = copyOpts(o) end
function screen:onPresetChange() local p = self.presets[self.presetList.selected]; if p then self:settingsToUI(p.options) end end
function screen:loadPresets()
    self.presetList.options, self.presets = {}, {}
    for _, b in ipairs(BUILTIN) do
        self.presetList.options[#self.presetList.options + 1] = b[1]
        self.presets[#self.presets + 1] = { name = b[1], options = b[2], userDefined = false }
    end
    local names = {}
    for n in pairs(userFiles) do names[#names + 1] = n end
    table.sort(names)
    for _, n in ipairs(names) do
        self.presetList.options[#self.presetList.options + 1] = n
        self.presets[#self.presets + 1] = { name = n, options = userFiles[n], userDefined = true }
    end
    if self.presetList.selected > #self.presetList.options then self.presetList.selected = #self.presetList.options end
    self:onPresetChange()
end
screen.presetList.getOptionText = function(_, i) return screen.presetList.options[i] end
SandboxOptions.new = function()
    local o = newOpts()
    function o:savePresetFile(name) userFiles[name] = copyOpts(self) end
    return o
end

local function newCharScreen(buildName)
    return { savedBuilds = { options = { buildName }, selected = 1 }, getSelectedProf = function() return { getUIName = function() return "Unemployed" end } end,
             saveBuildValidate = function() return true end }
end
MainScreen = { instance = { sandOptions = screen, charCreationProfession = newCharScreen("Lumberjack build"),
                            charCreationMain = newCharScreen("Kate Bloom") } }

ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(ROOT .. "42/media/lua/shared/ZeD/GameCompat.lua")   -- (Nov 30 2026: the code asks ZeD.Compat; in game it loads first)
load("ZeD_Keyboard.lua")
load("ZeD_MainMenuSandbox.lua")
load("ZeD_MainMenuTraits.lua")
load("ZeD_MainMenuLooks.lua")

-- ---------------------------------------------------------------------------
section("#4 deleting the active custom preset: the base the values sit closest to")
-- ---------------------------------------------------------------------------
local sw = setmetatable({ field = newField(), confirm = false, diff = {}, nDiff = 0 }, ZeD_MMSandbox)
sw.commitCell, sw.endCell = noop, noop
screen:loadPresets()
screen.presetList.selected = 1
screen:onPresetChange()                  -- Apocalypse
screen.ui.vals.Opt40 = "changed"         -- one change
sw:refreshDiff(true)
check("Apocalypse + 1 change reads 1 changed", sw.nDiff == 1, sw.nDiff)
-- save it as a preset (vanilla's path: the file, the list reloaded, the new one chosen)
sw.confirm = "save"
sw.field:setText("Mine")
sw:savePreset()
local _, pname = sw:preset()
check("the saved preset is chosen", pname == "Mine", pname)
check("the saved preset reads 0 changed", sw.nDiff == 0, sw.nDiff)
-- delete it
sw.confirm = "delete"
sw:deletePreset()
local _, after = sw:preset()
check("after the delete the base is Apocalypse (not Six Months Later)", after == "Apocalypse", after)
check("after the delete it reads 1 changed (not 36)", sw.nDiff == 1, sw.nDiff)
check("the values on screen are kept", screen.ui.vals.Opt40 == "changed" and screen.ui.vals.Opt1 == "a")
-- a set closest to Rising lands on Rising
screen.presetList.selected = 4
screen:onPresetChange()
screen.ui.vals.Opt39 = "x"
sw.confirm = "save"; sw.field:setText("Mine2"); sw:savePreset()
sw.confirm = "delete"; sw:deletePreset()
local _, after2 = sw:preset()
check("Rising + 1 change saved and deleted: the base is Rising", after2 == "Rising", after2)
check("Rising + 1 change saved and deleted: 1 changed", sw.nDiff == 1, sw.nDiff)

-- ---------------------------------------------------------------------------
section("punch 353, A7: a preset's name that can be no file's name")
-- ---------------------------------------------------------------------------
do
    local band            -- the last band drawn: { [id] = { fn, off } }
    MM.ui.stripSpecs = function(w, _, _, _, l, r)
        band, w._specs = {}, {}
        for _, t in ipairs({ l, r }) do for _, b in ipairs(t) do band[b[1]] = { fn = b[3], off = b[5] == true } end end
        return 0
    end
    MM.ui.styleEntry = noop
    local realRule = SandboxOptions.isValidPresetName
    -- (the game's rule, 42.23: SandboxOptions.isValidPresetName)
    SandboxOptions.isValidPresetName = function(n) return n ~= nil and n ~= "" and not n:find("[/\\:;\"%.]") end
    local function saveAs(name)
        screen.presetList.selected = 1; screen:onPresetChange()
        sw:setConfirm("save")
        sw.field:setText(name)
        sw:buildStrip(0, 40, 800)
        local off = band["confirm:yes"].off
        local say = print
        print = noop                    -- (what the game refused, told to the console)
        sw:savePreset()
        print = say
        local wrote = userFiles[name] ~= nil
        userFiles[name] = nil; screen:loadPresets(); sw:setConfirm(false)
        return (off and "gray" or "ready") .. (wrote and ", saved" or ", nothing saved")
    end
    -- (the file: Windows opens none by such a name, and the game's Save preset does nothing then)
    local newOne = SandboxOptions.new
    local windows = true
    SandboxOptions.new = function()
        local o = newOne()
        local put = o.savePresetFile
        o.savePresetFile = function(me, name) if windows and name:find('[%?%*<>|"]') then error("FileRoot$Refused") end; put(me, name) end
        return o
    end
    for _, w in ipairs({ true, "no answer", false }) do
        windows = w ~= false
        isSystemWindows = w ~= "no answer" and function() return w end or nil
        local on = w == true and "Windows" or w == false and "another system" or "a game that can't tell"
        for _, ch in ipairs({ "?", "*", "<", ">", "|" }) do
            local r = saveAs("Hard" .. ch)
            check("A7: a name with " .. ch .. ", " .. on, r == (windows and "gray, nothing saved" or "ready, saved"), r)
        end
        local r = saveAs("Hard/")
        check("A7: a name with /, " .. on, r == "gray, nothing saved", r)
        for _, n in ipairs({ "Hard 2 (+50%) & co's = #1!", "H\195\161rd [\229\134\172] ~ ^_^" }) do
            r = saveAs(n)
            check("A7: any other name saves, " .. on .. ": " .. n, r == "ready, saved", r)
        end
    end
    isSystemWindows, SandboxOptions.new, SandboxOptions.isValidPresetName = nil, newOne, realRule
    screen.presetList.selected = 1; screen:onPresetChange()
end

-- ---------------------------------------------------------------------------
section("punch 353, A8: a preset's file that can't be written")
-- ---------------------------------------------------------------------------
do
    local newOne, clock, clicks, band = SandboxOptions.new, 0, 0, nil
    local now, click = MM.now, MM.clickSound
    MM.now = function() return clock end
    MM.clickSound = function() clicks = clicks + 1 end
    ZeD.T.danger = "red"
    MM.ui.stripSpecs = function(w, _, _, _, l, r, ask, plain, color)
        band, w._specs = { ask = ask, plain = plain, color = color }, {}
        for _, t in ipairs({ l, r }) do for _, b in ipairs(t) do band[b[1]] = { fn = b[3] } end end
        return 0
    end
    MM.ui.styleEntry = noop
    -- the file as the game writes it and reads it back (ConfigFile.write and read): a line a value, the line trimmed; a file
    -- that can't be written stays as it was, and the game only logs it
    local locked, breaks = {}, false
    local function write(o, name)
        if breaks then error("FileRoot$Refused") end
        if locked[name] or locked.all then return false end
        local c = copyOpts(o)
        for k, v in pairs(c.vals) do c.vals[k] = (v:gsub("[\r\n].*$", ""):gsub("%s+$", "")) end
        userFiles[name] = c
        return true
    end
    SandboxOptions.new = function()
        local o = newOne()
        o.savePresetFile = function(me, name) return write(me, name) end
        return o
    end
    -- (the game's own Save preset, SandboxOptions.lua: what 42.23 leaves to it)
    function screen:onSavePreset(button)
        local name = button.parent.entry:getText()
        local options = SandboxOptions.new()
        self:settingsFromUI(options)
        options:savePresetFile(name)
        self:loadPresets()
        for i, p in ipairs(self.presets) do if p.name == name then self.presetList.selected = i; self:onPresetChange(); break end end
    end
    local refuses, isRefused = ZeD.Compat.refuses, ZeD.Compat.isRefused
    local SAID = "UI_ZeD_Sandbox_SaveFailed"
    for _, game in ipairs({ "42.22", "42.23" }) do
        ZeD.Compat.refuses = function(k) return game == "42.23" and k == "savePresetFile" end
        ZeD.Compat.isRefused = function(e) return e:find("is not available to mods", 1, true) ~= nil end
        -- picked: the preset on screen; change: the one setting changed there; name: what it is saved as (Replace pressed)
        local function save(picked, name, change)
            for k in pairs(userFiles) do userFiles[k] = nil end
            userFiles.Mine = copyOpts(BUILTIN[2][2]); userFiles.Mine.vals.Opt9 = "old"
            screen:loadPresets()
            for i, p in ipairs(screen.presets) do if p.name == picked then screen.presetList.selected = i end end
            screen:onPresetChange()
            screen.ui.vals.Opt3 = change or "mine"
            sw:refreshDiff(true)
            clicks = 0
            sw:setConfirm("save"); sw.field:setText(name)
            local say = print
            print = noop
            sw:savePreset()
            if sw.confirm == "replace" then sw:savePreset(true) end
            print = say
            sw:buildStrip(0, 40, 800)
            local _, on = sw:preset()
            return on .. ", " .. (screen.ui.vals.Opt3 == (change or "mine") and "kept" or "lost") .. ", " .. sw.nDiff .. " changed, "
                .. (sw.confirm == false and band.ask and (band.ask .. (band.plain and " " or " ? ") .. tostring(band.color)) or "nothing said")
        end
        locked = {}
        local r = save("Mine", "Mine")
        check("A8, " .. game .. ": a file that can be written: saved and picked, as before", r == "Mine, kept, 0 changed, nothing said" and clicks == 1, r)
        r = save("Apocalypse", "Mine")
        check("A8, " .. game .. ": over a preset not picked, as before", r == "Mine, kept, 0 changed, nothing said" and userFiles.Mine.vals.Opt9 == "a", r)
        r = save("Apocalypse", "Mine", "two lines, \r\nof a mod's text")
        check("A8, " .. game .. ": a text of a mod that a file holds one line of: saved", r == "Mine, lost, 0 changed, nothing said", r)
        -- (a mod and its fork with one name for a setting: the game finds the last of the two by it, and writes and reads that
        -- one; the first takes no value its own range has not, and keeps its default)
        local fromUI = screen.settingsFromUI
        function screen:settingsFromUI(o)
            fromUI(self, o)
            if o.twin then return end
            o.twin = true
            local count, at = o.getNumOptions, o.getOptionByIndex
            function o:getNumOptions() return count(self) + 1 end
            function o:getOptionByIndex(i)
                if i > 0 then return at(self, i - 1) end
                return { getName = function() return "Opt3" end, getValueAsString = function() return "its default" end }
            end
        end
        sw.scratch = nil
        r = save("Mine", "Mine")
        check("A8, " .. game .. ": two mods' settings with one name: saved and picked", r:find("^Mine, kept, .* changed, nothing said$") ~= nil and userFiles.Mine.vals.Opt3 == "mine", r)
        screen.settingsFromUI, sw.scratch = fromUI, nil
        locked = { Mine = true }
        r = save("Mine", "Mine")
        check("A8, " .. game .. ": the picked preset's file read only: the settings stay, and it is said", r == "Mine, kept, 1 changed, " .. SAID .. " red" and clicks == 0, r)
        clock = clock + 8001
        sw:buildStrip(0, 40, 800)
        check("A8, " .. game .. ": the words go again", band.ask == nil and band.next ~= nil, band.ask)
        r = save("Apocalypse", "Mine")
        check("A8, " .. game .. ": another preset's file read only: the one picked stays picked", r == "Apocalypse, kept, 1 changed, " .. SAID .. " red", r)
        locked = {}
        r = save("Mine", "Mine")
        check("A8, " .. game .. ": saved after all: nothing said any more", r == "Mine, kept, 0 changed, nothing said", r)
        locked = { all = true }
        r = save("Outbreak", "New one")
        check("A8, " .. game .. ": a folder that takes no new file", r == "Outbreak, kept, 1 changed, " .. SAID .. " red", r)
        r = save("Outbreak", "Apocalypse")
        check("A8, " .. game .. ": nor one named as a built-in, which is not loaded in its place", r == "Outbreak, kept, 1 changed, " .. SAID .. " red", r)
        locked, breaks = {}, true
        r = save("Mine", "Mine")
        breaks = false
        check("A8, " .. game .. ": a save the game breaks off", r == "Mine, kept, 1 changed, " .. SAID .. " red", r)
    end
    for k in pairs(userFiles) do userFiles[k] = nil end
    MM.now, MM.clickSound, SandboxOptions.new = now, click, newOne
    ZeD.Compat.refuses, ZeD.Compat.isRefused, sw.note, screen.onSavePreset = refuses, isRefused, nil, nil
    screen.presetList.selected = 1; screen:loadPresets()
    local missing = {}
    for _, l in ipairs({ "AR", "CA", "CH", "CN", "CS", "DA", "DE", "EN", "ES", "ES_CL", "ES_MX", "FI", "FR", "HU", "ID", "IT", "JP", "KO", "NL", "NO", "PL", "PT", "PTBR", "RO", "RU", "TH", "TR", "UA" }) do
        local f = io.open(ROOT .. "42/media/lua/shared/Translate/" .. l .. "/UI.json", "rb")
        local s = f and f:read("*a") or ""
        if f then f:close() end
        if not s:find('"' .. SAID .. '": "[^"]') then missing[#missing + 1] = l end
    end
    check("A8: said in every language", #missing == 0, table.concat(missing, " "))
end

-- ---------------------------------------------------------------------------
section("#5 a name question selects its default: typing replaces it")
-- ---------------------------------------------------------------------------
-- Sandbox: Save as preset (a built-in preset chosen: the new-preset name)
screen.presetList.selected = 1; screen:onPresetChange()
sw.confirm = false
sw:setConfirm("save")
check("Sandbox: the field is open on the default", sw.field.visible and sw.field.text ~= "", sw.field.text)
check("Sandbox: the default is selected", sw.field.sel == true)
sw.field:type("Z")
check("Sandbox: a key typed replaces the default", sw.field.text == "Z", sw.field.text)

-- Traits: Save build
local tw = setmetatable({ field = newField(), confirm = false }, ZeD_MMTraits)
tw:setConfirm("save")
check("Traits: the field is open on the build's name", tw.field.text == "Lumberjack build", tw.field.text)
check("Traits: the default is selected", tw.field.sel == true)
tw.field:type("Q")
check("Traits: a key typed replaces the default", tw.field.text == "Q", tw.field.text)

-- Looks: Save preset
local lw = setmetatable({ field = newField(), confirm = false, fore = newField("Kate"), sur = newField("Bloom") }, ZeD_MMLooks)
lw:setConfirm("save")
check("Looks: the field is open on the preset's name", lw.field.text == "Kate Bloom", lw.field.text)
check("Looks: the default is selected", lw.field.sel == true)

-- the controller's keyboard on the untouched default (the selection lost in between, a click): selected again
local kb = setmetatable({ setVisible = noop, addToUIManager = noop, setAlwaysOnTop = noop, layout = noop }, ZeD_Keyboard)
lw.field.sel = false
kb:show(0, lw.field, nil)
check("Keyboard: opened on the untouched default, it is selected again", lw.field.sel == true)
lw.field:type("J")
check("Keyboard: the first key replaces the default", lw.field.text == "J", lw.field.text)
-- a field the player has typed into keeps its caret
lw.field.sel = false
kb:show(0, lw.field, nil)
check("Keyboard: a field already typed into is not selected", lw.field.sel == false)
-- a field no question offered a default for keeps its caret
local plain = newField("note text")
kb:show(0, plain, nil)
check("Keyboard: an ordinary field is not selected", plain.sel == false)

-- B (Cancel) tells the opener, after the keyboard is put away (Nov 12 2026: a Find field kept the game's keyboard after
-- B, so WASD and the pad's A went into a hidden text box; its opener now lets go of the keyboard then)
local kb2 = setmetatable({ setVisible = noop, addToUIManager = noop, setAlwaysOnTop = noop, layout = noop,
                           removeFromUIManager = noop }, ZeD_Keyboard)
local fld = newField("before")
fld.javaObject.onTextChange = noop
kb2:show(0, fld, nil)
local heard, caretThen = false, nil
kb2.onCancel = function() heard = true; caretThen = fld.focused end
fld:type("x")
kb2:cancel()
check("Keyboard: B puts the text back", fld.text == "before", fld.text)
check("Keyboard: B tells the opener (onCancel)", heard == true)
check("Keyboard: onCancel comes once the keyboard is put away (the field has had its caret back)", caretThen == true)
kb2:show(0, fld, nil)
check("Keyboard: a fresh opening has no onCancel of the last opener's", kb2.onCancel == nil)
local wrongCall = false
kb2.onCancel = function() wrongCall = true end
kb2:accept()
check("Keyboard: Accept does not call onCancel", wrongCall == false)

-- ---------------------------------------------------------------------------
section("F12: the keyboard's own line shows that the default is selected, until the first key")
-- ---------------------------------------------------------------------------
do
    -- the game's text box as 42.23 has it (UITextBox2): a selection runs from the caret to another place, selectAll puts
    -- the caret at the end; a char takes the selection's place, Back takes the selection away, an arrow ends it. Nothing
    -- tells Lua what is selected
    local function box(text)
        local b = newField(text)
        b.cur, b.to = #text, #text
        function b:setText(s) self.text = tostring(s or ""); self.cur, self.to = #self.text, #self.text end
        function b:selectAll() self.cur, self.to = #self.text, 0 end
        function b:getCursorPos() return self.cur end
        function b:isReallyVisible() return true end
        local function put(s, with)
            local lo, hi = math.min(s.cur, s.to), math.max(s.cur, s.to)
            s.text = s.text:sub(1, lo) .. with .. s.text:sub(hi + 1)
            s.cur, s.to = lo + #with, lo + #with
        end
        function b:char(ch) put(self, ch) end
        function b:key(code)
            if code == Keyboard.KEY_BACK then
                if self.cur == self.to then self.cur = math.max(0, self.cur - 1) end
                put(self, "")
            else
                self.cur = math.max(0, math.min(#self.text, self.cur + (code == Keyboard.KEY_LEFT and -1 or 1)))
                self.to = self.cur
            end
        end
        function b:selected() return self.cur ~= self.to end
        return b
    end
    local ACC = { r = 0.9, g = 0.5, b = 0.1 }
    local T0 = ZeD.T
    local col = { r = 0, g = 0, b = 0, a = 1 }
    ZeD.T = { px = function(v) return v end, accent = ACC, selectionA = 0.3, text = { r = 1, g = 1, b = 1 }, base = col, borderS = col, fontF2 = "F2" }
    ZeD.TM = { getFontHeight = function() return 12 end, MeasureStringX = function(_, _, s) return 7 * #s end }
    ZeD.Atoms = { truncateText = function(s, _, w) return s:sub(1, math.floor(w / 7)) end }
    ZeD.Molecules = {}
    ZeD.Focus = { style = function() return "ring" end }
    ZeD_Window.prerender = noop
    getTimestampMs = function() return 0 end
    local KB = ZeD.Keyboard
    local drew
    local k = setmetatable({ setVisible = noop, addToUIManager = noop, setAlwaysOnTop = noop, removeFromUIManager = noop, bringToTop = noop,
        layout = function(s) s._g = { keys = {}, line = { x = 10, y = 10, w = 300, h = 30 } } end,
        drawRect = function(_, x, y, w, h, a, r, g, b) if r == ACC.r and g == ACC.g and b == ACC.b then drew[#drew + 1] = { x = x, w = w, h = h, a = a } end end,
        drawRectBorder = noop, drawText = function(_, s, x) drew.text, drew.x, drew.under = s, x, #drew end }, ZeD_Keyboard)
    local wasInstance = KB.instance
    KB.instance = k
    local fld
    queueCharEvent = function(ch) fld:char(ch) end
    queueKeyEvent = function(code) fld:key(code) end
    local function line() drew = {}; k:prerender(); return drew end
    -- what the line shows must be what the field holds, at every step
    local function agree(what)
        local d = line()
        check("F12 " .. what .. ": the line shows a selection when there is one, and only then", (#d == 1) == fld:selected(), #d .. " drawn, selected " .. tostring(fld:selected()))
        return d
    end
    fld = box("Kate Bloom")
    KB.selectDefault(fld)
    k:show(0, fld, nil)
    local d = agree("opened on the default")
    check("F12 opened: the color is as wide as the name and lies under its letters", d[1] ~= nil and d[1].w == 70 and d[1].x == d.x and d.under == 1)
    k:pressKey({ lo = "j", up = "J" })
    check("F12 the first key takes the name's place", fld.text == "j", fld.text)
    agree("after the first key")
    k:pressKey({ lo = "o", up = "O" })
    agree("after the next")
    -- each of the other presses that end it
    for _, id in ipairs({ "left", "right", "delete", "space" }) do
        fld = box("Kate Bloom")
        KB.selectDefault(fld)
        k:show(0, fld, nil)
        agree(id .. ", opened")
        k:pressKey({ id = id })
        agree(id .. ", pressed")
    end
    -- Shift and Caps end nothing
    fld = box("Kate Bloom")
    KB.selectDefault(fld)
    k:show(0, fld, nil)
    k:pressKey({ id = "shift" })
    k:pressKey({ id = "caps" })
    agree("Shift and Caps pressed")
    -- typed on the PC's own keyboard, or clicked into, with this one up
    fld:char("x")
    agree("a key of the PC's own keyboard")
    fld = box("Kate Bloom")
    KB.selectDefault(fld)
    k:show(0, fld, nil)
    fld.cur, fld.to = 3, 3
    agree("a click in the field")
    -- a field that offers nothing, a default changed since, an empty one
    fld = box("a note")
    k:show(0, fld, nil)
    agree("an ordinary field")
    fld = box("Kate Bloom")
    KB.selectDefault(fld)
    fld:char("K")
    k:show(0, fld, nil)
    agree("a default typed over before")
    fld = box("")
    KB.selectDefault(fld)
    k:show(0, fld, nil)
    agree("an empty default")
    -- Documents and Notepad select the name after the keyboard is up; the sandbox's number cell before
    fld = box("Shopping")
    k:show(0, fld, nil)
    KB.selectDefault(fld)
    agree("a name selected once the keyboard is up")
    local function src(name) local h = io.open(ZDIR .. name, "rb"); local s = h:read("*a"); h:close(); return s end
    for _, n in ipairs({ "ZeD_MainMenuDocs.lua", "ZeD_MainMenuNotes.lua", "ZeD_MainMenuSandbox.lua" }) do
        check("F12 " .. n .. ": selects through ZeD.selectDefault, so the keyboard knows", not src(n):find(":selectAll()", 1, true))
    end
    KB.instance, ZeD.T = wasInstance, T0
end

-- ---------------------------------------------------------------------------
section("#6 Options > Find: ZeD's own options with ZeD's controls")
-- ---------------------------------------------------------------------------
load("ZeD_MainMenuOptionGroups.lua")
local G = MM.optionGroups
local ctlTheme, ctlFont = { name = "theme combo" }, { name = "font combo" }
PZAPI = { ModOptions = { getOptions = function(_, id)
    if id ~= "ZeD_UI" then return nil end
    return { data = { { id = "baseTheme", element = ctlTheme, zedNameKey = "UI_ZeD_Settings_BaseTheme", zedDefault = 1 } } }
end } }
local vpages = { { raw = "UI_mainscreen_mods" }, { raw = "UI_optionscreen_UI" } }
local vrows = {
    UI_mainscreen_mods = { { kind = "combo", control = ctlTheme, label = "Base theme" } },
    UI_optionscreen_UI = { { kind = "combo", control = ctlFont, label = "Font size", opt = { name = "fontSize" } } },
}
local built = G.build(vpages, function(p) return vrows[p.raw] end)
local pages = {}
for _, g in ipairs(G.GROUPS) do pages[#pages + 1] = { title = g.id, raw = g.id, setup = g.setup } end
local function rowsFor(p) return built[p.raw] or {} end
local function hay(r)
    return string.lower(tostring(r.label or "") .. " " .. (r.labelKey and ZeD.tr(r.labelKey) or ""))
end
check("G.findRows is there", type(G.findRows) == "function")
if type(G.findRows) == "function" then
    local found = G.findRows(pages, rowsFor, "theme", hay)
    local zedHit, modsHit, header = nil, nil, nil
    for _, r in ipairs(found) do
        if r.kind == "header" then header = r.text
        elseif r.control == ctlTheme then
            if r.zedStyle then zedHit = { r = r, under = header } else modsHit = r end
        end
    end
    check("Find 'theme': ZeD's option is found with ZeD's control (radio)", zedHit and zedHit.r.zedStyle == "radio",
        zedHit and zedHit.r.zedStyle)
    check("Find 'theme': it is under ZeD setup", zedHit and zedHit.under == "zed", zedHit and zedHit.under)
    check("Find 'theme': the Mods page's drop-down is left out", modsHit == nil)
    local found2 = G.findRows(pages, rowsFor, "font", hay)
    local inGroup, inSetup = 0, 0
    local h2 = nil
    for _, r in ipairs(found2) do
        if r.kind == "header" then h2 = r.text
        elseif r.control == ctlFont then if h2 == "zed" then inSetup = inSetup + 1 else inGroup = inGroup + 1 end end
    end
    check("Find 'font': the game's setting is found once, in its own group", inGroup == 1 and inSetup == 0, inGroup .. "/" .. inSetup)
    check("Find 'nothing here': no rows", #G.findRows(pages, rowsFor, "nothing here", hay) == 0)
end

print("menus_b7_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
