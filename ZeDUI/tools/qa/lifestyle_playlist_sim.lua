-- ZeDUI/tools/qa/lifestyle_playlist_sim.lua  (Dec 3 2026, Build; punch list 284 piece 6, Lifestyle: Hobbies)
-- The mod's playlists in ZeD: the My Playlists window and the import question.
-- With no game running, the real ModSupport/LifestyleHobbies_Playlist.lua runs on stubs. It checks:
--   without the mod on the file does nothing; ZeD's words are in its English file;
--   the mod's facts: the styles' names, the songs of a style as the mod's list has them (its track list, True
--   Music's cassettes without "Cassette", the playlist's own left out, Find in any case and taken as plain words,
--   sorted), TM/CUSTOM shut off without True Music;
--   the edit: a copy (nothing reaches the player before Save), Add, Remove, Clear, Reset (and when it would change
--   anything), the tabs, Save (all four, a name left empty keeps the saved one), Listen and Stop (and a song that
--   ends on its own);
--   the window: 4 tabs, 13 styles, the songs, the playlist, the buttons, the band; clicks pick, double clicks add and
--   remove, a style changes the songs, a tab the playlist and its name box, Save and Cancel;
--   the controller: it lands on the first song, A adds and the focus stays on the row, X listens, Up leaves the list
--   for Find, Left goes to the styles, Right to the playlist, A removes there, Down past the end reaches the
--   buttons, a list that empties hands the focus to its box, B cancels and the pad goes back;
--   the jukebox's menu: Manage opens ZeD's window (the mod's not made), Import over songs asks ZeD's question with
--   the mod's lines (Yes takes the songs and says so, No keeps them), into an empty one the mod's own, a jukebox
--   that is off does nothing, safe mode is the mod's; wrapping twice wraps once.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/lifestyle_playlist_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]lifestyle_playlist_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end

local EN = { UI_LSPM_ClassicalCat = "CLASSICAL", UI_LSPM_DiscoCat = "DISCO", UI_LSPM_TMCat = "TM/CUSTOM", UI_LSPM_JazzCat = "JAZZ",
    Tooltip_LSPM_TMCat = "True Music mod not found", Tooltip_LSPM_AddSong = "Add to Playlist", Tooltip_LSPM_Clear = "Erase Playlist",
    Tooltip_LSPM_Reset = "Reset Changes", Tooltip_LSPM_CloseSave = "Close and Confirm All Changes",
    Tooltip_LSPM_CloseNoSave = "Close and Discard All Changes", ContextMenu_PlayerPlaylist_Main = "My Playlists",
    UI_Cancel = "Cancel", UI_btn_save = "Save", UI_PlaylistText = "About to overwrite existing playlist:",
    UI_PlaylistText2 = "Previous music selection will be replaced", UI_WardrobeText3 = "Are you sure?",
    IGUI_HaloNote_PlaylistGet = "New playlist imported with ", IGUI_HaloNote_PlaylistGetEnd = " songs" }
getText = function(k) return EN[k] or k end
local defaults = {}
ZeD = { tr = function(k, a)
    local v = defaults[k] or k
    if a ~= nil then v = v:gsub("%%1", tostring(a)) end
    return v
end }
ZeD.trDefaults = function(t) for k, v in pairs(t) do defaults[k] = v end end
-- (ZeD's own pad words, from its English file in the game)
ZeD.trDefaults({ UI_ZeD_Prompt_Keyboard = "Keyboard", UI_ZeD_Prompt_Select = "Choose", UI_ZeD_Prompt_Press = "Press" })
local TRACKS = { Disco = { { sound = "Disco_B" }, { sound = "Disco_A" }, { sound = "Disco_C (live)" } }, Jazz = { { sound = "Jazz_1" } } }
require = function(name)
    if type(name) == "string" and name:sub(1, 20) == "JukeboxTracksCustom/" then return TRACKS[name:sub(21)] end
end

local supp = ROOT .. "42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_Playlist.lua"
local MODS = {}
getActivatedMods = function()
    return { size = function() return #MODS end, get = function(_, i) return MODS[i + 1] end }
end
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(supp)
check("with the mod off the file does nothing", not ZeD.ModSupport)

-- ZeD's words are in its English file
do
    local f = io.open(ROOT .. "42/media/lua/shared/Translate/EN/UI.json", "rb")
    local en = f and f:read("*a") or ""
    if f then f:close() end
    local src = io.open(supp, "rb"):read("*a")
    local n, missing = 0, nil
    for k in src:gmatch("(UI_ZeD_LSPL_[%w_]+) = \"") do
        n = n + 1
        if not en:find("\"" .. k .. "\"", 1, true) then missing = k end
    end
    check("ZeD's words are in the English file", n >= 18 and missing == nil, tostring(n) .. " " .. tostring(missing))
end

-- the game's pieces -----------------------------------------------------------------------
local STARTS = {}
Events = { OnGameStart = { Add = function(fn) STARTS[#STARTS + 1] = fn end } }
UIFont = { Small = "small" }
Keyboard = { KEY_ESCAPE = 1 }
Joypad = { AButton = 0, BButton = 1, XButton = 2, YButton = 3, Start = 9 }
JoypadState = { players = {} }
local PADSET = {}
setJoypadFocus = function(pn, w)
    PADSET[#PADSET + 1] = { pn = pn, w = w }
    local jd = JoypadState.players[pn + 1]
    if jd then jd.focus = w end
end
updateJoypadFocus = function() end
getPlayerScreenLeft = function() return 0 end
getPlayerScreenTop = function() return 0 end
getPlayerScreenWidth = function() return 1920 end
getPlayerScreenHeight = function() return 1080 end
local NOW = 100000
getTimestampMs = function() return NOW end
local PLAYED, STOPPED, PLAYING, NEXTH = {}, {}, {}, 0
getSoundManager = function() return {
    playUISound = function(_, n) NEXTH = NEXTH + 1; PLAYED[#PLAYED + 1] = n; PLAYING[NEXTH] = true; return NEXTH end,
    stopUISound = function(_, h) STOPPED[#STOPPED + 1] = h; PLAYING[h] = nil end,
    isPlayingUISound = function(_, h) return PLAYING[h] == true end } end
local HALO = {}
HaloTextHelper = { addGoodText = function(_, t) HALO[#HALO + 1] = t end }
LS_AMcache = {}
GlobalMusic = nil
local SAFE = false

-- the classes the window derives
ISPanel = {}
ISPanel.__index = ISPanel
function ISPanel:derive(name) local c = {}; setmetatable(c, self); c.__index = c; c.Type = name; return c end
function ISPanel:new(x, y, w, h)
    local o = { x = x, y = y, width = w, height = h, kids = {}, visible = true }
    setmetatable(o, self)
    self.__index = self
    return o
end
function ISPanel:initialise() end
function ISPanel:instantiate() self.javaObject = {}; if self.createChildren then self:createChildren() end end
function ISPanel:createChildren() end
-- (as the game's: a child is made, its own children with it, when it is added)
function ISPanel:addChild(c) if c.javaObject == nil and c.instantiate then c:instantiate() end; self.kids[#self.kids + 1] = c; c.parent = self end
function ISPanel:setVisible(v) self.visible = v end
function ISPanel:isVisible() return self.visible end
function ISPanel:getIsVisible() return self.visible end
function ISPanel:getX() return self.x end
function ISPanel:getY() return self.y end
function ISPanel:setX(v) self.x = v end
function ISPanel:setY(v) self.y = v end
function ISPanel:setWidth(v) self.width = v end
function ISPanel:setHeight(v) self.height = v end
function ISPanel:drawRect() end
function ISPanel:drawRectBorder() end
function ISPanel:drawText() end
function ISPanel:addToUIManager() self.inUI = true end
function ISPanel:removeFromUIManager() self.inUI = false end
function ISPanel:setAlwaysOnTop(v) self.onTop = v end
function ISPanel:bringToTop() self.broughtUp = (self.broughtUp or 0) + 1 end
local MX, MY, MOUSE_ON = -1, -1, false
function ISPanel:getMouseX() return MX end
function ISPanel:getMouseY() return MY end
function ISPanel:setStencilRect() self._st = (self._st or 0) + 1 end
function ISPanel:clearStencilRect() self._st = (self._st or 0) - 1 end

ISTextEntryBox = ISPanel:derive("ISTextEntryBox")
function ISTextEntryBox:new(text, x, y, w, h)
    local o = ISPanel.new(self, x, y, w, h)
    o.text = text or ""
    return o
end
function ISTextEntryBox:setMaxTextLength(n) self.maxT = n end
function ISTextEntryBox:getText() return self.text end
function ISTextEntryBox:getInternalText() return self.text end
function ISTextEntryBox:setText(s) self.text = s end
function ISTextEntryBox:isFocused() return self.hasFocus == true end
function ISTextEntryBox:unfocus() self.hasFocus = false end

ZeD_SearchField = ISPanel:derive("ZeD_SearchField")
function ZeD_SearchField:new(x, y, w)
    local o = ISPanel.new(self, x, y, w, 22)
    return o
end
function ZeD_SearchField:createChildren() self.input = ISTextEntryBox:new("", 0, 0, 10, 10); self.input:instantiate() end

ZeD_Window = ISPanel:derive("ZeD_Window")
function ZeD_Window:new(x, y, w, h, title)
    local o = ISPanel.new(self, x, y, w, h)
    o.title = title or ""
    return o
end
function ZeD_Window:titleBarHeight() return 20 end
function ZeD_Window:footerHeight() return 22 end
function ZeD_Window:createChildren() end
function ZeD_Window:prerender() end
function ZeD_Window:render() end
function ZeD_Window:update() end
function ZeD_Window:closeRect() return { x = 4, y = 4, w = 12, h = 12 } end
function ZeD_Window:isMouseOver() return MOUSE_ON end

-- ZeD's library: measures and recorded draws
local C = { r = 1, g = 1, b = 1, a = 1 }
ZeD.playerRect = ZeD.playerRect or function() return 0, 0, 3840, 2160 end   -- (split view's per-player part: the whole screen here)
ZeD.T = { px = function(n) return n end, tabH = 20, inputH = 22, rowH = 20, buttonH = 22, titleBarH = 20, fontF1 = "f1", fontF2 = "f2",
    sp = { tabPadX = 8, scrollbarW = 12 }, borderS = C, base = C, accent = C, hover = C, text = C, textHead = C, textDim = C,
    textSec = C, textOnFocus = C, disabledAlpha = 0.4, selectionA = 0.3, line = function(n) return n end, borderW = 1 }
ZeD.TM = { getFontHeight = function() return 12 end, MeasureStringX = function(_, _, s) return #tostring(s) * 7 end }
-- (the help line's room for a note: Organisms.lua measures it as it draws; prompts_note_room_sim checks that)
ZeD.footerNoteRoom = function(win, prompts) return win.width - 20 - #prompts * 50 end
ZeD.Atoms = { truncateText = function(s) return s end, textCase = function(s) return s end }
local TABS, BTN, BAND, EMPTY, SB, MARKS, HELP = {}, {}, nil, {}, {}, 0, nil
ZeD.Molecules = {
    bandH = function() return 30 end,
    buttonW = function(t) return #tostring(t) * 8 + 20 end,
    drawTab = function(_, x, y, text, active, hovered, disabled, opts)
        TABS[#TABS + 1] = { text = text, active = active, focus = opts and opts.focus ~= nil }
        return #tostring(text) * 7 + 16
    end,
    drawButton = function(_, x, y, w, h, text, variant, pressed, colors, opts)
        BTN[text] = { disabled = opts and opts.disabled, focus = opts and opts.focus ~= nil, x = x, y = y }
    end,
    drawBand = function(_, x, y, w, spec)
        BAND = spec
        local out = { buttons = {} }
        local right = x + w - 8
        for i = #spec.buttons, 1, -1 do
            local bw = #spec.buttons[i].label * 8 + 20
            right = right - bw
            out.buttons[i] = { x = right, y = y + 4, w = bw, h = 22 }
            right = right - 8
        end
        return 30, out
    end,
    drawEmptyLine = function(_, x, y, w, text) EMPTY[#EMPTY + 1] = text; return 12 end,
    scrollBar = function(_, _, key) SB[key] = true end,
}
ZeD.Focus = { mark = function() MARKS = MARKS + 1; return false end }
ZeD.Help = { set = function(_, t) HELP = t end }
ZeD.Safe = { on = function(k) return SAFE and k == "windows" end }
-- ZeD's Start-pauses hook (ZeD_Panel.lua), as it is
ZeD.padStart = function(button, jd)
    if button ~= Joypad.Start then return false end
    local c = jd and jd.controller
    if not (c and c.onPauseButtonPressed) then return false end
    c:onPauseButtonPressed()
    return true
end

-- the mod's pieces
local ORIG = {}
JukeboxMenu = { onManagePlaylist = function(player, J, action, idx) ORIG[#ORIG + 1] = { action = action, idx = idx } end }
LSUtil = { isValidObj = function(j) return j.valid end, sqrHasEnergy = function() return true end }
local DIALOGS = {}
ISModalDialog = {}
function ISModalDialog:new(x, y, w, h, text, yesno, target, onclick, pn, p1, p2)
    local d = { text = text, yesno = yesno, target = target, onclick = onclick, pn = pn, p1 = p1, p2 = p2 }
    function d:initialise() end
    function d:addToUIManager() self.up = true end
    DIALOGS[#DIALOGS + 1] = d
    return d
end
local MD = {}
local player = { getPlayerNum = function() return 0 end, getModData = function() return MD end }

MODS = { "\\LifestyleHobbies" }
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(supp)
local PL = ZeD.ModSupport and ZeD.ModSupport.LifestylePlaylist
check("with the mod on the file loads", PL ~= nil)
if not PL then print(checks .. " checks, " .. failed .. " failed"); os.exit(1) end

-- the mod's facts --------------------------------------------------------------------------
check("13 styles in the mod's order, Disco first", #PL.STYLES == 13 and PL.STYLES[1] == "Classical" and PL.STYLES[12] == "tm" and PL.FIRST == "Disco")
check("a style's name is the mod's", PL.styleName("Disco") == "DISCO" and PL.styleName("tm") == "TM/CUSTOM")
local sd = PL.songs("Disco", {}, "")
check("a style's songs are its track list, sorted", #sd == 3 and sd[1] == "Disco_A" and sd[2] == "Disco_B", table.concat(sd, ","))
sd = PL.songs("Disco", { "Disco_A" }, "")
check("the playlist's own songs are left out", #sd == 2 and sd[1] == "Disco_B")
sd = PL.songs("Disco", {}, "  disco_c ")
check("Find matches any case, trimmed", #sd == 1 and sd[1] == "Disco_C (live)")
local okp, sp = pcall(PL.songs, "Disco", {}, "(live")
check("Find takes its words as plain words (a bracket is no pattern)", okp and #sp == 1, tostring(sp))
check("a style with no list has no songs", #PL.songs("Metal", {}, "") == 0)
check("without True Music, TM/CUSTOM is off", not PL.hasTM())
check("TM/CUSTOM has no songs without it", #PL.songs("tm", {}, "") == 0)
GlobalMusic = { CassetteAbbaSOS = "x", CassetteBeatles = "y", Jazz_1 = "z" }
check("with True Music's songs it is on", PL.hasTM())
sd = PL.songs("tm", {}, "")
check("TM/CUSTOM lists the cassettes", #sd == 2 and sd[1] == "CassetteAbbaSOS")
check("a cassette shows without Cassette", PL.display("CassetteAbbaSOS") == "AbbaSOS" and PL.display("Disco_A") == "Disco_A")
GlobalMusic = nil

-- the edit ------------------------------------------------------------------------------------
check("a player with no playlists gets the mod's four", #PL.data(player) == 4 and MD.LSJukeboxCustomPlaylist[2].name == "Playlist2")
MD.LSJukeboxCustomPlaylist[1] = { name = "Road", songs = { "Disco_A" } }
local s = PL.newState(MD.LSJukeboxCustomPlaylist)
check("the edit opens on the first playlist and Disco", s.idx == 1 and s.style == "Disco" and PL.cur(s).name == "Road")
PL.add(s, "Disco_B")
check("Add puts a song in the playlist", #PL.cur(s).songs == 2 and PL.cur(s).songs[2] == "Disco_B")
check("the player's playlist is untouched before Save", #MD.LSJukeboxCustomPlaylist[1].songs == 1)
check("Add twice adds once", not PL.add(s, "Disco_B") and #PL.cur(s).songs == 2)
check("Reset would change something now", PL.changed(s))
check("the middle list leaves both out", #PL.left(s) == 1 and PL.left(s)[1] == "Disco_C (live)")
s.plSel = "Disco_A"
PL.remove(s, "Disco_A")
check("Remove takes it out and clears the pick", #PL.cur(s).songs == 1 and s.plSel == nil)
PL.reset(s)
check("Reset brings back the saved songs", #PL.cur(s).songs == 1 and PL.cur(s).songs[1] == "Disco_A" and not PL.changed(s))
PL.clear(s)
check("Clear empties it", #PL.cur(s).songs == 0)
check("a tab switches the playlist", PL.switch(s, 3) and s.idx == 3 and not PL.switch(s, 3) and not PL.switch(s, 5))
check("TM/CUSTOM cannot be picked without True Music", not PL.setStyle(s, "tm") and s.style == "Disco")
check("a style can be picked", PL.setStyle(s, "Jazz") and s.style == "Jazz")
s.pl[3].songs = { "Jazz_1" }
s.pl[2].name = "   "
PL.save(s, player)
local d = MD.LSJukeboxCustomPlaylist
check("Save keeps all four", #d[1].songs == 0 and d[3].songs[1] == "Jazz_1")
check("a name left empty keeps the saved one", d[2].name == "Playlist2")
s.pl[3].songs[2] = "Jazz_2"
check("the saved list is a copy", #d[3].songs == 1)
PL.listen(s, "Jazz_1")
check("Listen plays the song", PLAYED[#PLAYED] == "Jazz_1" and s.playingSong == "Jazz_1")
local h1 = s.playing
PL.listen(s, "Disco_A")
check("a second Listen stops the first", STOPPED[#STOPPED] == h1 and s.playingSong == "Disco_A")
PLAYING[s.playing] = nil
PL.listenTick(s)
check("a song that ends on its own turns Stop back into Listen", s.playing == nil)
PL.listen(s, "Disco_A")
PL.stopListen(s)
check("Stop stops it", s.playing == nil and STOPPED[#STOPPED] ~= nil)

-- the window ------------------------------------------------------------------------------------
MD.LSJukeboxCustomPlaylist = { { name = "Road", songs = { "Disco_A" } }, { name = "Playlist2", songs = {} },
    { name = "Playlist3", songs = {} }, { name = "Playlist4", songs = {} } }
local win = PL.open(player)
check("Manage opens the window", win ~= nil and win.inUI and win.onTop and PL.win[0] == win)
check("its title is the mod's", win.title == "My Playlists")
check("the mod's open mark is set", MD.LSPlaylistMenuOverlayPanel == true)
check("a mouse player's pad is left alone", #PADSET == 0)
check("opening again brings the same one up", PL.open(player) == win and win.broughtUp == 1)
local function frame()
    TABS, BTN, EMPTY, HELP = {}, {}, {}, nil
    win:update()
    win:prerender()
end
frame()
check("the window is 780 wide", win.width == 780, win.width)
check("it sits in the middle of the screen", win.x == math.floor((1920 - 780) / 2))
check("4 tabs, the first open", #TABS == 4 and TABS[1].text == "Road" and TABS[1].active and not TABS[2].active)
check("the stencils balance", (win._st or 0) == 0, win._st)
local function hitsOf(list)
    local out = {}
    for _, h in ipairs(win._hits) do if h.kind == "row" and h.list == list then out[#out + 1] = h end end
    return out
end
check("13 style rows", #hitsOf("styles") == 13)
local tmHit = hitsOf("styles")[12]
check("TM/CUSTOM's row is off", tmHit.item == "tm" and tmHit.disabled)
check("the songs leave out the playlist's own", #hitsOf("songs") == 2)
check("the playlist shows its song", #hitsOf("pl") == 1 and hitsOf("pl")[1].item == "Disco_A")
check("Listen, Add and Remove are off with nothing picked", BTN.Listen.disabled and BTN.Add.disabled and BTN.Remove.disabled)
check("Clear is on, Reset off", not BTN.Clear.disabled and BTN.Reset.disabled)
check("the band has Cancel then Save (the main one)", BAND.buttons[1].label == "Cancel" and BAND.buttons[2].label == "Save"
    and BAND.buttons[2].variant == "primary")
check("the band counts the songs", BAND.status.text == "Songs in this playlist: 1")
check("the name box holds the playlist's name", win._name.text == "Road" and win._name.maxT == 20)

local function click(h, double)
    local cx, cy = h.x + 2, h.y + 2
    MX, MY, MOUSE_ON = cx, cy, true
    win:onMouseDown(cx, cy)
    win:onMouseUp(cx, cy)
    if double then
        NOW = NOW + 100
        win:onMouseDoubleClick(cx, cy)
        win:onMouseUp(cx, cy)
    end
    NOW = NOW + 1000
    frame()
end
local songRow = hitsOf("songs")[1]
click(songRow)
check("a click picks a song", win.s.songSel == "Disco_B" and not BTN.Add.disabled and not BTN.Listen.disabled)
check("the pointer's help line for a song", HELP == defaults.UI_ZeD_LSPL_HelpSong)
local addB
for _, h in ipairs(win._hits) do if h.kind == "btn" and h.id == "add" then addB = h end end
click(addB)
check("Add puts it in", #win.s.pl[1].songs == 2 and win.s.pl[1].songs[2] == "Disco_B" and #hitsOf("songs") == 1)
check("Reset is on now", not BTN.Reset.disabled)
click(hitsOf("songs")[1], true)
check("a double click adds", #win.s.pl[1].songs == 3 and #hitsOf("songs") == 0)
check("an empty list says so", EMPTY[1] == defaults.UI_ZeD_LSPL_NoSongs)
click(hitsOf("pl")[1], true)
check("a double click on the playlist removes", #win.s.pl[1].songs == 2 and win.s.pl[1].songs[1] == "Disco_B")
click(hitsOf("styles")[5])
check("a style row opens the style", win.s.style == "Metal")
click(tmHit)
check("TM/CUSTOM's row does nothing without True Music", win.s.style == "Metal")
click(hitsOf("styles")[4])
check("Jazz's songs", win.s.style == "Jazz" and #hitsOf("songs") == 1)
win._name.text = "Night drive"
frame()
check("the open tab reads the name as it is typed", TABS[1].text == "Night drive")
local tab2
for _, h in ipairs(win._hits) do if h.kind == "tab" and h.n == 2 then tab2 = h end end
click(tab2)
check("a tab opens that playlist", win.s.idx == 2 and win._name.text == "Playlist2" and TABS[2].active)
check("the first keeps its new name", win.s.pl[1].name == "Night drive")
check("Clear is off on an empty playlist", BTN.Clear.disabled)
check("its list says so", EMPTY[#EMPTY] == defaults.UI_ZeD_LSPL_NoneYet)
local saveB
for _, h in ipairs(win._hits) do if h.kind == "btn" and h.id == "save" then saveB = h end end
click(saveB)
check("Save closes the window", win._done and not win.inUI and PL.win[0] == nil)
check("Save keeps the songs and the name", MD.LSJukeboxCustomPlaylist[1].name == "Night drive" and #MD.LSJukeboxCustomPlaylist[1].songs == 2)
check("the open mark is cleared", MD.LSPlaylistMenuOverlayPanel == false)

-- Cancel keeps nothing
win = PL.open(player)
frame()
click(hitsOf("pl")[1], true)
local cancelB
for _, h in ipairs(win._hits) do if h.kind == "btn" and h.id == "cancel" then cancelB = h end end
click(cancelB)
check("Cancel keeps nothing", win._done and #MD.LSJukeboxCustomPlaylist[1].songs == 2)
win = PL.open(player)
frame()
PL.listen(win.s, "Disco_A")
local hh = win.s.playing
win._name.hasFocus = true
win._name:onOtherKey(Keyboard.KEY_ESCAPE)
check("Escape in the name box: the box lets go (the game hands it the key)", not win._name.hasFocus and not win._done)
check("that press's release at ZeD's Escape hook: taken, and the window stays", ZeD.EscapeTakers.lsPlaylist() and not win._done)
NOW = NOW + 400
check("Escape again cancels and the song stops; the pause menu stays shut", ZeD.EscapeTakers.lsPlaylist() and win._done
    and STOPPED[#STOPPED] == hh)
check("with nothing open Escape is not taken", not ZeD.EscapeTakers.lsPlaylist())
win = PL.open(player)
frame()
win._find.input.hasFocus = true
win._find.input:onOtherKey(Keyboard.KEY_ESCAPE)
check("Escape in Find: the box lets go, and its release leaves the window up",
    not win._find.input.hasFocus and ZeD.EscapeTakers.lsPlaylist() and not win._done)
win._find.input:onOtherKey(99)
check("another key in Find is the box's own", not win._done)
NOW = NOW + 400
check("Escape after that cancels", ZeD.EscapeTakers.lsPlaylist() and win._done)

-- the controller ----------------------------------------------------------------------------------
MX, MY, MOUSE_ON = -1, -1, false
local JD = { player = 0, focus = "the game" }
JoypadState.players[1] = JD
MD.LSJukeboxCustomPlaylist[1].songs = { "Disco_A" }
win = PL.open(player)
check("a pad player's pad goes to the window", JD.focus == win and win.prevFocus == "the game")
frame()
frame()
check("it lands on the first song", win._foc.list == "songs" and win._foc.i == 1 and win.s.songSel == "Disco_B")
local pr = win:getFooterPrompts()
check("the prompts: A Add, X Listen, B Cancel", pr[1].label == "Add" and pr[2].glyph == "X" and pr[2].label == "Listen" and pr[3].label == "Cancel")
check("the pad's help line for a song", HELP == defaults.UI_ZeD_LSPL_HelpSongPad)
win:onJoypadDown(Joypad.XButton, JD)
check("X listens to the song", win.s.playingSong == "Disco_B")
win:onJoypadDown(Joypad.XButton, JD)
check("X again stops it", win.s.playing == nil)
win:onJoypadDown(Joypad.AButton, JD)
frame()
check("A adds the song", #win.s.pl[1].songs == 2 and win.s.pl[1].songs[2] == "Disco_B")
check("the focus stays on the row, now the next song", win._foc.list == "songs" and win._foc.i == 1 and win.s.songSel == "Disco_C (live)")
win:onJoypadDirUp()
frame()
check("Up off the top of the songs goes to Find", win._foc.id == "find")
check("the prompts on Find: A Keyboard", win:getFooterPrompts()[1].label == "Keyboard")
win:onJoypadDirDown()
frame()
check("Down from Find goes back to the songs", win._foc.list == "songs" and win._foc.i == 1)
win:onJoypadDirLeft()
frame()
check("Left goes to the styles", win._foc.list == "styles", tostring(win._foc.list) .. " " .. tostring(win._foc.id) .. " " .. tostring(win._foc.i))
check("the prompts on a style: A Choose", win:getFooterPrompts()[1].label == "Choose")
win:onJoypadDirRight()
frame()
check("Right comes back to the songs", win._foc.list == "songs")
win:onJoypadDirRight()
frame()
check("Right again goes to the playlist", win._foc.list == "pl" and win.s.plSel ~= nil)
check("the prompts there: A Remove", win:getFooterPrompts()[1].label == "Remove")
win:onJoypadDirDown()
frame()
check("Down steps along the playlist", win._foc.list == "pl" and win._foc.i == 2 and win.s.plSel == "Disco_B")
win:onJoypadDown(Joypad.AButton, JD)
frame()
check("A removes it, the focus on the row before", #win.s.pl[1].songs == 1 and win._foc.list == "pl" and win._foc.i == 1)
win:onJoypadDirDown()
frame()
check("Down past the end reaches the buttons under it", win._foc.id == "remove" or win._foc.id == "clear" or win._foc.id == "reset", tostring(win._foc.id))
win._foc = { id = "clear" }
frame()
win:onJoypadDown(Joypad.AButton, JD)
frame()
check("A on Clear empties the playlist", #win.s.pl[1].songs == 0)
check("Clear shut off: the focus moves to a stop that is there", win._foc.id ~= "clear", tostring(win._foc.id))
win._foc = { list = "pl", i = 1 }
frame()
check("a list that is empty hands the focus to its box", win._foc.id == "name")
win._foc = { id = "tab3" }
frame()
win:onJoypadDown(Joypad.AButton, JD)
frame()
check("A on a tab opens it", win.s.idx == 3)
win._foc = { list = "styles", i = 12 }
frame()
win:onJoypadDown(Joypad.AButton, JD)
check("A on TM/CUSTOM does nothing without True Music", win.s.style == "Disco")
local tpr = win:getFooterPrompts()
check("the pad's line says why, and offers no A (the help line shows the prompts on a pad)", tpr[1] == "True Music mod not found"
    and tpr[2].glyph == "B" and #tpr == 2, tostring(tpr[1]))
win._foc = { list = "styles", i = 10 }
frame()
win:onJoypadDown(Joypad.AButton, JD)
check("A on a style opens it", win.s.style == "Rock")
local PAUSED = 0
JD.controller = { onPauseButtonPressed = function() PAUSED = PAUSED + 1 end }
win:onJoypadDown(Joypad.Start, JD)
check("the pad's Start pauses the game; the window keeps the pad", PAUSED == 1 and JD.focus == win and not win._done)
win:onJoypadDown(Joypad.BButton, JD)
check("B cancels and the pad goes back", win._done and JD.focus == "the game")
JoypadState.players[1] = nil

-- the jukebox's menu ------------------------------------------------------------------------------
local juke = { valid = true, getSquare = function() return {} end, md = { OnOff = "on", customPlaylist = { "Disco_A", "Jazz_1", "Disco_C (live)" } } }
juke.getModData = function() return juke.md end
ORIG = {}
JukeboxMenu.onManagePlaylist(player, juke, "manage")
check("Manage opens ZeD's window, not the mod's", PL.win[0] ~= nil and #ORIG == 0)
PL.win[0]:finish()
MD.LSJukeboxCustomPlaylist[2].songs = { "Jazz_1" }
JukeboxMenu.onManagePlaylist(player, juke, "share", 2)
local dq = DIALOGS[#DIALOGS]
check("Import over songs asks ZeD's question", dq and dq.up and dq.yesno and #ORIG == 0)
check("with the mod's lines and the playlist's name", dq.text == "About to overwrite existing playlist:\nPlaylist2\nPrevious music selection will be replaced\nAre you sure?", dq.text)
dq.onclick(dq.target, { internal = "NO" }, dq.p1, dq.p2)
check("No keeps the songs", #MD.LSJukeboxCustomPlaylist[2].songs == 1 and #HALO == 0)
dq.onclick(dq.target, { internal = "YES" }, dq.p1, dq.p2)
check("Yes takes the jukebox's songs", #MD.LSJukeboxCustomPlaylist[2].songs == 3 and MD.LSJukeboxCustomPlaylist[2].songs[2] == "Jazz_1")
check("and says so over the head, the mod's two lines", HALO[1] == "New playlist imported with " and HALO[2] == "3 songs")
juke.md.customPlaylist[4] = "Rock_9"
check("the playlist is a copy of the jukebox's", #MD.LSJukeboxCustomPlaylist[2].songs == 3)
JukeboxMenu.onManagePlaylist(player, juke, "share", 4)
check("into an empty playlist it is the mod's own", #ORIG == 1 and ORIG[1].action == "share" and ORIG[1].idx == 4)
local nd = #DIALOGS
juke.md.OnOff = "off"
JukeboxMenu.onManagePlaylist(player, juke, "share", 2)
JukeboxMenu.onManagePlaylist(player, juke, "manage")
check("a jukebox that is off does nothing", #DIALOGS == nd and PL.win[0] == nil and #ORIG == 1)
juke.md.OnOff = "on"
SAFE = true
JukeboxMenu.onManagePlaylist(player, juke, "manage")
check("in safe mode it is the mod's", #ORIG == 2 and PL.win[0] == nil)
SAFE = false
local w1 = JukeboxMenu.onManagePlaylist
PL.wrap()
for _, fn in ipairs(STARTS) do fn() end
check("wrapping twice wraps once", JukeboxMenu.onManagePlaylist == w1)

print(checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
