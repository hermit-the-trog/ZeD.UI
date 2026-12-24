-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_Playlist.lua
-- ============================================================================
-- LIFESTYLE: HOBBIES' PLAYLISTS AS A ZeD WINDOW (punch 284, piece 6, part 2). Client.
--
-- (Hermit, Dec 3 2026: the playlists become a ZeD window; the import question becomes ZeD's.) A jukebox's
-- My Playlists > Manage Playlists opened the mod's own window (LSPlaylistMenu: a picture background, 13 style
-- buttons, two lists and round buttons). It opens ZeD's instead, titled with the mod's "My Playlists":
--   * the 4 playlists are tabs at the top, each showing its name; the one open is the one edited below;
--   * down the left, the 13 styles in the mod's words (CLASSICAL ... WORLD). TM/CUSTOM is shut off without
--     True Music, its reason (the mod's) on the help line;
--   * in the middle, Find and the style's songs, the ones already in the playlist left out (as the mod's list).
--     Listen plays a little of the picked song and turns into Stop; Add (or a double click) puts it in;
--   * on the right, the playlist's name (20 letters at most, as the mod's box) and its songs. Remove (or a double
--     click) takes the picked one out, Clear empties it, Reset brings back its songs as they were last saved;
--   * the band at the foot: how many songs, then Cancel (nothing kept) and Save (all four kept, the mod's way:
--     the player's LSJukeboxCustomPlaylist, each one's name and songs).
-- On a controller the window holds the pad: the D-pad walks what is there (Up and Down step along a list, and off
-- its ends), A presses (a song: Add; a playlist's song: Remove; a style or a tab: open it; a box: the pad
-- keyboard), X listens to the song under it or stops it, B is Cancel.
-- Import Playlist > To <playlist> over a playlist that already has songs asked on the mod's fogged panel
-- (PlaylistImportConfirm). It is ZeD's question now, with the mod's lines; Yes takes the jukebox's songs, the
-- mod's two lines over the head say how many. Into an empty playlist the import is the mod's own (no question).
-- In safe mode (windows) both are the mod's.
-- ============================================================================

local MOD_ID = "LifestyleHobbies"

-- Is the mod on? An id from getActivatedMods() can carry a leading backslash.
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

require "ISUI/ISTextEntryBox"
require "ZeD/Tokens"
require "ZeD/Atoms"
require "ZeD/Molecules"
require "ZeD/Organisms"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local PL = ZeD.ModSupport.LifestylePlaylist or {}
ZeD.ModSupport.LifestylePlaylist = PL

