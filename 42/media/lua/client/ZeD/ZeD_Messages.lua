-- ZeD-UI/42/media/lua/client/ZeD/ZeD_Messages.lua
-- ============================================================================
-- MESSAGES: other mods' notes and errors, kept in one window — a notification
-- center. Client-side.
--
-- The store. A note (one OK button) that another mod opens with the game's own
-- dialog classes is caught here instead of covering the game: ZeD's prompt for
-- it (Overrides/Prompts.lua) is filed, never shown, and the Messages window
-- (ZeD_MessagesWindow.lua) presses its buttons, which still run the mod's
-- callback. A question still asks at once; its answer is copied here. The game's
-- own error list is read every two seconds and filed per mod. A toast says
-- what came (ZeD_MessagesWindow.lua draws it); a paper note with the count stands
-- in the screen's bottom right corner where the game's red error box was, while
-- anything is new (ZeD_ErrorBox.lua; on the belt before, Nov 22 2026).
--
-- Who opened a pop-up: the nearest Lua file on the call stack that belongs to
-- another mod (the game's call-frame functions; the mod folder in its path).
-- The game itself and ZeD are never caught. Only in game, never in safe mode.
-- ============================================================================

require "ZeD/Tr"
ZeD = ZeD or {}
ZeD.Messages = ZeD.Messages or {}
local M = ZeD.Messages

M.sources = M.sources or {}    -- name -> { name, kind = "mods" | "err" | "halo", items = { ... }, at = sequence }
M.toasts = M.toasts or {}      -- { kind = "warn" | "crit", head, text, source, untilMs }
M.seq = M.seq or 0             -- bumps on every change (the window and the belt re-read)
M.popups = M.popups or nil     -- mod name -> true: that mod's notes show as pop-ups (Zomboid/Lua/ZeD_messages.txt)

local FILE = "ZeD_messages.txt"
local TOAST_MS = 6000
local KEEP_ERRORS = 12          -- full error texts kept per mod (for the bug report); every one is counted

local function now() return getTimestampMs and getTimestampMs() or 0 end
local function bump() M.seq = M.seq + 1 end
local function safe(fn, ...) local ok, r = pcall(fn, ...); if ok then return r end return nil end
-- ZeD's own files go through ZeD.Compat's storage helpers (punch 314); Lua Console 93 carries this file without
-- GameCompat, so there the old calls
local function compatReader(name)
    local C = ZeD.Compat
    if C and C.fileReader then return C.fileReader(name) end
    return getFileReader(name, false)
end
local function compatWriter(name)
    local C = ZeD.Compat
    if C and C.fileWriter then return C.fileWriter(name) end
    return getFileWriter(name, true, false)
end

-- ---------------------------------------------------------------------------
-- settings (Settings.lua: Messages) and the per-mod pop-up list
-- ---------------------------------------------------------------------------
local function catchOn()
    local S = ZeD.Settings
    if ZeD.Safe and ZeD.Safe.on() then return false end
    return S and S.messagesCatchOn and S.messagesCatchOn() or false
end
local function toastOn()
    local S = ZeD.Settings
    return S and S.messagesToastOn and S.messagesToastOn() or false
end

local function loadPopups()
    M.popups = {}
    local ok, r = pcall(function() return compatReader(FILE) end)
    if not (ok and r) then return end
    pcall(function()
        local l = r:readLine()
        while l do
            local name = l:match("^popup=(.+)$")
            if name then M.popups[name] = true end
            l = r:readLine()
        end
    end)
    pcall(function() r:close() end)
end
-- (Lua here can neither rename nor delete a file, so no swap: all the words are ready before the file is opened, and a
-- failed write costs this list and no more)
local function savePopups()
    local names = {}
    for n in pairs(M.popups or {}) do names[#names + 1] = n end
    table.sort(names)
    local lines = { "ZeD-UI Messages: the mods whose notes still show as pop-ups\n" }
    for _, n in ipairs(names) do lines[#lines + 1] = "popup=" .. n .. "\n" end
    local ok, w = pcall(function() return compatWriter(FILE) end)
    if not (ok and w) then return end
    pcall(function() w:write(table.concat(lines)) end)
    pcall(function() w:close() end)
end
function M.popupsFor(name)
    if not M.popups then loadPopups() end
    return M.popups[name] == true
end
function M.setPopups(name, on)
    if not M.popups then loadPopups() end
    M.popups[name] = on and true or nil
    savePopups()
    bump()
end

-- ---------------------------------------------------------------------------
-- who opened it: the mod folder on the call stack
-- ---------------------------------------------------------------------------
local function norm(p) return ("/" .. tostring(p or "")):gsub("\\", "/"):lower() end
-- (the last "/mods/" of the path: with the game itself in a folder of that name the first one gave every mod the same
-- folder. QA's hunt c52-B2, Dec 22 2026)
local function rootOf(path)
    return norm(path):match("^(.*/mods/[^/]+/)")
end
local roots, zedRoot = nil, nil
local function readRoots()
    roots = {}
    local list = safe(function() return getActivatedMods() end)
    for i = 0, (list and list:size() or 0) - 1 do
        local id = list:get(i)
        local mi = safe(function() return getModInfoByID(id) end)
        local dir = mi and safe(function() return mi:getDir() end)
        local root = dir and rootOf(tostring(dir) .. "/")
        if root then
            local name = safe(function() return mi:getName() end) or tostring(id)
            roots[root] = tostring(name)
            if tostring(id) == "ZeD_UI" then zedRoot = root end
        end
    end
end

-- the name of the other mod whose code is calling, or nil (the game, ZeD)
function M.caller()
    if M.qaSource then return M.qaSource end   -- QA: zedqa_messages.lua names a test source
    if not (getCurrentCoroutine and getCallframeTop and getCoroutineCallframeStack and getFilenameOfCallframe) then return nil end
    if not roots then readRoots() end
    local co = getCurrentCoroutine()
    if not co then return nil end
    local top = getCallframeTop(co) or 0
    for i = top - 1, 0, -1 do
        local cf = getCoroutineCallframeStack(co, i)
        local f = cf and safe(getFilenameOfCallframe, cf)
        local root = f and rootOf(f)
        -- (a folder called mods inside a mod: the ones before it in the path)
        while root and not roots[root] do root = (root:match("^(.*/)mods/[^/]+/$") or ""):match("^(.*/mods/[^/]+/)") end
        if root and root ~= zedRoot then return roots[root] end
    end
    return nil
end

-- ---------------------------------------------------------------------------
-- the store
-- ---------------------------------------------------------------------------
local INVITE_NOTES_MAX = 10      -- invitation notes on the belt
local TICKET_NOTES_MAX = 10      -- "a ticket came in" notes, for staff

local function source(name, kind)
    local s = M.sources[name]
    if not s then
        s = { name = name, kind = kind, items = {} }
        M.sources[name] = s
    end
    M.seq = M.seq + 1
    s.at = M.seq
    return s
end

local startedAt = nil
local function when()
    local gt = getGameTime and getGameTime()
    local t = ""
    if gt then
        local day = math.floor((safe(function() return gt:getWorldAgeHours() end) or 0) / 24) + 1
        local tod = safe(function() return gt:getTimeOfDay() end) or 0
        t = ZeD.tr("UI_ZeD_Msg_When", day, string.format("%d:%02d", math.floor(tod), math.floor((tod % 1) * 60)))
    end
    if startedAt and now() - startedAt < 60000 then t = t .. " | " .. ZeD.tr("UI_ZeD_Msg_AtStart") end
    return t
end

-- pn: the player the notice is for (its balloon comes out of that player's note; nil: player one)
-- force: shown whatever ZeD setup's notices setting says (a controller plugged in or unplugged: they replace
-- windows the game always showed)
-- opts (optional, for a notice that does something): ms = how long it stays, run = what a click on it does (it then
-- goes), dismiss = what a right-click on it does (it goes), long = room for a longer text, bare = the text without the
-- source's name before it
local function toast(kind, head, name, text, pn, force, opts)
    if not force and not toastOn() then return end
    opts = opts or {}
    local t = { kind = kind, head = head, source = name, text = text, untilMs = now() + (opts.ms or TOAST_MS), pn = pn,
        run = opts.run, dismiss = opts.dismiss, long = opts.long, bare = opts.bare }
    for i = #M.toasts, 1, -1 do
        local o = M.toasts[i]
        if o.source == name and o.head == head and o.pn == pn then table.remove(M.toasts, i) end
    end
    M.toasts[#M.toasts + 1] = t
    while #M.toasts > 3 do table.remove(M.toasts, 1) end
    return t
end

function M.add(name, kind, item)
    local s = source(name, kind == "err" and "err" or "mods")
    item.read = false
    item.when = item.when or when()
    table.insert(s.items, 1, item)
    bump()
    return item
end

function M.unread()
    local n, err = 0, false
    for _, s in pairs(M.sources) do
        -- (the notes over your head are kept already read, a hundred of them: never walked here. The notice asks this
        -- several times a frame. Dec 22 2026)
        if s.kind ~= "halo" then
            for _, it in ipairs(s.items) do
                if not it.read then n = n + 1; if s.kind == "err" or it.k == "err" then err = true end end
            end
        end
    end
    return n, err
end
function M.count()
    local n = 0
    for _, s in pairs(M.sources) do n = n + #s.items end
    return n
end
-- the sources, mods first (newest first), then errors (newest first), then the notes over your head
function M.list()
    local mods, errs, halos = {}, {}, {}
    for _, s in pairs(M.sources) do
        if #s.items > 0 then
            if s.kind == "err" then errs[#errs + 1] = s
            elseif s.kind == "halo" then halos[#halos + 1] = s
            else mods[#mods + 1] = s end
        end
    end
    local by = function(a, b) return (a.at or 0) > (b.at or 0) end
    table.sort(mods, by); table.sort(errs, by)
    return mods, errs, halos
end

-- ---------------------------------------------------------------------------
-- tickets: a note when an admin answers. One item per ticket: a fresh answer on it
-- marks it unread again, and the list the server repeats at each hello (who is nil) adds nothing to it. Only an answer
-- makes a note; status changes appear in the ticket list.
-- ---------------------------------------------------------------------------
function M.ticket(id, who)
    local name = getText("UI_userpanel_tickets")
    local text = who and ZeD.tr("UI_ZeD_Tk_NoteAnswered", id, who) or ZeD.tr("UI_ZeD_Tk_NoteAway", id)
    local s = M.sources[name]
    for _, it in ipairs(s and s.items or {}) do
        if it.k == "ticket" and it.id == id then
            if not who then return it end
            it.text, it.read = text, false
            it.when = when()
            toast("warn", ZeD.tr("UI_ZeD_Tk_ToastHead"), name, text)
            bump()
            return it
        end
    end
    local it = M.add(name, "mods", { k = "ticket", id = id, text = text })
    toast("warn", ZeD.tr("UI_ZeD_Tk_ToastHead"), name, text)
    return it
end

-- a word from the admin tools. bans: it is about a ban, and its Open goes to the Bans card
function M.adminNote(text, bans)
    local name = ZeD.tr("UI_ZeD_Adm_NoteHead")
    local it = M.add(name, "mods", { k = "adminnote", text = text, bans = bans })
    toast("warn", name, name, text)
    return it
end

-- a notice of ZeD's own (every ZeD notice comes out of Messages): filed under head,
-- with the toast out of the belt's Messages note
--- opts (optional): key = this notice again is the same line (a repeat toasts the line it has, adds none), run = what
--- a click on the balloon and the line's Open button do, dismiss = what a right-click on the balloon does, ms = how
--- long the balloon stays, long = a long text (the balloon gets more lines), pn = the player whose belt it comes from,
--- force = the balloon shows whatever ZeD setup's notices setting says (QA K1-15).
--- The survival guide's bubble uses all of them (ZeD_GuideBubble.lua).
--- For another mod's pop-up (ModSupport/LifestyleHobbies.lua): rich = the line's words as the mod's rich text (the
--- balloon keeps text, plain), acts = the line's own buttons, each { label, run(line), primary, keep (the line stays
--- open after), shown(line) (false: not shown now) }; pic = a Texture drawn at the line's left (the note's picture).
function M.notice(head, text, opts)
    opts = opts or {}
    local it = nil
    if opts.key then
        local s = M.sources[head]
        for _, x in ipairs(s and s.items or {}) do
            if x.k == "notice" and x.key == opts.key then it = x; break end
        end
    end
    if not it then it = M.add(head, "mods", { k = "notice", text = opts.rich or text, rich = opts.rich ~= nil, key = opts.key,
        run = opts.run, acts = opts.acts, pic = opts.pic }) end
    local t = toast("warn", head, head, text, opts.pn, opts.force == true, { ms = opts.ms, run = opts.run, dismiss = opts.dismiss, long = opts.long, bare = opts.run ~= nil })
    return it, t
end

--- Takes a balloon off the screen (clicked or dismissed); the line in Messages stays.
function M.dropToast(t)
    for i = #M.toasts, 1, -1 do
        if M.toasts[i] == t then table.remove(M.toasts, i) end
    end
end

-- notes any player can cause: the oldest of this kind goes past its cap, and only that kind
local function capKind(name, k, max)
    local items = M.sources[name].items
    local n = 0
    for _, x in ipairs(items) do
        if x.k == k then n = n + 1 end
    end
    for i = #items, 1, -1 do
        if n <= max then break end
        if items[i].k == k then
            table.remove(items, i)
            n = n - 1
        end
    end
end

-- in place of the game's two invitation modals (ZeD_Claims.lua): the invitation itself waits in the Server tab
function M.invite(text)
    local name = ZeD.tr("UI_ZeD_Char_TabServer")
    local it = M.add(name, "mods", { k = "invite", text = text })
    capKind(name, "invite", INVITE_NOTES_MAX)
    toast("warn", ZeD.tr("UI_ZeD_Cl_ToastHead"), name, text)
    return it
end

-- controllers (Overrides/Controllers.lua): a controller plugged
-- in, with the game's join choices as its buttons, or a player's controller unplugged. One note per controller or
-- player (id): the newest replaces the one before it; never more than PAD_NOTES_MAX. buttons: { label, run } each,
-- pressed on the note's card (ZeD_MessagesWindow); run returns true when it did what it says.
local PAD_NOTES_MAX = 8
function M.pad(id, head, text, buttons, pn)
    local name = ZeD.tr("UI_ZeD_Pad_Source")
    local s = M.sources[name]
    if s then
        for i = #s.items, 1, -1 do
            if s.items[i].k == "pad" and s.items[i].pad == id then table.remove(s.items, i) end
        end
    end
    local it = M.add(name, "mods", { k = "pad", pad = id, head = head, text = text, padButtons = buttons })
    capKind(name, "pad", PAD_NOTES_MAX)
    toast("warn", head, name, text, pn, true)
    return it
end

-- for staff, in place of the game's modal: a ticket came in
function M.ticketNew()
    local name = getText("UI_userpanel_tickets")
    local text = ZeD.tr("UI_ZeD_Tk_NoteNew")
    local it = M.add(name, "mods", { k = "ticketnew", text = text })
    capKind(name, "ticketnew", TICKET_NOTES_MAX)
    toast("warn", ZeD.tr("UI_ZeD_Tk_ToastHead"), name, text)
    return it
end

-- the game's admin pop-up (ISAdminMessage) as a note: plain words, and the place
-- it names (tp = { x, y, z }) for the card's Teleport, where the game's pop-up asked "Teleport?"
local ADMIN_MSG_MAX = 30
function M.adminMsg(text, tp)
    local name = ZeD.tr("UI_ZeD_Adm_NoteHead")
    local it = M.add(name, "mods", { k = "adminmsg", text = text, tp = tp })
    capKind(name, "adminmsg", ADMIN_MSG_MAX)
    toast("warn", name, name, text)
    return it
end

-- the server's own word ("saving"), under its own Server heading, an info bubble. One entry per id,
-- updated in place each time (a save every hour must not pile up notes)
function M.serverNote(id, text)
    local name = ZeD.tr("UI_ZeD_Srv_Server")
    local s = M.sources[name]
    for _, it in ipairs(s and s.items or {}) do
        if it.k == "server" and it.id == id then
            it.text, it.read, it.when = text, false, when()
            M.seq = M.seq + 1
            s.at = M.seq
            toast("info", name, name, text)
            bump()
            return it
        end
    end
    local it = M.add(name, "mods", { k = "server", id = id, text = text })
    toast("info", name, name, text)
    return it
end

-- ---------------------------------------------------------------------------
-- the notes over your head (a running log, so a note you missed can be read later;
-- ZeD_HaloText.lua). One source, newest first, already read (they never raise the unread count or a toast), the
-- oldest dropped past HALO_KEEP. The same line again on top counts up instead of adding a card. An XP line adds to
-- the one on top for the same skill (sum = true, with amount and its key).
-- ---------------------------------------------------------------------------
local HALO_KEEP = 100
function M.halo(text, tone, sum)
    text = tostring(text or "")
    if text == "" then return end
    local name = ZeD.tr("UI_ZeD_Msg_OverHead")
    local s = M.sources[name]
    if not s then
        s = { name = name, kind = "halo", items = {} }
        M.sources[name] = s
    end
    local top = s.items[1]
    if sum and top and top.sumKey == sum.key then
        top.amount = (top.amount or 0) + (sum.amount or 0)
        top.text = ZeD.tr("UI_ZeD_Halo_XP", sum.label, string.format("%.1f", top.amount))
        top.when = when()
        bump()
        return top
    end
    if (not sum) and top and top.text == text and top.tone == tone and not top.sumKey then
        top.n = (top.n or 1) + 1
        top.when = when()
        bump()
        return top
    end
    local it = { k = "halo", text = text, tone = tone, read = true, when = when() }
    if sum then it.sumKey, it.amount = sum.key, sum.amount or 0 end
    table.insert(s.items, 1, it)
    while #s.items > HALO_KEEP do table.remove(s.items) end
    M.seq = M.seq + 1
    s.at = M.seq
    bump()
    return it
end
function M.markRead(name)
    local s = M.sources[name]
    if not s then return end
    for _, it in ipairs(s.items) do it.read = true end
    bump()
end
function M.markAllRead()
    for _, s in pairs(M.sources) do for _, it in ipairs(s.items) do it.read = true end end
    bump()
end
function M.clear(name)
    local s = M.sources[name]
    if not s then return end
    -- a caught note nobody answered is answered OK as it leaves (the mod's callback runs once)
    for _, it in ipairs(s.items) do if it.prompt and not it.done then M.press(it, 1) end end
    M.sources[name] = nil
    bump()
end

-- ---------------------------------------------------------------------------
-- notes and questions (ZeD_Prompt calls these)
-- ---------------------------------------------------------------------------
local function promptText(p)
    return tostring(p.text or (p.chatText and p.chatText.text) or "")
end

-- would a note from this mod be kept now? (in game, the setting on, not one of its pop-up mods)
function M.wouldKeep(name)
    if not name or not getPlayer() or not catchOn() then return false end
    return not M.popupsFor(name)
end

-- a prompt about to show: catch it? (notes from another mod, in game, the setting on)
function M.wantsNote(p)
    if not p or not p._zedSource then return false end
    if not (p.kind == "note" or (p.kind == "rich" and not p.yesno)) then return false end
    return M.wouldKeep(p._zedSource)
end

local speedWatch = nil
local lastSpeed = 1   -- the game's speed when it last ran (frame() keeps it)
function M.catchNote(p)
    local name = p._zedSource
    local buttons = {}
    for _, b in ipairs(p:answers() or {}) do if b then buttons[#buttons + 1] = b end end
    M.add(name, "mods", { k = "note", prompt = p, rich = p.kind == "rich", text = promptText(p), buttons = buttons })
    toast("warn", ZeD.tr("UI_ZeD_Msg_ToastMod"), name, ZeD.tr("UI_ZeD_Msg_ToastNote"))
    -- a mod that pauses the game to show its note (Horse Mod does, right after addToUIManager):
    -- the note is kept, so the game runs on. Every kept note watches again (with several
    -- notes at game start, a later one's mod pauses after the first pause was undone)
    -- (only when the game is running at the catch, or a watch is already waiting: a game the player had paused is
    -- left paused) (beast W43)
    local running = false
    pcall(function() running = (getGameSpeed() or 0) > 0 end)
    if running or speedWatch then speedWatch = { speed = lastSpeed, frames = 3 } end
    print("[ZeD] Messages: a note from " .. tostring(name) .. " kept in Messages")
end

-- an answered question from another mod: a copy, with its answer
function M.answered(p, button)
    if not (p and p._zedSource) or p._zedCaught then return end
    if p.kind == "note" or (p.kind == "rich" and not p.yesno) then return end
    if not getPlayer() then return end
    local it = M.add(p._zedSource, "mods", { k = "ask", text = promptText(p), rich = p.kind == "rich", answer = tostring(button and button.title or "") })
    it.read = true   -- (answered on screen: nothing new to read)
end

-- press a caught note's button (the Messages window): the prompt's own button, the mod's callback
function M.press(item, i)
    if not item or item.done or not item.prompt then return end
    local b = item.buttons and item.buttons[i or 1]
    if not b then return end
    item.done = true
    item.answer = tostring(b.title or "")
    local ok, err = pcall(function() item.prompt:press(b) end)
    if not ok then print("[ZeD] Messages: " .. tostring(err)) end
    bump()
end

-- ---------------------------------------------------------------------------
-- errors: the game's own list, filed by the mod named in each
-- ---------------------------------------------------------------------------
local errSeen = 0          -- the game's entry count when last read (KahluaThread.errorCount: one per entry added)
local lastErr = nil
local pending = nil        -- the next error's head and Lua stack, read before its exception entry (see readErrors)
-- one error is several entries in the game's list (a separator, the dump's head, the
-- exception "java.lang.RuntimeException: ...", its stack dumps): the exception counts and
-- opens a record, the others are added to the record before them
-- ---------------------------------------------------------------------------
-- WHERE AN ERROR COMES FROM (punch list 170): the file and line the game names, so a
-- mod's errors make one card per place, not one per error. The game writes a Lua frame
-- two ways: "Lua((MOD:Bandits Week One)).generateSchedule(BWOScheduler.lua:42)" (42.22;
-- the game's own: "Lua(Vanilla).fn(file.lua:12)") and, in older logs,
-- "function: generateSchedule -- file: BWOScheduler.lua line # 42 | MOD: Bandits Week One".
-- ---------------------------------------------------------------------------
-- every Lua frame in the text, top of the stack first: { mod (nil: the game's), fn, file, line }
function M.frames(s)
    local out = {}
    for l in (tostring(s or "") .. "\n"):gmatch("([^\n]*)\n") do
        local a = string.find(l, "Lua((MOD:", 1, true)
        local fr = nil
        if a then
            -- (up to the "))." that closes the name: a name may hold a bracket, "Ladders!? (v0.0.13)")
            local b = string.find(l, ")).", a + 9, true)
            if b then
                local fn, file, line = string.sub(l, b + 3):match("^([^%(]*)%(([^%(%):]+):(%d+)%)")
                if file then fr = { mod = string.sub(l, a + 9, b - 1), fn = fn, file = file, line = tonumber(line) } end
            end
        elseif string.find(l, "Lua(Vanilla).", 1, true) then
            local fn, file, line = l:match("Lua%(Vanilla%)%.([^%(]*)%(([^%(%):]+):(%d+)%)")
            if file then fr = { fn = fn, file = file, line = tonumber(line) } end
        else
            local fn, file, line, rest = l:match("function:%s*(%S+)%s+%-%-%s+file:%s*(%S+)%s+line #%s*(%d+)%s*|%s*(.-)%.?%s*$")
            if file then fr = { fn = fn, file = file, line = tonumber(line), mod = rest:match("^MOD:%s*(.-)$") } end
        end
        -- (the game prints the stack more than once per error: each frame once)
        if fr then
            local dup = false
            for _, o in ipairs(out) do if o.file == fr.file and o.line == fr.line and o.fn == fr.fn then dup = true end end
            if not dup then out[#out + 1] = fr end
        end
    end
    return out
end

-- the game's message, without the Java class in front ("attempted index: x of non-table: null")
function M.messageOf(s)
    local first = tostring(s or ""):match("([^\n]*Exception[^\n]*)") or tostring(s or ""):match("([^\n]+)") or ""
    first = first:gsub("^%s+", "")
    local msg = first:match("Exception:%s*(.-)%s*$") or first
    -- ("... at KahluaUtil.fail(KahluaUtil.java:100)." trails the 42.22 text)
    msg = msg:gsub("%s+at%s+[%w%.]+%([%w%.]+:%d+%)%.?$", "")
    return msg:sub(1, 300)
end

--- The place an error comes from for the source it is filed under: the first frame of that
--- mod (the top frame can be the game's code it called), else the top frame. Its caller is the
--- frame after it. nil when the text names no Lua frame.
function M.placeOf(s, name)
    local frames = M.frames(s)
    local at = nil
    for i, f in ipairs(frames) do if name and f.mod == name then at = i; break end end
    at = at or (frames[1] and 1)
    if not at then return nil end
    local p = frames[at]
    return { file = p.file, line = p.line, fn = p.fn, caller = frames[at + 1], msg = M.messageOf(s) }
end

--- The message in plain words, only for kinds whose wording is certain (nil for the rest).
function M.plainWords(msg)
    msg = tostring(msg or "")
    local what = msg:match("attempted index:%s*(.-)%s+of non%-table")
    if what then return ZeD.tr("UI_ZeD_Msg_PlainIndex", what) end
    if msg:find("tried to call nil", 1, true) then return ZeD.tr("UI_ZeD_Msg_PlainCallNil") end
    return nil
end

-- The places, kept for the Mods screen at the main menu (ZeD_ModFiles.lua reads them):
-- Zomboid/Lua/ZeD_error_places.txt, a place a line, tab-separated. Written in the game
-- only, at most every two seconds while something changed; a new game starts it empty.
local PLACES_FILE = "ZeD_error_places.txt"
local placesDirty = false
local function clean(s) return (tostring(s or ""):gsub("[\t\r\n]", " ")) end
function M.savePlaces()
    placesDirty = false
    local w = safe(function() return compatWriter(PLACES_FILE) end)
    if not w then return end
    pcall(function()
        for name, src in pairs(M.sources) do
            local it = M.errItem(src)
            for _, p in ipairs(it and it.placeOrder or {}) do
                w:write("place\t" .. clean(name) .. "\t" .. clean(p.file) .. "\t" .. tostring(p.line or "") .. "\t" .. clean(p.fn) .. "\t" .. tostring(p.count) .. "\t" .. clean(p.msg) .. "\n")
            end
        end
    end)
    pcall(function() w:close() end)
end

-- file one error under its place in the source's item (newest place first)
local function filePlace(item, name, s)
    local pl = M.placeOf(s, name)
    if not pl then return end
    item.places = item.places or {}
    item.placeOrder = item.placeOrder or {}
    local key = tostring(pl.file) .. ":" .. tostring(pl.line)
    local p = item.places[key]
    if not p then
        p = pl
        p.count, p.first = 0, when()
        item.places[key] = p
    else
        for i, o in ipairs(item.placeOrder) do if o == p then table.remove(item.placeOrder, i); break end end
    end
    table.insert(item.placeOrder, 1, p)
    p.count = p.count + 1
    p.last = when()
    p.text = s
    placesDirty = true
end

-- A source's error card: found by its mark, not its place. A note or an answered question of the same mod stands above it,
-- or was there before it (QA's hunt c36-B2, Dec 22 2026: the newest item was taken for the card; its count is nil there,
-- and the reader threw on every frame until safe mode).
local function errItem(src)
    for _, it in ipairs(src and src.items or {}) do if it.k == "err" then return it end end
    return nil
end
M.errItem = errItem

local function fileError(s)
    -- (up to the closing "))": a mod name may hold a bracket of its own, "Ladders!? (v0.0.13)")
    local name = s:match("%(%(MOD:(.-%)*)%)%)") or ZeD.tr("UI_ZeD_Msg_TheGame")
    local item = errItem(M.sources[name])
    if not item then
        item = M.add(name, "err", { k = "err", count = 0, firsts = {}, texts = {} })
        toast("crit", ZeD.tr("UI_ZeD_Msg_ToastError"), name, "")
    end
    lastErr = item
    item.count = item.count + 1
    item.read = false
    local first = s:match("([^\n]*Exception[^\n]*)") or s:match("([^\n]+)") or s
    first = first:gsub("^%s+", ""):sub(1, 200)
    local known = false
    for _, f in ipairs(item.firsts) do if f == first then known = true; break end end
    if not known and #item.firsts < 5 then item.firsts[#item.firsts + 1] = first end
    item.texts[#item.texts + 1] = s
    item.whens = item.whens or {}
    item.whens[#item.texts] = when()   -- (each kept error's own time, for its card and its copy)
    if #item.texts > KEEP_ERRORS then table.remove(item.texts, 1); table.remove(item.whens, 1) end
    filePlace(item, name, s)
    local words = (item.count == 1) and "UI_ZeD_Msg_ToastErrorsOne" or "UI_ZeD_Msg_ToastErrors"
    for _, t in ipairs(M.toasts) do if t.source == name and t.kind == "crit" then t.text = ZeD.tr(words, item.count) end end
    bump()
end

-- The game keeps its last 40 entries (KahluaThread.m_errors_list: at 40 it drops the oldest as it
-- adds one) and counts every entry it adds, so the new entries are the count's rise, read from the
-- list's end (the list's own size was used before, and once it was full no new error was filed).
function M.readErrors()
    if not (getLuaDebuggerErrorCount and getLuaDebuggerErrors) then return end
    local n = safe(getLuaDebuggerErrorCount) or 0
    if n == errSeen then return end
    local new = n - errSeen
    errSeen = n
    local list = safe(getLuaDebuggerErrors)
    local size = list and list:size() or 0
    local from = (new > 0) and math.max(0, size - new) or size
    for i = from, size - 1 do
        local s = tostring(list:get(i) or "")
        if M.qaLog then print("[ZeD] Messages: error entry " .. tostring(i) .. ": " .. string.sub(string.gsub(s, "\n", " / "), 1, 160)) end
        -- One error is written as: a separator line with the message ("------..." then "attempted index: ..."),
        -- then "dumping Lua stack trace" with the Lua stack, then the exception entry, then (in -debug) the Java
        -- stack. The separator opens the next error, so its head and stack wait in `pending` and go in front of that
        -- error's exception; only what follows an exception belongs to it (appending the separator
        -- to the error before it gave that older error's copy the next one's head).
        if string.find(s, "Exception", 1, true) then
            -- (`pending` is let go before the filing: if that ever throws, the next read does not start with the same text,
            -- QA's hunt c36-B2)
            local p = pending
            pending = nil
            fileError(p and (p .. "\n" .. s) or s)
        elseif string.find(s, "^%s*%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-") then
            -- (QA EB 12g, Nov 22 2026: a repeat of the same error came in with no exception entry of its own and
            -- was lost here when the next separator replaced it; a head still waiting is an error of its own)
            local p = pending
            pending = s
            if p then fileError(p) end
        elseif pending then
            pending = pending .. "\n" .. s
        elseif lastErr and #lastErr.texts > 0 then
            local t = lastErr.texts
            t[#t] = t[#t] .. "\n" .. s
        end
    end
    -- (QA EB 12g) one error's entries are all written before the frame reads them, so a head with no exception
    -- after it at the end of a read is a whole error (a repeat the game logged without its exception entry)
    if pending then
        local p = pending
        pending = nil
        fileError(p)
    end
end

-- ---------------------------------------------------------------------------
-- BUG REPORTS: one copy holds the whole story — no digging through files or the console. Every copied
-- report starts with the same header, so a paste into a Workshop thread or a paste site says what ran:
-- ZeD-GUI's version, the game's build, then the mods that are on, one per line.
-- ---------------------------------------------------------------------------
function M.reportHeader()
    local zv = safe(function() local mi = getModInfoByID("ZeD_UI"); return mi and mi:getModVersion() end)
    local gv = safe(function() return tostring(getCore():getVersion()) end)
    local out = { "ZeD-GUI " .. tostring(zv or "?") .. " | Project Zomboid " .. tostring(gv or "?") }
    local mods = safe(getActivatedMods)
    local n = mods and mods:size() or 0
    out[#out + 1] = "Mods on (" .. n .. "):"
    for i = 0, n - 1 do
        local id = tostring(mods:get(i))
        local mi = safe(getModInfoByID, id)
        local nm = mi and safe(function() return mi:getName() end)
        local ver = mi and safe(function() return mi:getModVersion() end)
        out[#out + 1] = "  " .. ((nm and nm ~= id) and (nm .. " (" .. id .. ")") or id) .. ((ver and ver ~= "") and (" " .. ver) or "")
    end
    out[#out + 1] = ""
    return table.concat(out, "\n")
end

-- ---------------------------------------------------------------------------
-- NO ACCOUNT NAME IN A REPORT. An error's text carries file paths, and a Windows path names the account
-- (C:\Users\<name>\...). Every copied report goes through M.scrub: the Zomboid folder (getMyDocumentFolder, either
-- slash) becomes ~/Zomboid first, so its longer path wins, then any Windows user folder becomes ~\ or ~/, and the
-- report ends with a line saying so. The game's own files (console.txt) still hold the name.
-- ---------------------------------------------------------------------------
M.SCRUB_NOTE = "Your user name is taken out of this report. Files like console.txt still have it: look them over before you post them."

-- every copy of what in s, ASCII case ignored, swapped for with (a plain find: a path's dots and dashes are no pattern)
local function swapAll(s, what, with)
    if not what or what == "" then return s end
    local hay, needle = string.lower(s), string.lower(what)
    -- (a string.lower that changed a length would put the places out of step: then the case must match)
    if #hay ~= #s or #needle ~= #what then hay, needle = s, what end
    local out, i = {}, 1
    while true do
        local a, b = string.find(hay, needle, i, true)
        if not a then break end
        out[#out + 1] = string.sub(s, i, a - 1)
        out[#out + 1] = with
        i = b + 1
    end
    if i == 1 then return s end
    out[#out + 1] = string.sub(s, i)
    return table.concat(out)
end

-- a user folder written as C:\Users\<name> or C:/Users/<name>, any case, then its slash: ~ and that slash. (A name
-- holds no colon, so a match never runs on into the next path on the line.)
local USER_DIR = "%a:[/\\][Uu][Ss][Ee][Rr][Ss][/\\][^/\\:\r\n\"']+([/\\])"

--- The report text with the account name taken out (the folders above), and the line saying so as its last line.
function M.scrub(text)
    local s = tostring(text or "")
    local doc = safe(function() return tostring(getMyDocumentFolder() or "") end) or ""
    if doc ~= "" then
        local fwd = string.gsub(doc, "\\", "/")
        local back = string.gsub(doc, "/", "\\")
        s = swapAll(s, back, "~/Zomboid")
        s = swapAll(s, fwd, "~/Zomboid")
    end
    s = string.gsub(s, USER_DIR, function(sep) return "~" .. sep end)
    -- (this account's own folder with no slash after it: found from the Zomboid folder, never typed in)
    local home = string.match(doc, "^%a:[/\\][Uu][Ss][Ee][Rr][Ss][/\\][^/\\]+")
    if home then
        s = swapAll(s, (string.gsub(home, "/", "\\")), "~")
        s = swapAll(s, (string.gsub(home, "\\", "/")), "~")
    end
    if string.sub(s, -1) ~= "\n" then s = s .. "\n" end
    return s .. M.SCRUB_NOTE
end

-- one source's errors, every kept one in full ("errors" is how many came; the newest 12 are kept)
local function sourceBlock(name, it)
    local out = { name .. ": " .. it.count .. " errors, the newest " .. #it.texts .. " in full", "" }
    for i, t in ipairs(it.texts) do
        out[#out + 1] = "--- " .. tostring((it.whens and it.whens[i]) or "") .. " ---"
        out[#out + 1] = t
        out[#out + 1] = ""
    end
    return table.concat(out, "\n")
end

-- the bug report text for an error source: the header, then its kept errors in full
function M.report(name)
    local it = errItem(M.sources[name])
    if not it then return "" end
    return M.scrub(M.reportHeader() .. "\n" .. sourceBlock(name, it))
end

-- one kept error of a source (i: its place in the kept list), with the header
function M.reportOne(name, i)
    local it = errItem(M.sources[name])
    local t = it and it.texts[i]
    if not t then return "" end
    return M.scrub(M.reportHeader() .. "\n" .. name .. ": " .. tostring((it.whens and it.whens[i]) or "") .. "\n" .. t .. "\n")
end

-- one place's report (the error card's Copy): the header, the place with its count and times, its newest error in full
function M.reportPlace(name, p)
    if not (p and p.text) then return "" end
    local head = name .. ": " .. tostring(p.file) .. ", line " .. tostring(p.line) .. (p.fn and p.fn ~= "" and (", in " .. p.fn) or "")
        .. " | " .. tostring(p.count) .. "x | " .. tostring(p.first or "") .. " - " .. tostring(p.last or "")
    return M.scrub(M.reportHeader() .. "\n" .. head .. "\n" .. p.text .. "\n")
end

--- Open in Mods (an error card): the Mods screen opens at this file next time it opens (at the
--- main menu: a mod's files can only change before a save loads), and the pause window shows the
--- mods now. ZeD_ModFiles keeps the target in a file, so it lasts through the trip to the menu.
function M.openInMods(name, p)
    require "ZeD/ZeD_ModFiles"
    local F = ZeD.ModFiles
    if not (F and p) then return false end
    F.setJump(name, p.file)
    local MM = ZeD.MainMenu
    if MM and MM.openPauseMods then pcall(MM.openPauseMods, name, p.file) end
    return true
end

-- every error source's report in one text, and how many errors it holds
function M.reportAll()
    local names = {}
    for name, s in pairs(M.sources) do
        if errItem(s) then names[#names + 1] = name end
    end
    table.sort(names)
    local parts, n = { M.reportHeader() }, 0
    for _, name in ipairs(names) do
        local it = errItem(M.sources[name])
        n = n + it.count
        parts[#parts + 1] = sourceBlock(name, it)
    end
    if n == 0 then parts[#parts + 1] = "No errors were caught this session." end
    return M.scrub(table.concat(parts, "\n")), n
end

-- The ZeD wheel's Bug report: every error, with the header, onto the clipboard, then a note saying so
function M.copyBugReport(pn)
    local text, n = M.reportAll()
    local ok = pcall(function() Clipboard.setClipboard(text) end)
    local msg
    if not ok then msg = ZeD.tr("UI_ZeD_Msg_BugReportFailed")
    elseif n == 0 then msg = ZeD.tr("UI_ZeD_Msg_BugReportNone")
    else msg = ZeD.tr(n == 1 and "UI_ZeD_Msg_BugReportCopiedOne" or "UI_ZeD_Msg_BugReportCopied", n) end
    print("[ZeD] Bug report: " .. tostring(n) .. " errors copied to the clipboard (" .. tostring(ok) .. ")")
    local modal = ISModalDialog:new(0, 0, 380, 160, msg, false, nil, nil, pn)
    modal:initialise()
    modal:addToUIManager()
    if pn and JoypadState and JoypadState.players[pn + 1] then setJoypadFocus(pn, modal) end
    return n
end

-- ---------------------------------------------------------------------------
-- the clock: errors every two seconds, toasts expire, a paused game runs on
-- (on the drawn frame: the game's tick stops while it is paused)
-- ---------------------------------------------------------------------------
local nextErr = 0
local function frame()
    local t = now()
    -- (QA EB 12g, Nov 22 2026) the errors are read as soon as the game's count moves (one number a frame), so a repeat
    -- late in the error marker's hold stretches it before the fall starts; the places file keeps the two-second clock
    local moved = getLuaDebuggerErrorCount and (safe(getLuaDebuggerErrorCount) or errSeen) ~= errSeen
    if moved then
        local okE, errE = pcall(M.readErrors)
        if not okE then ZeD.logOnce("messages: reading the errors", errE) end
    end
    if t >= nextErr then
        nextErr = t + 2000
        local okE, errE = pcall(M.readErrors)
        if not okE then ZeD.logOnce("messages: reading the errors", errE) end
        -- (the places for the Mods screen: in a game only, so the menu never empties the last game's)
        if placesDirty and getPlayer and getPlayer() then pcall(M.savePlaces) end
    end
    for i = #M.toasts, 1, -1 do if M.toasts[i].untilMs <= t then table.remove(M.toasts, i) end end
    local spNow = safe(function() return getGameSpeed() end)
    if spNow and spNow > 0 then lastSpeed = spNow end
    if speedWatch then
        speedWatch.frames = speedWatch.frames - 1
        if speedWatch.frames <= 0 then
            local sp = safe(function() return getGameSpeed() end)
            local menu = MainScreen and MainScreen.instance and MainScreen.instance:isVisible()
            if sp == 0 and not menu then
                pcall(function() setGameSpeed(speedWatch.speed) end)
                print("[ZeD] Messages: a mod paused the game for its note; the note is in Messages, the game runs on")
            end
            speedWatch = nil
        end
    end
end

Events.OnGameStart.Add(function()
    startedAt = now()
    roots = nil
    -- (errors from before the game started are left to the game's own log)
    errSeen = safe(getLuaDebuggerErrorCount) or 0
    pcall(M.savePlaces)   -- (a new game: the last game's places go)
end)
Events.OnRenderTick.Add(frame)

-- open the window (the belt's note, a toast, the ZeD wheel)
function M.open(name)
    if ZeD.MessagesWindow and ZeD.MessagesWindow.open then ZeD.MessagesWindow.open(0, name) end
end