-- the mod's styles, in its order (its category buttons); "tm" is True Music's cassettes
PL.STYLES = { "Classical", "Country", "Disco", "Jazz", "Metal", "Pop", "Rap", "RB", "Reggae", "Rock", "Salsa", "tm", "World" }
PL.FIRST = "Disco"          -- (the style the mod's window opens on)
PL.NAME_MAX = 20            -- (the mod's name box)
PL.PREFIX = "Cassette"      -- (True Music's sounds; the lists show them without it)
PL.DOUBLE_MS = 400          -- (two clicks on one row this close are a double click)
PL.win = PL.win or {}       -- [playerNum] = the open window

-- sizes in design units (px() scales them)
local U = { W = 780, PAD = 12, GAP = 12, STYLE_W = 150, PL_W = 260, ROWS = 13, NAME_LABEL_GAP = 8 }

-- ZeD's own words in the window (the rest are the mod's, in its languages)
if ZeD.trDefaults then
    ZeD.trDefaults({
        UI_ZeD_LSPL_Styles = "Styles",
        UI_ZeD_LSPL_Name = "Name",
        UI_ZeD_LSPL_Listen = "Listen",
        UI_ZeD_LSPL_Stop = "Stop",
        UI_ZeD_LSPL_Add = "Add",
        UI_ZeD_LSPL_Remove = "Remove",
        UI_ZeD_LSPL_Clear = "Clear",
        UI_ZeD_LSPL_Reset = "Reset",
        UI_ZeD_LSPL_Playing = "Playing",
        UI_ZeD_LSPL_Count = "Songs in this playlist: %1",
        UI_ZeD_LSPL_NoSongs = "No songs here.",
        UI_ZeD_LSPL_NoneYet = "No songs yet. Add them from the list in the middle.",
        UI_ZeD_LSPL_HelpSong = "Double-click or Add puts it in the playlist. Listen plays a little of it.",
        UI_ZeD_LSPL_HelpSongPad = "A puts it in the playlist. X plays a little of it.",
        UI_ZeD_LSPL_HelpPl = "Double-click or Remove takes it out of the playlist. Listen plays a little of it.",
        UI_ZeD_LSPL_HelpPlPad = "A takes it out of the playlist. X plays a little of it.",
        UI_ZeD_LSPL_HelpName = "The playlist's name, up to 20 letters.",
        UI_ZeD_LSPL_HelpListen = "Plays a little of the picked song.",
        UI_ZeD_LSPL_HelpStop = "Stops the song.",
        UI_ZeD_LSPL_HelpRemove = "Takes the picked song out of the playlist.",
    })
end

local function tr(key, ...) return ZeD.tr and ZeD.tr(key, ...) or key end
local function px(n) return ZeD.T.px(n) end
local function fh(f) return ZeD.TM:getFontHeight(f) end
local function tw(f, s) return ZeD.TM:MeasureStringX(f, s) end
local function inRect(r, x, y) return r and x >= r.x and x < r.x + r.w and y >= r.y and y < r.y + r.h end
local function sound(n) pcall(function() ZeD.uiSound(n or "UIActivateButton") end) end
local function copy(list)
    local out = {}
    for i = 1, #(list or {}) do out[i] = list[i] end
    return out
end
local function trim(s)
    local t = tostring(s or ""):gsub("^%s+", "")
    t = t:gsub("%s+$", "")
    return t
end

-- ---------------------------------------------------------------------------
-- THE MOD'S FACTS
-- ---------------------------------------------------------------------------
--- Is ZeD drawing the playlists? (Safe mode for windows hands them back to the mod.)
function PL.inZeD()
    if ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on("windows") then return false end
    return ZeD_Window ~= nil and ZeD.T ~= nil
end

--- A style's name, the mod's word ("UI_LSPM_DiscoCat": DISCO).
function PL.styleName(k)
    return getText("UI_LSPM_" .. (k == "tm" and "TM" or tostring(k)) .. "Cat")
end

--- Can the TM/CUSTOM style be picked? (The mod shuts its button off without True Music's songs.)
function PL.hasTM()
    return (LS_AMcache and LS_AMcache['truemusic']) and true or (GlobalMusic ~= nil)
end

--- A song as the lists show it: True Music's without "Cassette".
function PL.display(song)
    song = tostring(song or "")
    if song:sub(1, #PL.PREFIX) == PL.PREFIX then return song:sub(#PL.PREFIX + 1) end
    return song
end

--- The style's songs as the mod's list has them (LSPMgetMusicOptions): its track list (True Music's cassettes for
--- "tm"), the ones in the playlist left out, matched to the Find words (any case), sorted.
function PL.songs(style, inList, find)
    local all = {}
    if style == "tm" then
        if GlobalMusic then
            for k, _ in pairs(GlobalMusic) do
                k = tostring(k)
                if k:sub(1, #PL.PREFIX) == PL.PREFIX then all[#all + 1] = k end
            end
        end
    else
        local ok, tracks = pcall(require, "JukeboxTracksCustom/" .. tostring(style))
        if ok and type(tracks) == "table" then
            for _, v in ipairs(tracks) do
                if v and v.sound then all[#all + 1] = tostring(v.sound) end
            end
        end
    end
    local have = {}
    for _, s in ipairs(inList or {}) do have[tostring(s)] = true end
    local f = string.lower(trim(find))
    local out = {}
    for _, s in ipairs(all) do
        if not have[s] and (f == "" or string.find(string.lower(s), f, 1, true)) then out[#out + 1] = s end
    end
    table.sort(out)
    return out
end

--- The player's four playlists (the mod's, made the mod's way when the player has none yet).
function PL.data(player)
    local md = player and player:getModData()
    if not md then return nil end
    if type(md.LSJukeboxCustomPlaylist) ~= "table" then
        md.LSJukeboxCustomPlaylist = {}
        for n = 1, 4 do md.LSJukeboxCustomPlaylist[n] = { name = "Playlist" .. n, songs = {} } end
    end
    return md.LSJukeboxCustomPlaylist
end

-- ---------------------------------------------------------------------------
-- THE EDIT (a copy of the four; nothing reaches the player until Save)
-- ---------------------------------------------------------------------------
function PL.newState(data)
    local s = { idx = 1, style = PL.FIRST, find = "", pl = {}, orig = data }
    for n = 1, 4 do
        local d = data and data[n] or {}
        s.pl[n] = { name = tostring(d.name or ("Playlist" .. n)), songs = copy(d.songs) }
    end
    return s
end

function PL.cur(s) return s.pl[s.idx] end

-- (the edit's songs changed: the kept list below is worked out again)
local function moved(s) s.rev = (s.rev or 0) + 1 end

--- The songs list in the middle for the edit as it stands. The window asks on every frame, and a style has hundreds
--- of songs to match and sort (Dec 22 2026): the answer is kept on the edit until the style, the playlist, its songs or
--- the Find words change. Callers only read it.
function PL.left(s)
    local songs, k = PL.cur(s).songs, s.kept
    if not k then k = {}; s.kept = k end
    if not k.list or k.style ~= s.style or k.songs ~= songs or k.n ~= #songs or k.rev ~= s.rev or k.find ~= s.find
        or k.tm ~= GlobalMusic then
        k.list = PL.songs(s.style, songs, s.find)
        k.style, k.songs, k.n, k.rev, k.find, k.tm = s.style, songs, #songs, s.rev, s.find, GlobalMusic
    end
    return k.list
end

function PL.setStyle(s, k)
    if k == "tm" and not PL.hasTM() then return false end
    if s.style == k then return false end
    s.style = k
    s.songSel = nil
    return true
end

function PL.add(s, song)
    if not song then return false end
    local list = PL.cur(s).songs
    for _, v in ipairs(list) do if v == song then return false end end
    list[#list + 1] = song
    moved(s)
    if s.songSel == song then s.songSel = nil end
    return true
end

function PL.remove(s, song)
    local list = PL.cur(s).songs
    for i, v in ipairs(list) do
        if v == song then
            table.remove(list, i)
            moved(s)
            if s.plSel == song then s.plSel = nil end
            return true
        end
    end
    return false
end

function PL.clear(s)
    PL.cur(s).songs = {}
    s.plSel = nil
end

--- Reset: the open playlist's songs as they were saved (the mod's ResetPlaylist).
function PL.reset(s)
    local d = s.orig and s.orig[s.idx]
    PL.cur(s).songs = copy(d and d.songs)
    s.plSel = nil
end

--- Would Reset change anything?
function PL.changed(s)
    local d = s.orig and s.orig[s.idx]
    local a, b = PL.cur(s).songs, (d and d.songs) or {}
    if #a ~= #b then return true end
    for i = 1, #a do if a[i] ~= b[i] then return true end end
    return false
end

function PL.switch(s, n)
    if n < 1 or n > 4 or n == s.idx then return false end
    s.idx = n
    s.plSel = nil
    s.songSel = nil
    return true
end

--- Save: all four go to the player, names and songs (the mod's CloseSave). A name left empty keeps the saved one.
function PL.save(s, player)
    local data = PL.data(player)
    if not data then return false end
    for n = 1, 4 do
        data[n] = data[n] or {}
        local name = trim(s.pl[n].name)
        if name == "" then name = tostring(data[n].name or ("Playlist" .. n)) end
        data[n].name = name
        data[n].songs = copy(s.pl[n].songs)
    end
    return true
end

-- a little of a song (the mod's Play and Stop: a UI sound)
function PL.listen(s, song)
    PL.stopListen(s)
    if not song then return end
    local ok, h = pcall(function() return getSoundManager():playUISound(song) end)
    if ok and h then s.playing, s.playingSong = h, song end
end

function PL.stopListen(s)
    if s.playing then pcall(function() getSoundManager():stopUISound(s.playing) end) end
    s.playing, s.playingSong = nil, nil
end

--- Has the song ended on its own? (Then Stop turns back into Listen.)
function PL.listenTick(s)
    if not s.playing then return end
    local ok, on = pcall(function() return getSoundManager():isPlayingUISound(s.playing) end)
    if ok and not on then s.playing, s.playingSong = nil, nil end
end

-- ---------------------------------------------------------------------------
-- THE WINDOW
-- ---------------------------------------------------------------------------
ZeD_LSPlaylist = ZeD_Window:derive("ZeD_LSPlaylist")

function ZeD_LSPlaylist:new(player, data)
    local o = ZeD_Window.new(self, 0, 0, 100, 100, getText("ContextMenu_PlayerPlaylist_Main"))
    o.player = player
    o.playerNum = player and player:getPlayerNum() or 0
    o.s = PL.newState(data)
    o.resizable = false
    o.pin = true
    o.anchorLeft, o.anchorRight, o.anchorTop, o.anchorBottom = true, false, true, false
    o.moveWithMouse = false
    o._scroll = { styles = 0, songs = 0, pl = 0 }
    o._foc = nil
    return o
end

function ZeD_LSPlaylist:createChildren()
    ZeD_Window.createChildren(self)
    self.minimumWidth, self.minimumHeight = 0, 0
    -- Find (the middle list's words)
    local f = ZeD_SearchField:new(0, 0, px(200))
    f:initialise()
    f.onFilter = function(_, text)
        self.s.find = text or ""
        self._scroll.songs = 0
    end
    self:addChild(f)
    self._find = f
    -- the open playlist's name
    local e = ISTextEntryBox:new(self.s.pl[self.s.idx].name, 0, 0, 100, 24)
    e:initialise()
    e:instantiate()
    e.zedEntry = true
    e.font = (ZeD.Text and ZeD.Text.entryFont) and ZeD.Text.entryFont() or UIFont.Small
    pcall(function() e:setMaxTextLength(PL.NAME_MAX) end)
    e.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    e.borderColor = { r = 0, g = 0, b = 0, a = 0 }
    self:addChild(e)
    self._name = e
    -- Escape in either box lets go of it, as the game's chat does (the game hands a typing box's Escape to the box
    -- alone). The time is kept: that press's release still reaches ZeD's key hook, and must not cancel the window too.
    local win = self
    local function letGo(box)
        return function(_, key)
            if key == Keyboard.KEY_ESCAPE then win._escAt = getTimestampMs(); box:unfocus() end
        end
    end
    e.onOtherKey = letGo(e)
    if f.input then f.input.onOtherKey = letGo(f.input) end
end

-- the lists' contents this frame
function ZeD_LSPlaylist:lists()
    local s = self.s
    return { styles = PL.STYLES, songs = PL.left(s), pl = PL.cur(s).songs }
end

-- ---------------------------------------------------------------------------
-- LAYOUT (every frame, from the live tokens)
-- ---------------------------------------------------------------------------
function ZeD_LSPlaylist:layout()
    local T = ZeD.T
    local pad, gap = px(U.PAD), px(U.GAP)
    local w = px(U.W)
    local tb = self:titleBarHeight()
    local L = self._L or {}
    self._L = L
    L.pad = pad
    L.tabY, L.tabH = tb + pad, T.tabH
    L.colY = L.tabY + L.tabH + pad
    L.headH = T.inputH
    L.rowH = T.rowH
    L.listY = L.colY + L.headH + px(6)
    L.listH = U.ROWS * L.rowH + 2 * px(1)
    L.btnY = L.listY + L.listH + px(8)
    L.btnH = T.buttonH
    L.box = {
        styles = { x = pad, y = L.listY, w = px(U.STYLE_W), h = L.listH },
        pl = { x = w - pad - px(U.PL_W), y = L.listY, w = px(U.PL_W), h = L.listH },
    }
    local mx = pad + px(U.STYLE_W) + gap
    L.box.songs = { x = mx, y = L.listY, w = L.box.pl.x - gap - mx, h = L.listH }
    L.bandY = L.btnY + L.btnH + pad
    local h = L.bandY + ZeD.Molecules.bandH() + self:footerHeight()
    if self.width ~= w or self.height ~= h then self:setWidth(w); self:setHeight(h) end
    -- placed once: the middle of the player's own screen, kept on it
    if not self._placed then
        self._placed = true
        local pn = self.playerNum
        local sl, st = getPlayerScreenLeft(pn), getPlayerScreenTop(pn)
        local sw, sh = getPlayerScreenWidth(pn), getPlayerScreenHeight(pn)
        local x = sl + math.max(0, math.floor((sw - w) / 2))
        local y = st + math.max(0, math.floor((sh - h) / 2))
        self:setX(x); self:setY(y)
    end
    -- the two boxes (children): Find over the songs, the name over the playlist
    local f = self._find
    if f then
        local b = L.box.songs
        if f.x ~= b.x or f.y ~= L.colY then f:setX(b.x); f:setY(L.colY) end
        if f.width ~= b.w or f.height ~= L.headH then f:setWidth(b.w); f:setHeight(L.headH) end
    end
    local e = self._name
    if e then
        local b = L.box.pl
        local lw = tw(T.fontF1, tr("UI_ZeD_LSPL_Name")) + px(U.NAME_LABEL_GAP)
        L.nameBox = { x = b.x + lw, y = L.colY, w = b.w - lw, h = L.headH }
        L.nameLabelX = b.x
        local eh = fh(e.font or UIFont.Small) + px(2)
        local ex, ey, ew = L.nameBox.x + px(6), L.colY + math.floor((L.headH - eh) / 2), L.nameBox.w - px(12)
        if e.x ~= ex or e.y ~= ey then e:setX(ex); e:setY(ey) end
        if e.width ~= ew or e.height ~= eh then e:setWidth(ew); e:setHeight(eh) end
    end
end

-- a list's rows: the view inside its box, whether it scrolls, its row rects
function ZeD_LSPlaylist:view(key, n)
    local L = self._L
    local b = L.box[key]
    local hl = px(1)
    local v = { x = b.x + hl, y = b.y + hl, w = b.w - 2 * hl, h = b.h - 2 * hl }
    v.total = n * L.rowH
    v.scrolls = v.total > v.h
    v.sbw = ZeD.T.sp.scrollbarW
    v.rowW = v.scrolls and (b.w - v.sbw - hl) or v.w
    local maxS = math.max(0, v.total - v.h)
    self._scroll[key] = math.max(0, math.min(self._scroll[key] or 0, maxS))
    v.maxS = maxS
    return v
end

function ZeD_LSPlaylist:rowRect(key, i, n)
    local v = self:view(key, n)
    return { x = v.x, y = v.y + (i - 1) * self._L.rowH - self._scroll[key], w = v.rowW, h = self._L.rowH }
end

-- keep a list's row in its view
function ZeD_LSPlaylist:showRow(key, i, n)
    local v = self:view(key, n)
    local top = (i - 1) * self._L.rowH
    if top < self._scroll[key] then self._scroll[key] = top
    elseif top + self._L.rowH > self._scroll[key] + v.h then self._scroll[key] = top + self._L.rowH - v.h end
end

-- ---------------------------------------------------------------------------
-- WHAT A BUTTON IS NOW
-- ---------------------------------------------------------------------------
function ZeD_LSPlaylist:buttons()
    local s = self.s
    local L = self._L
    local listening = s.playing ~= nil
    local pick = s.songSel or s.plSel
    local out = {
        listen = { id = "listen", text = listening and tr("UI_ZeD_LSPL_Stop") or tr("UI_ZeD_LSPL_Listen"),
            disabled = not listening and not pick,
            help = listening and tr("UI_ZeD_LSPL_HelpStop") or tr("UI_ZeD_LSPL_HelpListen") },
        add = { id = "add", text = tr("UI_ZeD_LSPL_Add"), disabled = not s.songSel, help = getText("Tooltip_LSPM_AddSong") },
        remove = { id = "remove", text = tr("UI_ZeD_LSPL_Remove"), disabled = not s.plSel, help = tr("UI_ZeD_LSPL_HelpRemove") },
        clear = { id = "clear", text = tr("UI_ZeD_LSPL_Clear"), disabled = #PL.cur(s).songs == 0, help = getText("Tooltip_LSPM_Clear") },
        reset = { id = "reset", text = tr("UI_ZeD_LSPL_Reset"), disabled = not PL.changed(s), help = getText("Tooltip_LSPM_Reset") },
        cancel = { id = "cancel", text = getText("UI_Cancel"), help = getText("Tooltip_LSPM_CloseNoSave") },
        save = { id = "save", text = getText("UI_btn_save"), variant = "primary", help = getText("Tooltip_LSPM_CloseSave") },
    }
    -- the rows of buttons under the songs and under the playlist (left to right)
    local M = ZeD.Molecules
    local function row(list, box)
        local x = box.x
        for _, b in ipairs(list) do
            b.w = M.buttonW(b.text)
            b.x, b.y, b.h = x, L.btnY, L.btnH
            x = x + b.w + px(8)
        end
    end
    -- (Listen keeps one width, the wider of its two words, so Add does not jump when it turns into Stop)
    out.listen.minW = math.max(M.buttonW(tr("UI_ZeD_LSPL_Listen")), M.buttonW(tr("UI_ZeD_LSPL_Stop")))
    row({ out.listen, out.add }, L.box.songs)
    out.listen.w = math.max(out.listen.w, out.listen.minW)
    out.add.x = out.listen.x + out.listen.w + px(8)
    row({ out.remove, out.clear, out.reset }, L.box.pl)
    return out
end

-- ---------------------------------------------------------------------------
-- THE CONTROLLER'S FOCUS
-- ---------------------------------------------------------------------------
-- _foc = { list = "styles" | "songs" | "pl", i = row } or { id = "tab1".."tab4" | "find" | "name" | a button's id }
local function focKey(f)
    if not f then return nil end
    if f.list then return "row:" .. f.list .. ":" .. tostring(f.i) end
    return "id:" .. tostring(f.id)
end

function ZeD_LSPlaylist:focusedKey() return self.joyfocus and focKey(self._foc) or nil end

-- the pad's pick follows its focus along the songs and the playlist
function ZeD_LSPlaylist:followFocus()
    local f = self._foc
    if not (f and f.list) then return end
    local lists = self._lists or self:lists()
    if f.list == "songs" then self.s.songSel = lists.songs[f.i]; self.s.plSel = nil
    elseif f.list == "pl" then self.s.plSel = lists.pl[f.i]; self.s.songSel = nil end
end

-- the focus still on something there (a list that emptied hands it to the box over it; a row past the end, the last)
function ZeD_LSPlaylist:checkFocus()
    local f = self._foc
    if not f then return end
    local lists = self._lists
    if f.list then
        local n = #(lists[f.list] or {})
        if n == 0 then
            self._foc = { id = (f.list == "pl") and "name" or ((f.list == "songs") and "find" or "tab1") }
        elseif f.i > n then
            f.i = n
            self:followFocus()
        end
        return
    end
    -- a button shut off: the stop nearest where it was
    local key = focKey(f)
    for _, st in ipairs(self._stops or {}) do if st.key == key then return end end
    local r = self._focRect
    if not r then return end
    local best, bd = nil, nil
    for _, st in ipairs(self._stops or {}) do
        local dx = (st.x + st.w / 2) - (r.x + r.w / 2)
        local dy = (st.y + st.h / 2) - (r.y + r.h / 2)
        local d = dx * dx + dy * dy
        if not bd or d < bd then best, bd = st, d end
    end
    if best then self._foc = best.foc; self:followFocus() end
end

-- the nearest stop in a direction: first the ones in line with it (beside it for Left and Right, over or under it
-- for Up and Down), the closest; with none in line, centre to centre with straight lines preferred (the car radio's
-- way). (In line first: Left from a song goes to the style beside it, not to a tab up the window that is nearer.)
local function nearest(stops, cur, dx, dy)
    if not cur then return nil end
    local cx, cy = cur.x + cur.w / 2, cur.y + cur.h / 2
    local best, bestScore, line, lineAlong, lineAcross = nil, nil, nil, nil, nil
    for _, h in ipairs(stops or {}) do
        local hx, hy = h.x + h.w / 2, h.y + h.h / 2
        local along = (hx - cx) * dx + (hy - cy) * dy
        local across = math.abs((hx - cx) * dy) + math.abs((hy - cy) * dx)
        if along > 2 then
            local ov
            if dx ~= 0 then ov = math.min(cur.y + cur.h, h.y + h.h) - math.max(cur.y, h.y)
            else ov = math.min(cur.x + cur.w, h.x + h.w) - math.max(cur.x, h.x) end
            if ov > 0 and (not lineAlong or along < lineAlong or (along == lineAlong and across < lineAcross)) then
                line, lineAlong, lineAcross = h, along, across
            end
            local score = along + across * 2.5
            if not bestScore or score < bestScore then best, bestScore = h, score end
        end
    end
    return line or best
end
PL.nearest = nearest

function ZeD_LSPlaylist:move(dx, dy)
    local f = self._foc
    self._lists = self._lists or self:lists()
    if not f then self._foc = { list = "songs", i = 1 }; self:checkFocus(); self:followFocus(); return end
    local cur = self._focRect
    if f.list then
        -- (a row the wheel scrolled away comes back into view first)
        local n = #(self._lists[f.list] or {})
        self:showRow(f.list, f.i, n)
        cur = self:rowRect(f.list, f.i, n)
    end
    -- along a list: Up and Down step its rows (and leave it off its ends)
    if f.list and dy ~= 0 then
        local n = #(self._lists[f.list] or {})
        local ni = f.i + dy
        if ni >= 1 and ni <= n then
            f.i = ni
            self:showRow(f.list, ni, n)
            self:followFocus()
            sound("UISelectListItem")
            return
        end
    end
    local best = nearest(self._stops, cur, dx, dy)
    if best then
        self._foc = { list = best.foc.list, i = best.foc.i, id = best.foc.id }
        if best.foc.list then self:showRow(best.foc.list, best.foc.i, #(self._lists[best.foc.list] or {})) end
        self:followFocus()
        sound("UISelectListItem")
    end
end

-- ---------------------------------------------------------------------------
-- DRAWING
-- ---------------------------------------------------------------------------
local function insetBox(p, x, y, w, h)
    local T = ZeD.T
    local b, bs = T.base, T.borderS
    p:drawRect(x, y, w, h, 1, b.r, b.g, b.b)
    p:drawRectBorder(x, y, w, h, bs.a or 1, bs.r, bs.g, bs.b)
    p:drawRect(x + px(1), y + px(1), w - 2 * px(1), px(1), 0.45, 0, 0, 0)
    p:drawRect(x + px(1), y + px(1), px(1), h - 2 * px(1), 0.45, 0, 0, 0)
end

-- one options table for ZeD.Focus.mark, reused every frame
local _fo = {}
local function focusOpts(self) _fo.win, _fo.pad, _fo.focused = self, true, true; return _fo end

-- one row: the pick's accent wash, the pointer's wash, the pad's mark, the words (and a word at the right)
local function drawRow(self, r, text, sel, hot, disabled, meta, onF)
    local T, A = ZeD.T, ZeD.Atoms
    if sel then
        local ac = T.accent
        self:drawRect(r.x, r.y, r.w, r.h, (T.selectionA or 0.30) * (disabled and T.disabledAlpha or 1), ac.r, ac.g, ac.b)
    end
    if hot and not disabled then local hv = T.hover; self:drawRect(r.x, r.y, r.w, r.h, hv.a or 1, hv.r, hv.g, hv.b) end
    local swap = onF and ZeD.Focus.mark(self, r.x, r.y, r.w, r.h, focusOpts(self)) or false
    local f2 = T.fontF2
    local inset = px(8)
    local room = r.w - inset * 2
    if meta then
        local mw = tw(T.fontF1, meta)
        local mc = swap and T.textOnFocus or (T.textSec or T.textDim)
        self:drawText(meta, r.x + r.w - inset - mw, r.y + math.floor((r.h - fh(T.fontF1)) / 2), mc.r, mc.g, mc.b, mc.a or 1, T.fontF1)
        room = room - mw - px(8)
    end
    local c = swap and T.textOnFocus or T.text
    self:drawText(A.truncateText(tostring(text or ""), f2, math.max(px(10), room)), r.x + inset, r.y + math.floor((r.h - fh(f2)) / 2),
        c.r, c.g, c.b, (c.a or 1) * (disabled and T.disabledAlpha or 1), f2)
end

function ZeD_LSPlaylist:drawList(key, items, nameOf, selOf, metaOf, disabledOf, help, mouse, mx, my, hits, stops)
    local T = ZeD.T
    local b = self._L.box[key]
    local n = #items
    local v = self:view(key, n)
    insetBox(self, b.x, b.y, b.w, b.h)
    local f = self._foc
    local fk = self.joyfocus and f and f.list == key and f.i or nil
    self:setStencilRect(v.x, v.y, v.w, v.h)
    local sc = self._scroll[key]
    local first = math.max(1, math.floor(sc / self._L.rowH) + 1)
    for i = first, n do
        local r = { x = v.x, y = v.y + (i - 1) * self._L.rowH - sc, w = v.rowW, h = self._L.rowH }
        if r.y >= v.y + v.h then break end
        local dis = disabledOf and disabledOf(items[i]) or false
        local hot = mouse and inRect(r, mx, my) and my >= v.y and my < v.y + v.h
        drawRow(self, r, nameOf(items[i]), selOf(items[i]), hot, dis, metaOf and metaOf(items[i]) or nil, fk == i)
        -- (the part of the row inside the view takes the press)
        local top, bot = math.max(r.y, v.y), math.min(r.y + r.h, v.y + v.h)
        if bot > top then
            local hr = { x = r.x, y = top, w = r.w, h = bot - top, kind = "row", list = key, i = i, item = items[i], disabled = dis }
            hits[#hits + 1] = hr
            if not dis then stops[#stops + 1] = { x = hr.x, y = hr.y, w = hr.w, h = hr.h, key = "row:" .. key .. ":" .. i, foc = { list = key, i = i } } end
        end
        if hot then
            local hp = type(help) == "function" and help(items[i]) or help
            if hp then ZeD.Help.set(self, hp) end
        end
        if fk == i then self._focRect = { x = r.x, y = r.y, w = r.w, h = r.h } end
    end
    self:clearStencilRect()
    if n == 0 then
        local words = (key == "pl") and tr("UI_ZeD_LSPL_NoneYet") or tr("UI_ZeD_LSPL_NoSongs")
        ZeD.Molecules.drawEmptyLine(self, v.x + px(8), v.y + px(8), v.w - px(16), words)
    end
    if v.scrolls then
        ZeD.Molecules.scrollBar(self, self, "lspl:" .. key, b.x + b.w - v.sbw, b.y, v.sbw, b.h, self._scroll[key], v.total,
            function(val) self._scroll[key] = val end, { step = self._L.rowH, view = v.h, inRight = true, inTop = true, inBottom = true })
    end
end

function ZeD_LSPlaylist:prerender()
    local T = ZeD.T
    self.minimumWidth, self.minimumHeight = 0, 0
    if self._done then return end
    self:layout()
    ZeD_Window.prerender(self)
    self.minimumWidth, self.minimumHeight = 0, 0
    local A, M = ZeD.Atoms, ZeD.Molecules
    local s = self.s
    local L = self._L
    local w = self.width
    local mx, my = self:getMouseX(), self:getMouseY()
    local mouse = not self.joyfocus and self:isMouseOver()
    local hits, stops = {}, {}
    self._hits, self._stops = hits, stops
    self._lists = self:lists()
    self._focRect = nil
    local fk = self:focusedKey()
    -- the name in its box: the open tab reads it as it is typed
    if self._name and self._name.javaObject then
        local t = self._name:getInternalText() or ""
        if #t > PL.NAME_MAX then t = t:sub(1, PL.NAME_MAX) end
        s.pl[s.idx].name = t
    end
    -- the four playlists, tabs at the top (the line under them runs on to the right; the open one opens into the body)
    local x = L.pad
    local bw = T.line(T.borderW)
    for n = 1, 4 do
        local name = trim(s.pl[n].name)
        if name == "" then name = tostring((s.orig and s.orig[n] and s.orig[n].name) or ("Playlist" .. n)) end
        local tabW = math.floor(tw(T.fontF2, A.textCase and A.textCase(name) or name) + T.sp.tabPadX * 2)   -- (as drawTab makes it)
        local hot = mouse and mx >= x and mx < x + tabW and my >= L.tabY and my < L.tabY + L.tabH
        local onF = fk == ("id:tab" .. n)
        local tw2 = M.drawTab(self, x, L.tabY, name, n == s.idx, hot, false, { focus = onF and focusOpts(self) or nil })
        local r = { x = x, y = L.tabY, w = tw2, h = L.tabH }
        hits[#hits + 1] = { x = r.x, y = r.y, w = r.w, h = r.h, kind = "tab", n = n }
        stops[#stops + 1] = { x = r.x, y = r.y, w = r.w, h = r.h, key = "id:tab" .. n, foc = { id = "tab" .. n } }
        if onF then self._focRect = r end
        x = x + tw2 - bw   -- (neighbors share one upright line: the director's pick, Dec 24 2026)
    end
    x = x + bw
    local bc = T.borderS
    if x < w - L.pad then self:drawRect(x, L.tabY + L.tabH - bw, w - L.pad - x, bw, bc.a or 1, bc.r, bc.g, bc.b) end
    -- the heads: Styles over the left, Find over the middle (a child), the name over the right
    local hc = T.textHead or T.text
    local f1 = T.fontF1
    self:drawText(tr("UI_ZeD_LSPL_Styles"), L.box.styles.x, L.colY + math.floor((L.headH - fh(f1)) / 2), hc.r, hc.g, hc.b, hc.a or 1, f1)
    self:drawText(tr("UI_ZeD_LSPL_Name"), L.nameLabelX, L.colY + math.floor((L.headH - fh(f1)) / 2), hc.r, hc.g, hc.b, hc.a or 1, f1)
    insetBox(self, L.nameBox.x, L.nameBox.y, L.nameBox.w, L.nameBox.h)
    local fb = L.box.songs
    local findR = { x = fb.x, y = L.colY, w = fb.w, h = L.headH }
    stops[#stops + 1] = { x = findR.x, y = findR.y, w = findR.w, h = findR.h, key = "id:find", foc = { id = "find" } }
    stops[#stops + 1] = { x = L.nameBox.x, y = L.nameBox.y, w = L.nameBox.w, h = L.nameBox.h, key = "id:name", foc = { id = "name" } }
    if fk == "id:find" then
        self._focRect = findR
        ZeD.Focus.mark(self, findR.x - px(2), findR.y - px(2), findR.w + px(4), findR.h + px(4), focusOpts(self))
    elseif fk == "id:name" then
        self._focRect = L.nameBox
        ZeD.Focus.mark(self, L.nameBox.x - px(2), L.nameBox.y - px(2), L.nameBox.w + px(4), L.nameBox.h + px(4), focusOpts(self))
    end
    if mouse and inRect(L.nameBox, mx, my) then ZeD.Help.set(self, tr("UI_ZeD_LSPL_HelpName")) end
    -- the three lists
    local hasTM = PL.hasTM()
    local pad = self.joyfocus ~= nil
    self:drawList("styles", self._lists.styles, PL.styleName,
        function(k) return k == s.style end, nil,
        function(k) return k == "tm" and not hasTM end,
        function(k) if k == "tm" and not hasTM then return getText("Tooltip_LSPM_TMCat") end return nil end,
        mouse, mx, my, hits, stops)
    local playing = tr("UI_ZeD_LSPL_Playing")
    local function meta(song) return (s.playingSong == song) and playing or nil end
    self:drawList("songs", self._lists.songs, PL.display,
        function(song) return song == s.songSel end, meta, nil,
        pad and tr("UI_ZeD_LSPL_HelpSongPad") or tr("UI_ZeD_LSPL_HelpSong"), mouse, mx, my, hits, stops)
    self:drawList("pl", self._lists.pl, PL.display,
        function(song) return song == s.plSel end, meta, nil,
        pad and tr("UI_ZeD_LSPL_HelpPlPad") or tr("UI_ZeD_LSPL_HelpPl"), mouse, mx, my, hits, stops)
    -- the buttons under the songs and under the playlist
    local btns = self:buttons()
    self._btns = btns
    for _, k in ipairs({ "listen", "add", "remove", "clear", "reset" }) do
        local b = btns[k]
        local onF = fk == ("id:" .. k)
        local hot = mouse and not b.disabled and inRect(b, mx, my)
        M.drawButton(self, b.x, b.y, b.w, b.h, b.text, b.variant or "default", self._down and self._down.id == k and hot, nil,
            { hover = hot, disabled = b.disabled, focus = onF and focusOpts(self) or nil, help = b.help, win = self })
        hits[#hits + 1] = { x = b.x, y = b.y, w = b.w, h = b.h, kind = "btn", id = k, disabled = b.disabled }
        if not b.disabled then stops[#stops + 1] = { x = b.x, y = b.y, w = b.w, h = b.h, key = "id:" .. k, foc = { id = k } } end
        if onF then self._focRect = { x = b.x, y = b.y, w = b.w, h = b.h } end
        if hot and b.help then ZeD.Help.set(self, b.help) end
    end
    -- the band: how many songs, then Cancel and Save (the main one last)
    local list = {}
    for i, k in ipairs({ "cancel", "save" }) do
        local b = btns[k]
        local hv = nil
        if not mouse then hv = false end
        list[i] = { label = b.text, variant = b.variant, id = k, help = b.help, hover = hv,
            focus = (fk == ("id:" .. k)) and focusOpts(self) or nil }
    end
    local _, out = M.drawBand(self, 0, L.bandY, w, { buttons = list, win = self,
        status = { text = tr("UI_ZeD_LSPL_Count", tostring(#PL.cur(s).songs)) } })
    for i, k in ipairs({ "cancel", "save" }) do
        local rr = out.buttons[i]
        if rr then
            hits[#hits + 1] = { x = rr.x, y = rr.y, w = rr.w, h = rr.h, kind = "btn", id = k }
            stops[#stops + 1] = { x = rr.x, y = rr.y, w = rr.w, h = rr.h, key = "id:" .. k, foc = { id = k } }
            if fk == ("id:" .. k) then self._focRect = { x = rr.x, y = rr.y, w = rr.w, h = rr.h } end
        end
    end
    -- the pad's words for what it is on
    if self.joyfocus then
        local f = self._foc
        if f and f.list == "styles" then
            local k = self._lists.styles[f.i]
            if k == "tm" and not hasTM then ZeD.Help.set(self, getText("Tooltip_LSPM_TMCat")) end
        elseif f and f.list == "songs" then ZeD.Help.set(self, tr("UI_ZeD_LSPL_HelpSongPad"))
        elseif f and f.list == "pl" then ZeD.Help.set(self, tr("UI_ZeD_LSPL_HelpPlPad"))
        elseif f and f.id == "name" then ZeD.Help.set(self, tr("UI_ZeD_LSPL_HelpName"))
        elseif f and f.id and btns[f.id] and btns[f.id].help then ZeD.Help.set(self, btns[f.id].help) end
    end
    self:checkFocus()
end

function ZeD_LSPlaylist:render() ZeD_Window.render(self) end

function ZeD_LSPlaylist:getFooterPrompts()
    if not self.joyfocus then return nil end
    local f = self._foc
    local out = {}
    local note = nil
    if f and f.list == "songs" then
        out[#out + 1] = { glyph = "A", label = tr("UI_ZeD_LSPL_Add") }
    elseif f and f.list == "pl" then
        out[#out + 1] = { glyph = "A", label = tr("UI_ZeD_LSPL_Remove") }
    elseif f and f.list == "styles" and (self._lists or self:lists()).styles[f.i] == "tm" and not PL.hasTM() then
        note = getText("Tooltip_LSPM_TMCat")   -- (A does nothing there: the reason leads the pad's line)
    elseif f and (f.list == "styles" or (f.id and f.id:sub(1, 3) == "tab")) then
        out[#out + 1] = { glyph = "A", label = tr("UI_ZeD_Prompt_Select") }
    elseif f and (f.id == "find" or f.id == "name") then
        out[#out + 1] = { glyph = "A", label = tr("UI_ZeD_Prompt_Keyboard") }
    else
        out[#out + 1] = { glyph = "A", label = tr("UI_ZeD_Prompt_Press") }
    end
    if f and (f.list == "songs" or f.list == "pl") then
        out[#out + 1] = { glyph = "X", label = self.s.playing and tr("UI_ZeD_LSPL_Stop") or tr("UI_ZeD_LSPL_Listen") }
    end
    out[#out + 1] = { glyph = "B", label = getText("UI_Cancel") }
    -- (on a pad the help line shows these prompts instead of its help text, so a reason goes in as plain words,
    -- cut to the room the prompts leave it, measured as the line measures its pictures)
    if note and note ~= "" then
        local room = ZeD.footerNoteRoom and ZeD.footerNoteRoom(self, out) or 0
        if room >= px(40) then table.insert(out, 1, ZeD.Atoms.truncateText(note, ZeD.T.fontF2, room)) end
    end
    return out
end

-- ---------------------------------------------------------------------------
-- ACTING
-- ---------------------------------------------------------------------------
-- the name box shows the open playlist's name (after a tab changes)
function ZeD_LSPlaylist:syncName()
    local e = self._name
    if e and e.javaObject then e:setText(self.s.pl[self.s.idx].name) end
end

function ZeD_LSPlaylist:pressButton(id)
    local s = self.s
    local b = self._btns and self._btns[id]
    if b and b.disabled then return end
    sound("UIActivateButton")
    if id == "listen" then
        if s.playing then PL.stopListen(s) else PL.listen(s, s.songSel or s.plSel) end
    elseif id == "add" then
        PL.add(s, s.songSel)
    elseif id == "remove" then
        PL.remove(s, s.plSel)
    elseif id == "clear" then
        PL.clear(s)
    elseif id == "reset" then
        PL.reset(s)
    elseif id == "cancel" then
        self:cancel()
    elseif id == "save" then
        PL.save(s, self.player)
        self:finish()
    end
end

function ZeD_LSPlaylist:pressTab(n)
    if PL.switch(self.s, n) then
        sound("UIActivateButton")
        self._scroll.pl = 0
        self._scroll.songs = 0
        self:syncName()
    end
end

function ZeD_LSPlaylist:pressRow(h, double)
    local s = self.s
    if h.disabled then return end
    if h.list == "styles" then
        if PL.setStyle(s, h.item) then sound("UIActivateButton"); self._scroll.songs = 0 end
    elseif h.list == "songs" then
        s.songSel, s.plSel = h.item, nil
        if double then PL.add(s, h.item); sound("UIActivateButton") else sound("UISelectListItem") end
    elseif h.list == "pl" then
        s.plSel, s.songSel = h.item, nil
        if double then PL.remove(s, h.item); sound("UIActivateButton") else sound("UISelectListItem") end
    end
end

function ZeD_LSPlaylist:openKeyboard(e)
    local jd = self.joyfocus
    if not (e and jd and OnScreenKeyboard and OnScreenKeyboard.Show) then return end
    local osk = OnScreenKeyboard.Show(jd.player or self.playerNum, e, jd)
    if osk then
        osk.prevFocus = self
        jd.focus = osk
        updateJoypadFocus(jd)
    end
end

--- Closes the window: the song stops, the boxes let go of the keyboard, the controller goes back where it was.
function ZeD_LSPlaylist:finish()
    if self._done then return end
    self._done = true
    PL.stopListen(self.s)
    for _, e in ipairs({ self._name, self._find and self._find.input }) do
        if e and e.javaObject and e:isFocused() then e:unfocus() end
    end
    self:setVisible(false)
    self:removeFromUIManager()
    if PL.win[self.playerNum] == self then PL.win[self.playerNum] = nil end
    local md = self.player and self.player:getModData()
    if md and md.LSPlaylistMenuOverlayPanel ~= "changeSkin" then md.LSPlaylistMenuOverlayPanel = false end
    local jd = JoypadState and JoypadState.players and JoypadState.players[self.playerNum + 1]
    if jd and jd.focus == self then
        local back = self.prevFocus
        if back and back.isVisible and not back:isVisible() then back = nil end
        jd.focus = back
        updateJoypadFocus(jd)
    end
end

function ZeD_LSPlaylist:cancel() self:finish() end

-- the close box (ZeD_Window:update)
function ZeD_LSPlaylist:close() self:cancel() end

-- ---------------------------------------------------------------------------
-- MOUSE
-- ---------------------------------------------------------------------------
function ZeD_LSPlaylist:hitAt(x, y)
    for _, h in ipairs(self._hits or {}) do if inRect(h, x, y) then return h end end
    return nil
end

local function sameHit(a, b)
    if not (a and b) or a.kind ~= b.kind then return false end
    if a.kind == "row" then return a.list == b.list and a.i == b.i end
    if a.kind == "tab" then return a.n == b.n end
    return a.id == b.id
end

function ZeD_LSPlaylist:onMouseDown(x, y)
    if not self:getIsVisible() then return true end
    local cb = self:closeRect()
    if cb and inRect(cb, x, y) then return true end
    if y < self:titleBarHeight() then
        self.moving = true
        self:bringToTop()
        return true
    end
    self._down = self:hitAt(x, y)
    return true
end
-- (a second click close behind the first comes as a double click: it is a press like any other)
function ZeD_LSPlaylist:onMouseDoubleClick(x, y) return self:onMouseDown(x, y) end

function ZeD_LSPlaylist:onMouseUp(x, y)
    self.moving = false
    local d = self._down
    self._down = nil
    local h = self:hitAt(x, y)
    if not (d and h and sameHit(d, h)) then return true end
    if h.kind == "btn" then self:pressButton(h.id)
    elseif h.kind == "tab" then self:pressTab(h.n)
    elseif h.kind == "row" then
        local now = getTimestampMs()
        local last = self._lastClick
        local double = last and sameHit(last.h, h) and (now - last.t) <= PL.DOUBLE_MS
        self._lastClick = (not double) and { h = h, t = now } or nil
        self:pressRow(h, double)
    end
    return true
end

function ZeD_LSPlaylist:onMouseUpOutside(x, y) self.moving = false; self._down = nil; return true end

function ZeD_LSPlaylist:onMouseMove(dx, dy)
    if self.moving then self:setX(self:getX() + dx); self:setY(self:getY() + dy) end
    return true
end
function ZeD_LSPlaylist:onMouseMoveOutside(dx, dy)
    if self.moving then self:setX(self:getX() + dx); self:setY(self:getY() + dy) end
end

function ZeD_LSPlaylist:onMouseWheel(del)
    local mx, my = self:getMouseX(), self:getMouseY()
    local L = self._L
    if not L then return true end
    for key, b in pairs(L.box) do
        if inRect(b, mx, my) then
            local n = #((self._lists or {})[key] or {})
            local v = self:view(key, n)
            self._scroll[key] = math.max(0, math.min(v.maxS, self._scroll[key] + ((del > 0) and 1 or -1) * L.rowH * 2))
        end
    end
    return true
end

-- Escape: ZeD's key hook asks its takers (Overrides/Prompts.lua; a ZeD question on top answers it first). The window
-- cancels and the pause menu stays shut; the press that just let go of a typing box (createChildren) does nothing more.
ZeD.EscapeTakers = ZeD.EscapeTakers or {}
-- (split view: Escape is the keyboard's, so the first player's; a controller player's playlist is left alone)
ZeD.EscapeTakers.lsPlaylist = function()
    local w = PL.win[0]
    if w and not w._done and w:isVisible() then
        if w._escAt and getTimestampMs() - w._escAt < 250 then w._escAt = nil; return true end
        w:cancel()
        return true
    end
    return false
end

function ZeD_LSPlaylist:update()
    ZeD_Window.update(self)
    if self._done then return end
    PL.listenTick(self.s)
    local jf = nil
    local jd = JoypadState and JoypadState.players and JoypadState.players[self.playerNum + 1]
    if jd and jd.focus == self then jf = jd end
    if PL.qaJoy then jf = PL.qaJoy end   -- (a test hook: the controller look without a controller)
    self.joyfocus = jf
    if jf and not self._foc then
        -- landing: the first song, what A adds (else Find)
        self._foc = { list = "songs", i = 1 }
        self._lists = self._lists or self:lists()
        self:checkFocus()
        self:followFocus()
    end
end

-- ---------------------------------------------------------------------------
-- CONTROLLER
-- ---------------------------------------------------------------------------
function ZeD_LSPlaylist:onGainJoypadFocus(jd) self.joyfocus = jd end
function ZeD_LSPlaylist:onLoseJoypadFocus(jd) self.joyfocus = nil end

function ZeD_LSPlaylist:pressFocus()
    local f = self._foc
    if not f then return end
    local lists = self._lists or self:lists()
    if f.list then
        local item = lists[f.list][f.i]
        if item == nil then return end
        local dis = f.list == "styles" and item == "tm" and not PL.hasTM()
        self:pressRow({ list = f.list, i = f.i, item = item, disabled = dis }, true)
        if f.list ~= "styles" then
            self._lists = self:lists()
            self:checkFocus()
            self:followFocus()
        end
    elseif f.id and f.id:sub(1, 3) == "tab" then
        self:pressTab(tonumber(f.id:sub(4)) or 1)
    elseif f.id == "find" then
        self:openKeyboard(self._find and self._find.input)
    elseif f.id == "name" then
        self:openKeyboard(self._name)
    else
        self:pressButton(f.id)
    end
end

function ZeD_LSPlaylist:onJoypadDown(button, jd)
    if ZeD.padStart and ZeD.padStart(button, jd, self.playerNum) then return end   -- (Start pauses: punch list 263)
    self.joyfocus = self.joyfocus or jd
    if button == Joypad.AButton then
        self:pressFocus()
    elseif button == Joypad.BButton then
        self:cancel()
    elseif button == Joypad.XButton then
        local f = self._foc
        if f and (f.list == "songs" or f.list == "pl") then
            local s = self.s
            local song = (self._lists or self:lists())[f.list][f.i]
            sound("UIActivateButton")
            if s.playing and s.playingSong == song then PL.stopListen(s) else PL.listen(s, song) end
        end
    end
end
function ZeD_LSPlaylist:onJoypadDirUp() self:move(0, -1) end
function ZeD_LSPlaylist:onJoypadDirDown() self:move(0, 1) end
function ZeD_LSPlaylist:onJoypadDirLeft() self:move(-1, 0) end
function ZeD_LSPlaylist:onJoypadDirRight() self:move(1, 0) end

-- ---------------------------------------------------------------------------
-- OPENING
-- ---------------------------------------------------------------------------
--- Opens ZeD's playlists for a player (the open one comes to the front). Takes the pad.
function PL.open(player)
    if not player then return nil end
    local pn = player:getPlayerNum()
    local old = PL.win[pn]
    if old and not old._done then old:bringToTop(); return old end
    local data = PL.data(player)
    if not data then return nil end
    player:getModData().LSPlaylistMenuOverlayPanel = true
    local win = ZeD_LSPlaylist:new(player, data)
    win:initialise()
    win:instantiate()
    win:addToUIManager()
    win:setAlwaysOnTop(true)
    win:layout()
    PL.win[pn] = win
    local jd = JoypadState and JoypadState.players and JoypadState.players[pn + 1]
    if jd then
        win.prevFocus = jd.focus
        setJoypadFocus(pn, win)
    end
    return win
end

-- ---------------------------------------------------------------------------
-- THE IMPORT QUESTION
-- ---------------------------------------------------------------------------
-- the mod's lines, one under the other: what it is about to do, the playlist's name, what is lost, the question
function PL.importText(player, idx)
    local data = PL.data(player)
    local name = data and data[idx] and tostring(data[idx].name or "") or ""
    local out = {}
    for _, s in ipairs({ getText("UI_PlaylistText"), name, getText("UI_PlaylistText2"), getText("UI_WardrobeText3") }) do
        if s and s ~= "" and s ~= " " then out[#out + 1] = s end
    end
    return table.concat(out, "\n")
end

--- The mod's import: the jukebox's songs into a playlist, and its two lines over the head.
function PL.importInto(player, idx, songs)
    local data = PL.data(player)
    if not (data and data[idx]) then return false end
    data[idx].songs = copy(songs)
    if HaloTextHelper and HaloTextHelper.addGoodText then
        HaloTextHelper.addGoodText(player, getText("IGUI_HaloNote_PlaylistGet"))
        HaloTextHelper.addGoodText(player, #data[idx].songs .. getText("IGUI_HaloNote_PlaylistGetEnd"))
    end
    return true
end

-- Yes: the import; No: nothing
function PL.onImportAnswer(player, button, idx, songs)
    if not (button and button.internal == "YES") then return end
    PL.importInto(player, idx, songs)
end

--- Asks before an import replaces a playlist's songs, as the game's question. True when it asked.
function PL.askImport(player, idx, songs)
    if not (player and ISModalDialog and ISModalDialog.new) then return false end
    local pn = player:getPlayerNum()
    -- (on this player's part of the screen: split view's second player sees it on their own half)
    local rl, rt, rw, rh = ZeD.playerRect(pn)
    local ok, dlg = pcall(ISModalDialog.new, ISModalDialog, rl + math.floor((rw - 320) / 2), rt + math.floor((rh - 160) / 2), 320, 160, PL.importText(player, idx), true, player,
        PL.onImportAnswer, pn, idx, copy(songs))
    if not (ok and dlg) then return false end
    dlg:initialise()
    dlg:addToUIManager()
    if JoypadState and JoypadState.players[pn + 1] and setJoypadFocus then setJoypadFocus(pn, dlg) end
    return true
end

-- the mod's check that the jukebox can still be used (its local jukeboxIsValid)
function PL.jukeboxOK(j)
    if not j then return false end
    if LSUtil and LSUtil.isValidObj then
        local ok, v = pcall(LSUtil.isValidObj, j, "JUKEBOX")
        if ok and not v then return false end
    end
    if LSUtil and LSUtil.sqrHasEnergy then
        local ok, v = pcall(function() return LSUtil.sqrHasEnergy(j:getSquare()) end)
        if ok and not v then return false end
    end
    local ok, md = pcall(function() return j:getModData() end)
    if ok and md and md.OnOff ~= "on" then return false end
    return true
end

-- ---------------------------------------------------------------------------
-- HOOKING THE MOD
-- ---------------------------------------------------------------------------
local function wrap()
    local J = JukeboxMenu
    if not (J and type(J.onManagePlaylist) == "function") or J._zedPlaylist then return end
    local orig = J.onManagePlaylist
    J._zedPlaylist = orig
    J.onManagePlaylist = function(player, Jukebox, action, idx, ...)
        if not PL.inZeD() or not player then return orig(player, Jukebox, action, idx, ...) end
        if not PL.jukeboxOK(Jukebox) then return end
        if action == "share" then
            local data = PL.data(player)
            local cur = data and data[idx]
            if cur and cur.songs and #cur.songs > 0 then
                pcall(function() getSoundManager():playUISound("UI_Button_SELECT") end)
                local songs = Jukebox:getModData().customPlaylist
                if PL.askImport(player, idx, songs) then return end
            end
            return orig(player, Jukebox, action, idx, ...)
        end
        if PL.open(player) then return end
        return orig(player, Jukebox, action, idx, ...)
    end
end
PL.wrap = wrap

pcall(wrap)
if Events and Events.OnGameStart then Events.OnGameStart.Add(function() pcall(wrap) end) end

return PL
