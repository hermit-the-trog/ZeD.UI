-- ZeD-UI/42/media/lua/client/ZeD/ZeD_MainMenuJoin.lua
-- ============================================================================
-- JOIN A SERVER + CONNECTING ON THE MONITOR. Client; two organisms (windows
-- on the desk: the "join" view, and "connect" mirroring vanilla's screen).
--
-- JOIN: a ZeD window over vanilla's MultiplayerUI, which stays built and
-- hidden as the engine: its saved servers and accounts (accountList), the
-- public list (Steam's or the master list, sorted and filtered by Java), the
-- selected server and its Steam details, the refresh timer. Vanilla's pop-up
-- forms and prompts become parts of the window:
--   left    SAVED / PUBLIC tabs. SAVED: each server, its accounts under it,
--           Add Account..., then Add Server... PUBLIC: Find, the "show" filters,
--           Name / Players / Ping column heads, the servers.
--   right   the chosen server: name, the facts (address, port, players, ping,
--           map, version, password, whitelist, last wipe), its description
--           and mods.
--   forms   adding or editing a server or an account replaces the list (the
--           facts stay beside it); the reason a field will not do shows under
--           it with a red status square.
--   band    per row: Back | Add server..., Edit, Remove, Add account... |
--           Connect; Public: Refresh (with vanilla's wait), Save / Forget |
--           Connect. Deleting asks in the band; an account without a saved
--           password, and a locked server, ask for the password in the band.
--
-- CONNECTING: vanilla's ConnectToServer only follows the connection while it
-- is visible, so it stays shown but off the screen and this window mirrors it
-- (server, account, its status line, the reminder, ABORT / BACK).
-- ============================================================================

require "ZeD/ZeD_MainMenu"
require "ZeD/ZeD_MainMenuSaves"
require "OptionScreens/MultiplayerUI"
require "OptionScreens/ConnectToServer"

local MM = ZeD.MainMenu
local U  = MM.U
local UI = MM.ui

-- the list's share of the body's width; the rest in design units
local LIST_SHARE = 0.56
local TABS_H, FIND_H, FILTER_H, COLS_H, ROW_H, SUB_H = 30, 34, 30, 20, 46, 42
local KV_LABEL_W, KV_ROW_H = 96, 20
local NOTE_H = 20

-- (a clock in ms over a step: which of m steps it is on, 0 .. m-1. Not `math.floor(t / ms) % m`: the game's Lua gets
-- % wrong once the left side passes 2^31, and a clock in ms divided by a few hundred is far past it)
local function clockStep(t, ms, m)
    local n = math.floor(t / ms)
    return n - math.floor(n / m) * m
end

local function ms() return MainScreen and MainScreen.instance end
local function mp() local m = ms(); return m and m.multiplayer end
local function cts() local m = ms(); return m and m.connectToServer end

local function s(v) if v == nil then return "" end; return tostring(v) end
-- how long an account was played, in words as "3 hours ago" is: beside the date and time it was last on, 12:40 would read
-- as a time of day. Minutes up to two hours, then whole hours
local function playedLine(min)
    if min == nil then return ZeD.tr("UI_ZeD_Join_NotPlayed") end
    if min == 1 then return ZeD.tr("UI_ZeD_Join_MinPlayed1") end
    if min < 120 then return ZeD.tr("UI_ZeD_Join_MinPlayed", min) end
    return ZeD.tr("UI_ZeD_Join_HoursPlayed", math.floor(min / 60))
end
-- a public row's description, mods and last wipe, asked for. The game empties the words first and fills them only for the
-- row still picked when the answer comes: moving on, each row passed lost Modded and its description. (QA's menu1-1)
local function askDetails(m, sv)
    local mods, desc = s(sv:getMods()), s(sv:getDescription())
    pcall(m.onSelectInternetServer, m, sv)
    if s(sv:getMods()) == "" then sv:setMods(mods) end
    if s(sv:getDescription()) == "" then sv:setDescription(desc) end
end
-- the game's own screen keeps the public list as it draws, and it never draws under ZeD (Dec 22 2026: the list, read on
-- a thread, came in only at the next Refresh, and a list sorted by ping kept its first order). One pcall a frame.
local function upkeep(m)
    if m.updatePublicServers then m:updatePublicServers() end
    m:updateListSort()
    if m.updatePingSort then m:updatePingSort() end
end
-- does a table hold anything (Kahlua has no next())
local function any(t) for _ in pairs(t or {}) do return true end; return false end
local function keyOf(server) return server and (s(server:getIp()) .. ":" .. s(server:getPort())) or "" end

-- the vanilla "show" filters, in order (MultiplayerUI fields)
local FILTERS = {
    { "filterVersion", "UI_ZeD_Join_FilterVersion" }, { "filterEmptyServer", "UI_ZeD_Join_FilterEmpty" }, { "filterFullServer", "UI_ZeD_Join_FilterFull" },
    { "filterPwdProtected", "UI_ZeD_Join_Password" }, { "filterWhitelistServer", "UI_ZeD_Join_Whitelist" }, { "filterModdedServer", "UI_ZeD_Join_Modded" },
}   -- (the labels are translation keys: ZeD.tr turns one into the player's language where it draws)

-- ============================================================================
-- JOIN
-- ============================================================================
ZeD_MMJoin = ZeD_MMWindow:derive("ZeD_MMJoin")

function ZeD_MMJoin:new()
    local o = ZeD_MMWindow.new(self, "join")
    o.noResetControl = true
    o.tab = "saved"
    o.scroll = 0
    o.sel = nil           -- the chosen row's key
    o.page = "list"       -- "list" | "server" | "account"
    o.confirm = false     -- false | "delServer" | "delAccount" | "forget" | "pwd" | "srvpwd"
    return o
end

function ZeD_MMJoin:createChildren()
    ZeD_Window.createChildren(self)
    local function entry(masked)
        local e = UI.newEntry(self)
        e:setVisible(false)
        if masked then e:setMasked(true) end
        e.onCommandEntered = function() self._enterAt = MM.now(); e:unfocus() end
        return e
    end
    self.find = entry(false)
    self.find.onTextChange = function() self:findChanged() end
    -- the forms' fields
    self.fName, self.fAddr, self.fPort, self.fSrvPwd = entry(false), entry(false), entry(false), entry(true)
    self.fUser, self.fPwd = entry(false), entry(true)
    -- the band's password field
    self.field = entry(true)
    self.field.onCommandEntered = function() self._enterAt = MM.now(); self:answerPassword() end
    self.field.onEscape = function() self:setConfirm(false) end
    self._fields = { self.find, self.fName, self.fAddr, self.fPort, self.fSrvPwd, self.fUser, self.fPwd, self.field }
    -- each field's controller stop: its id and its place in the old row grid (punch list 252). Find comes after the
    -- list's rows, so the hand still lands on a server; a form's fields go top to bottom; the band's question
    -- field sits left of its buttons.
    self._stopOf = {
        [self.find] = { "field:find", 999 }, [self.fName] = { "field:name", 101 }, [self.fAddr] = { "field:addr", 102 },
        [self.fPort] = { "field:port", 103 }, [self.fSrvPwd] = { "field:srvpwd", 104 }, [self.fUser] = { "field:user", 101 },
        [self.fPwd] = { "field:pwd", 102 },
    }
end

function ZeD_MMJoin:onShow()
    local m = mp()
    -- (Dec 22 2026: a form with something typed in it is still there on return; Mods or Options picked from the menu
    -- bar threw it away)
    if not self:formTyped() then
        self.page = "list"
        self.form = nil
    end
    self.confirm = false
    self.scroll = 0
    self.focusId = nil
    if m and m.created then
        pcall(function() m:refreshList() end)
        pcall(function() m:requestServerList() end)
    end
end

function ZeD_MMJoin:findChanged()
    local m = mp()
    if not m or not m.filter then return end
    m.filter:setText(self.find:getText() or "")
    m.listChanged = true
    self.scroll = 0
end

-- ROWS -------------------------------------------------------------------------------
function ZeD_MMJoin:savedRows()
    local m = mp()
    local rows = {}
    if not m or not m.accountList then return rows end
    -- (LJ44, Nov 27 2026: two saved servers on one address: the second and later get "#n" on their key, and so do
    -- the account rows under them, so each can be picked, edited and removed. The first keeps the plain key)
    local seen, curServer, curKey = {}, nil, nil
    local function sk(server)
        if server == curServer and curKey then return curKey end
        return keyOf(server)
    end
    for _, it in ipairs(m.accountList.items) do
        local d = it.item
        if d.type == "server" then
            local k = keyOf(d.server)
            seen[k] = (seen[k] or 0) + 1
            if seen[k] > 1 then k = k .. "#" .. seen[k] end
            curServer, curKey = d.server, k
            rows[#rows + 1] = { kind = "server", key = "s:" .. k, server = d.server, h = ROW_H }
        elseif d.type == "account" then
            rows[#rows + 1] = { kind = "account", key = "a:" .. sk(d.server) .. ":" .. s(d.account:getUserName()), server = d.server, account = d.account, h = SUB_H }
        elseif d.type == "new_account" then
            rows[#rows + 1] = { kind = "newAccount", key = "n:" .. sk(d.server), server = d.server, h = SUB_H }
        elseif d.type == "new_server" then
            rows[#rows + 1] = { kind = "newServer", key = "new", h = ROW_H }
        end
    end
    return rows
end

function ZeD_MMJoin:publicRows()
    local m = mp()
    local rows = {}
    if not m or not m.internetList then return rows end
    for _, it in ipairs(m.internetList.items) do
        local sv = it.item
        rows[#rows + 1] = { kind = "public", key = "p:" .. keyOf(sv), server = sv, h = ROW_H }
    end
    return rows
end

function ZeD_MMJoin:selectedRow(rows)
    for _, r in ipairs(rows or self._rows or {}) do if r.key == self.sel then return r end end
    return nil
end

--- The controller's hand goes with the picked server. (Dec 22 2026: the game sorts the public list again every 2 s as the
--- pings come in, and the hand stayed on its place in the list: A then joined the server that had moved there.)
function ZeD_MMJoin:keepHand(rows)
    local n = string.match(self.focusId or "", "^row:(%d+)$")
    n = n and tonumber(n)
    if not n or (rows[n] and rows[n].key == self.sel) then return end
    local y, vh = 0, self._list and self._list.h or 0
    for i, r in ipairs(rows) do
        local rh = ZeD.T.px(r.h)
        if r.key == self.sel then
            self.focusId = "row:" .. i
            if y < self.scroll then self.scroll = y elseif y + rh > self.scroll + vh then self.scroll = y + rh - vh end
            return
        end
        y = y + rh
    end
end

-- choosing a row: vanilla's own selection (its Steam details request), the add rows open their forms; a
-- second click on the chosen row within 450 ms connects
function ZeD_MMJoin:pick(r)
    local m = mp()
    if not r or not m then return end
    -- (LJ33, LJ34, Nov 27 2026: the rows wait while a question is open, as Load's do: a click on another row can
    -- neither change what Remove removes nor connect another account under the password question)
    if self.confirm then return end
    local t = MM.now()
    local double = (self.sel == r.key and self._lastClickKey == r.key and self._lastClick and t - self._lastClick < 450)
    self._lastClick, self._lastClickKey = t, r.key
    if self.sel ~= r.key then MM.hoverSound() end
    self.sel = r.key
    if r.kind == "newServer" then self:openServerForm(nil); return end
    if r.kind == "newAccount" then self:openAccountForm(r.server, nil, false); return end
    if r.server then pcall(askDetails, m, r.server) end
    if double then self:connect() end
end

-- ACTIONS ----------------------------------------------------------------------------
function ZeD_MMJoin:back()
    MM.clickSound()
    if self.page ~= "list" then self:keepForm(); self:closeForm(); return end
    if getSteamModeActive() then pcall(steamReleaseInternetServersRequest) end
    if savePublicServerPings then pcall(savePublicServerPings) end   -- (as the game's Back: Dec 22 2026)
    MM.showView("main")
    MainScreen.resetLuaIfNeeded()
end

function ZeD_MMJoin:setTab(t)
    -- (not under a question, by a click either: Yes acts on the tab in front, and took the other tab's server. Dec 24 2026)
    if self.tab == t or self.confirm then return end
    self.tab = t
    self.scroll = 0
    self.sel = nil
    self.focusId = nil
    MM.clickSound()
end

function ZeD_MMJoin:refresh()
    local m = mp()
    if not m then return end
    MM.clickSound()
    pcall(function() m:requestServerList() end)
end

-- the seconds left before vanilla allows another refresh (0 = now; its wait is 60 s, 5 s in debug mode)
function ZeD_MMJoin:refreshWait()
    local wait = getDebug() and 5 or 60
    local since = getTimestamp() - (MultiplayerUI.startRefreshTime or 0)
    return math.max(0, wait - since)
end

-- which server: a banned player's appeal line is kept under it (ZeD_Community.lua)
function MM.noteServer(server)
    MM.connectKey = ZeD.Community and ZeD.Community.keyOf(server:getIp(), tostring(server:getPort())) or nil
    MM.appealRead, MM.appealKept = nil, nil
end

-- connecting: a saved account, or a public server (its password first, then an account)
function ZeD_MMJoin:connect()
    local m = mp()
    if not m then return end
    local r = self:selectedRow()
    if not r then return end
    if r.kind == "account" then self:connectAccount(r.server, r.account); return end
    if r.kind == "server" then
        local accs = r.server:getAccounts()
        if accs:size() == 1 then self:connectAccount(r.server, accs:get(0)) end
        return
    end
    if r.kind == "public" then
        if self:needsServerPassword(r.server) then self:askServerPassword(r.server, "connect"); return end
        self:connectPublic(r.server)
    end
end

function ZeD_MMJoin:connectPublic(server)
    local m = mp()
    local fav = m:getServerFeatured(server)
    if fav then
        -- a saved server: its accounts are under it on SAVED
        local accs = fav.server:getAccounts()
        if accs:size() == 1 then self:connectAccount(fav.server, accs:get(0)); return end
        -- (LJ40, Nov 27 2026: no account yet: the account form for it, connecting when saved, as for a server not
        -- saved; several: SAVED with its first account chosen and the hand on it, so the list under the server is
        -- the pick and Connect is one press away)
        if accs:size() == 0 then self:openAccountForm(fav.server, nil, true); return end
        self.tab = "saved"
        self.scroll = 0
        self.sel = "a:" .. keyOf(fav.server) .. ":" .. s(accs:get(0):getUserName())
        self.focusId = nil
        for i, rr in ipairs(self:savedRows()) do
            if rr.key == self.sel then self.focusId = "row:" .. i end
        end
        if not self.focusId then self.sel = "s:" .. keyOf(fav.server) end
        self._showPick = true
        MM.clickSound()
        return
    end
    -- a new account for it, connecting when saved (vanilla does not keep it)
    self:openAccountForm(server, nil, true)
end

-- vanilla's MultiplayerUI:connectToServer, with its password prompt in the band
function ZeD_MMJoin:connectAccount(server, account)
    local m = mp()
    if not m or not server or not account then return end
    MM.noteServer(server)
    MM.clickSound()
    getCore():setAccountUsed(account)
    if not account:isSavePwd() then
        self._pwdFor = { server = server, account = account }
        self:setConfirm("pwd")
        return
    end
    m:connectToServer(server, account)
end

-- vanilla's ISMPEnterPassword:onClick CONNECT, with the typed password
function ZeD_MMJoin:connectWithPassword(server, account, password)
    local m = mp()
    account:setLastLogonNow()
    updateAccountToAccountList(account)
    if getSteamModeActive() then pcall(steamReleaseInternetServersRequest) end
    stopSendSecretKey()
    getCore():setNoSave(false)
    local localIP = getSteamModeActive() and server:getLocalIP() or ""
    local useSteamRelay = getSteamModeActive() and account:getUseSteamRelay()
    ConnectToServer.instance.loadingBackground = server:getServerLoadingScreen()
    ConnectToServer.instance:connect(m, server:getName(), account:getUserName(), password,
        server:getIp(), localIP, tostring(server:getPort()), server:getServerPassword(), useSteamRelay, true, account:getAuthType())
end

-- vanilla's checkServerIsPwdProtected, as a question
function ZeD_MMJoin:needsServerPassword(server)
    local m = mp()
    if not server or not server:isPasswordProtected() then return false end
    local pwd = server:getServerPassword()
    if pwd and pwd ~= "" then return false end
    local fav = m and m:getServerFeatured(server)
    if fav and fav.server:getServerPassword() and fav.server:getServerPassword() ~= "" then return false end
    return true
end

function ZeD_MMJoin:askServerPassword(server, after)
    self._srvPwdFor = { server = server, after = after }
    self:setConfirm("srvpwd")
end

function ZeD_MMJoin:answerPassword()
    local text = self.field:getInternalText() or ""
    if self.confirm == "pwd" then
        local p = self._pwdFor
        self:setConfirm(false)
        if p and text ~= "" then self:connectWithPassword(p.server, p.account, text) end
    elseif self.confirm == "srvpwd" then
        local p = self._srvPwdFor
        self:setConfirm(false)
        if p and text ~= "" then
            p.server:setServerPassword(text)
            if p.after == "save" then self:saveServer(p.server) else self:connectPublic(p.server) end
        end
    end
end

-- SAVED from PUBLIC: vanilla's FAVOURITES button
function ZeD_MMJoin:saveServer(server)
    local m = mp()
    if not m or not server then return end
    if self:needsServerPassword(server) then self:askServerPassword(server, "save"); return end
    addServerToAccountList(server)
    m:refreshList()
    self.tab = "saved"
    self.scroll = 0
    self.sel = "s:" .. keyOf(server)
    self.focusId = nil   -- (QA's F7: its button is on the other tab; the hand starts on the saved server's row)
    self._showPick = true
    MM.clickSound()
end

function ZeD_MMJoin:forgetServer(server)
    local m = mp()
    self:setConfirm(false)
    if not m or not server then return end
    self.focusId = nil
    self._showPick = true
    if self.tab == "public" then   -- (its row is still there, and still the pick)
        local fav = m:getServerFeatured(server)
        deleteServerToAccountList(fav and fav.server or server)
        m:refreshList()
        return
    end
    -- (on Saved the row has the server itself. Asked for by its address, the game gave the first one there, and of two
    -- on one address the other was removed, with its accounts. Then the pick goes to the server now in its place, else
    -- the last one: never back to the top of a long list. Dec 24 2026)
    local at = 1
    for i, r in ipairs(self:savedRows()) do
        if r.kind == "server" and r.server:getID() == server:getID() then at = i end
    end
    deleteServerToAccountList(server)
    m:refreshList()
    self.sel = nil
    local rows = self:savedRows()
    for i = math.min(at, #rows), 1, -1 do
        if rows[i].kind == "server" then self.sel = rows[i].key; break end
    end
end

function ZeD_MMJoin:deleteAccount(account, server)
    local m = mp()
    self:setConfirm(false)
    if not m or not account then return end
    deleteAccountToAccountList(account)
    m:refreshList()
    self.focusId = nil
    self:pickSaved("server", server, nil, "s:" .. keyOf(server))   -- (on to its server's row: A there connects nothing)
end

-- The answer the controller lands on when a question opens: removing a server
-- or an account (or forgetting one) loses work, so it lands on Cancel, and the
-- answer that does it needs a deliberate move. A password question lands on its
-- Connect / OK, with the keys already in its field.
local SAFE_ANSWER = { delServer = "confirm:no", forget = "confirm:no", delAccount = "confirm:no" }
function ZeD_MMJoin:setConfirm(mode)
    if self.confirm == mode then return end
    -- (QA's F7, Dec 24 2026: a question shut goes back to the stop it was asked from, as in the other windows; the
    -- hand stayed on the question's own button, gone by then, and nothing was marked)
    if mode and not self.confirm then self._backFocus = self.focusId end
    self.confirm = mode
    MM.ctx.open = nil
    -- (LJ33, Nov 27 2026: Remove, Delete and Forget act on the row the question opened on, kept here, never on a
    -- row picked since; Load keeps _dTarget the same way)
    self._cRow = SAFE_ANSWER[mode] and self:selectedRow() or nil
    if mode == "pwd" or mode == "srvpwd" then
        self.field:setText("")
        self.field:setVisible(true)
        self.field:focus()
    else
        self.field:setVisible(false)
        if self.field:isFocused() then self.field:unfocus() end
    end
    self.focusId = mode and (SAFE_ANSWER[mode] or "confirm:yes") or self._backFocus
    -- (with a controller a password question lands on its field: its Connect / OK waits for the password, and A
    -- there opens the pad keyboard; punch list 252)
    if (mode == "pwd" or mode == "srvpwd") and MM.gamepad() then self.focusId = "field:band" end
end

-- FORMS ------------------------------------------------------------------------------
-- (Dec 22 2026) Has the open form anything its server or account does not have already? (read through
-- getInternalText: a masked field's getText is its stars)
function ZeD_MMJoin:formTyped()
    local f = self.form
    if not f or self.page == "list" then return false end
    local function tx(e) return e:getInternalText() or "" end
    if self.page == "server" then
        local sv = f.server
        return tx(self.fName) ~= (sv and s(sv:getName()) or "") or tx(self.fAddr) ~= (sv and s(sv:getIp()) or "")
            or tx(self.fPort) ~= (sv and s(sv:getPort()) or "16261") or tx(self.fSrvPwd) ~= (sv and s(sv:getServerPassword()) or "")
    end
    return tx(self.fUser) ~= (f.account and s(f.account:getUserName()) or "") or tx(self.fPwd) ~= ""
        or f.remember ~= f.remember0 or f.relay ~= f.relay0
end

-- Cancel, Escape, B and the close box on a new server or a new account: its words wait for the next time that form
-- opens (never its password). An edit is dropped: the saved one is what stands.
function ZeD_MMJoin:keepForm()
    local f = self.form
    if not f or f.account or (self.page == "server" and f.server) then return end
    local typed = self:formTyped()
    if self.page == "server" then
        self._keptServer = typed and { name = self.fName:getInternalText(), addr = self.fAddr:getInternalText(), port = self.fPort:getInternalText() } or nil
    else
        self._keptAccount = typed and { on = keyOf(f.server), user = self.fUser:getInternalText(), remember = f.remember, relay = f.relay } or nil
    end
end

function ZeD_MMJoin:openServerForm(server)
    MM.clickSound()
    self.page = "server"
    self.form = { server = server }
    self.fName:setText(server and s(server:getName()) or "")
    self.fAddr:setText(server and s(server:getIp()) or "")
    self.fPort:setText(server and s(server:getPort()) or "16261")
    self.fSrvPwd:setText(server and s(server:getServerPassword()) or "")
    local k = not server and self._keptServer
    if k then self.fName:setText(k.name); self.fAddr:setText(k.addr); self.fPort:setText(k.port) end   -- (keepForm)
    -- (LJ35, Nov 27 2026: streamer mode masks the address and the port, as vanilla's ISMPEditServer; the list's tick
    -- is read too, as it shows the same option)
    local mpui = mp()
    local tick = mpui and mpui.showIPAddressesTickBox
    local streamer = (getCore():getOptionStreamerMode() or (tick and tick:isSelected(1))) and true or false
    self.fAddr:setMasked(streamer)
    self.fPort:setMasked(streamer)
    self.fName:focus()
    self.focusId = nil
end

function ZeD_MMJoin:openAccountForm(server, account, connectAfter)
    MM.clickSound()
    self.page = "account"
    self.form = { server = server, account = account, connectAfter = connectAfter,
                  remember = (account == nil) or account:isSavePwd(),
                  relay = account ~= nil and getSteamModeActive() and account:getUseSteamRelay() or false }
    local f, k = self.form, not account and self._keptAccount
    f.remember0, f.relay0 = f.remember, f.relay   -- (the ticks as it opened: formTyped)
    if not (k and k.on == keyOf(server)) then k = nil end
    if k then f.remember, f.relay = k.remember, k.relay end   -- (keepForm)
    self.fUser:setText(account and s(account:getUserName()) or (k and k.user) or "")
    self.fUser:setMaxTextLength(getMaxUsernameLength())
    self.fPwd:setText("")
    self.fUser:focus()
    self.focusId = nil
end

function ZeD_MMJoin:closeForm()
    self.page = "list"
    self.form = nil
    self.focusId = nil   -- (QA's F7: the form's stops go with it; the hand starts on the picked row)
    for _, e in ipairs({ self.fName, self.fAddr, self.fPort, self.fSrvPwd, self.fUser, self.fPwd }) do
        if e:isFocused() then e:unfocus() end
        e:setVisible(false)
    end
    self.fSrvPwd:setText("")   -- (Dec 22 2026: a typed password goes with its form)
    self.fPwd:setText("")
end

-- what keeps a field from saving, in vanilla's terms
function ZeD_MMJoin:serverProblems()
    local p = {}
    -- (Dec 22 2026: the address and the port through getInternalText: with streamer mode on their getText is stars, so
    -- the port was never a number and Save stayed gray)
    local name, addr, port = self.fName:getText() or "", self.fAddr:getInternalText() or "", self.fPort:getInternalText() or ""
    if name:len() < 1 then p.name = ZeD.tr("UI_ZeD_Join_ErrNoName") elseif detectBadWords(name) then p.name = ZeD.tr("UI_ZeD_Join_ErrBadName") end
    if addr:len() < 7 then p.addr = ZeD.tr("UI_ZeD_Join_ErrShortAddress") elseif detectBadWords(addr) then p.addr = ZeD.tr("UI_ZeD_Join_ErrBadAddress") end
    if port:len() < 1 then p.port = ZeD.tr("UI_ZeD_Join_ErrNoPort") elseif not tonumber(port) then p.port = ZeD.tr("UI_ZeD_Join_ErrPortNumber") end
    return p
end

function ZeD_MMJoin:accountProblems()
    local p = {}
    local f = self.form
    local user = self.fUser:getText() or ""
    if user:len() < getMinUsernameLength() then p.user = getText("UI_servers_accountNameTooShort")
    elseif profanityFilterCheck(user) then p.user = getText("UI_servers_accountNameBadWord", user)
    else
        local accs = f and f.server and f.server:getAccounts()
        if accs then
            for i = 0, accs:size() - 1 do
                local a = accs:get(i)
                if a ~= f.account and a:getUserName() == user then p.user = getText("UI_servers_accountAlreadyExist") end
            end
        end
    end
    -- (QA LJ37, director's pick Nov 27 2026: a new account may have an empty password, as the game's ISMPEditAccount
    -- allows; the refusal UI_ZeD_Join_ErrNoPassword is gone)
    return p
end

-- the row to show picked after a save: this server's, or its account's, by the server's number in the game's list (Dec
-- 22 2026: two servers on one address share plain, the key made from the address, and the first was picked)
function ZeD_MMJoin:pickSaved(kind, server, user, plain)
    self.sel = plain
    self._showPick = true
    local ok, id = pcall(function() return server:getID() end)
    if not ok or id == nil then return end
    local newest = 0
    for _, r in ipairs(self:savedRows()) do
        local rid = r.server and r.server:getID() or 0
        if r.kind == kind and r.server and rid == id and (kind ~= "account" or s(r.account:getUserName()) == user) then
            self.sel = r.key
            return
        end
        -- (a server just added has no number of its own here: it is the last one made on its address)
        if id == 0 and kind == "server" and r.kind == kind and rid > newest and "s:" .. keyOf(r.server) == plain then newest, self.sel = rid, r.key end
    end
end

-- vanilla's ISMPEditServer SAVE
function ZeD_MMJoin:saveServerForm()
    local m = mp()
    if any(self:serverProblems()) or not m then return end
    local sv = self.form.server
    local name, addr = (self.fName:getText() or ""):trim(), (self.fAddr:getInternalText() or ""):trim()
    local port = tonumber((self.fPort:getInternalText() or ""):trim()) or 16261   -- (LJ43, Nov 27 2026: the form's own default, not 16262)
    local pwd = (self.fSrvPwd:getInternalText() or ""):trim()
    if sv then
        sv:setName(name); sv:setIp(addr); sv:setPort(port); sv:setServerPassword(pwd)
        updateServerToAccountList(sv)
    else
        sv = Server.new()
        sv:setName(name); sv:setIp(addr); sv:setPort(port); sv:setServerPassword(pwd)
        addServerToAccountList(sv)
        self._keptServer = nil
    end
    m:refreshList()
    MM.clickSound()
    self:closeForm()
    self.tab = "saved"
    self:pickSaved("server", sv, nil, "s:" .. keyOf(sv))
end

-- vanilla's ISMPEditAccount SAVE (password sign-in, the only kind it offers)
function ZeD_MMJoin:saveAccountForm()
    local m = mp()
    local f = self.form
    if any(self:accountProblems()) or not m or not f then return end
    local user = (self.fUser:getText() or ""):trim()
    local pwd = (self.fPwd:getInternalText() or ""):trim()
    local acc = f.account
    if acc then
        acc:setUserName(user)
        if pwd ~= "" and f.remember then acc:encryptPwd(pwd) end
        if acc:isSavePwd() and not f.remember then acc:setPwd("") end
        if getSteamModeActive() then acc:setUseSteamRelay(f.relay) end
        acc:setSavePwd(f.remember)
        acc:setLastLogonNow()
        if not f.connectAfter then updateAccountToAccountList(acc) end
    else
        self._keptAccount = nil
        acc = Account.new()
        acc:setUserName(user)
        acc:encryptPwd(pwd)
        acc:setAuthType(1)
        if getSteamModeActive() then acc:setUseSteamRelay(f.relay) end
        acc:setSavePwd(f.remember)
        acc:setLastLogonNow()
        if not f.connectAfter then addAccountToAccountList(f.server, acc) end
    end
    m:refreshList()
    local server, connectAfter = f.server, f.connectAfter
    self:closeForm()
    self:pickSaved("account", server, user, "a:" .. keyOf(server) .. ":" .. user)
    if connectAfter then
        MM.noteServer(server)
        if f.remember then m:connectToServer(server, acc) else self:connectWithPassword(server, acc, pwd) end
    else
        MM.clickSound()
    end
end

-- ============================================================================
-- DRAWING
-- ============================================================================
function ZeD_MMJoin:prerender()
    local T = ZeD.T
    self._specs, self._hits = {}, {}
    local w, h = UI.placeOnTube(self)
    local m = mp()
    if m and m.created then pcall(upkeep, m) end
    self.title = ZeD.tr((self.page == "server") and (self.form and self.form.server and "UI_ZeD_Join_TitleEditServer" or "UI_ZeD_Join_TitleAddServer")
        or ((self.page == "account") and (self.form and self.form.account and "UI_ZeD_Join_TitleEditAccount" or "UI_ZeD_Join_TitleAddAccount") or "UI_ZeD_Join_Title"))
    -- (QA's hunt c31-S1, Dec 22 2026: getServerList reads the game's database and makes every server, account and
    -- account picture anew on each call, and was asked twice a frame. The game's own list, filled from it at each
    -- refreshList, holds one "server" row for each: those are counted.)
    local nSaved = 0
    for _, it in ipairs(m and m.accountList and m.accountList.items or {}) do
        if it.item and it.item.type == "server" then nSaved = nSaved + 1 end
    end
    self._nSaved = nSaved
    self.titleStats = { { text = ZeD.tr(nSaved == 1 and "UI_ZeD_Join_SavedOne" or "UI_ZeD_Join_SavedMany", nSaved), noMark = true } }
    ZeD_Window.prerender(self)
    local tb = T.titleBarH
    local pad = T.px(U.STACK_PAD)
    local stripH = MM.bandH()
    local stripY = h - self:footerHeight() - stripH
    local bodyY, bodyH = tb + pad, stripY - tb - pad * 2
    local lw = math.floor((w - pad * 3) * LIST_SHARE)
    self._shown = {}
    if self.page == "list" then
        self:drawList(pad, bodyY, lw, bodyH)
    else
        self:drawForm(pad, bodyY, lw, bodyH)
    end
    self:drawDetails(pad * 2 + lw, bodyY, w - pad * 3 - lw, bodyH)
    -- fields not placed this frame hide (the band's field is placed by buildStrip)
    self:buildStrip(stripY, stripH, w)
    for _, e in ipairs(self._fields) do
        if not self._shown[e] and e:isVisible() then
            if e:isFocused() then e:unfocus() end
            e:setVisible(false)
        end
    end
end

-- the footer line when nothing is under the pointer: how many servers are saved
function ZeD_MMJoin:getStatusLine()
    local n = self._nSaved or 0   -- (counted in prerender: c31-S1)
    return ZeD.tr(n == 1 and "UI_ZeD_Join_SavedOne" or "UI_ZeD_Join_SavedMany", n)
end

function ZeD_MMJoin:render()
    UI.drawStripAndButtons(self)
    ZeD_Window.render(self)
end

-- a field shown this frame, with a hit box that focuses it (a field not placed in a frame hides at its end)
function ZeD_MMJoin:place(e, x, y, w, h)
    UI.styleEntry(e, x, y, w, h)
    if not e:isVisible() then e:setVisible(true) end
    self._shown[e] = true
    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
    self._hits[#self._hits + 1] = { id = "join:f:" .. tostring(e.ID or e), x = ax + x, y = ay + y, w = w, h = h, fn = function() e:focus() end }
    -- the controller's stop on it: A opens the pad keyboard (punch list 252)
    local st = self._stopOf and self._stopOf[e]
    if st and UI.fieldStop then UI.fieldStop(self, e, st[1], x, y, w, h, st[2]) end
end

-- a tick with its label; returns its width
function ZeD_MMJoin:tick(id, x, y, label, on, fn, row)
    local T = ZeD.T
    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
    local cb = T.checkboxSz
    local f2, tc = T.fontF2, T.text
    local hot = MM.ctx.hot == "join:" .. id
    local tw = MM.textW(f2, label)
    -- (LJ36, Nov 27 2026: every tick is a controller stop too, A ticks it; row orders it in the old grid only. Its
    -- mark goes under the box and the words)
    if self:padStop("tick:" .. id, x - T.px(2), y - T.px(4), cb + tw + T.px(10), cb + T.px(8), fn, row) then tc = T.textOnFocus end
    ZeD.Atoms.drawCheckbox(self, x, y, on, hot, false)
    self:drawText(label, x + cb + T.px(6), y + math.floor((cb - MM.fontH(f2)) / 2), tc.r, tc.g, tc.b, tc.a or 1, f2)
    self._hits[#self._hits + 1] = { id = "join:" .. id, x = ax + x - T.px(2), y = ay + y - T.px(4), w = cb + tw + T.px(10), h = cb + T.px(8), fn = fn, sound = true }
    return cb + T.px(6) + tw
end

-- (LJ36, Nov 27 2026) a control drawn by hand as one of the controller's stops: a spec the band does not draw
-- (noDraw), A runs fn with the click's sound, and the controller's mark while the hand is on it. Not while a
-- question is open. row: its place in the old row grid (after the list's rows and before the band by default).
function ZeD_MMJoin:padStop(id, x, y, w, h, fn, row)
    self._specs[#self._specs + 1] = { id = id, noDraw = true, row = row or 999.5, col = #self._specs, x = x, y = y, w = w, h = h,
        disabled = self.confirm and true or false, fn = function() if not self.confirm then MM.clickSound(); fn() end end }   -- (999.5: after Find)
    if MM.gamepad() and self.focusId == id and ZeD.Focus and ZeD.Focus.mark then
        return ZeD.Focus.mark(self, x, y, w, h, MM.focusOpts(self))
    end
    return false
end

function ZeD_MMJoin:drawList(x, y, w, h)
    local T = ZeD.T
    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
    local m = mp()
    UI.insetBox(self, x, y, w, h)
    -- the tabs, and streamer mode at the right (vanilla's tick: addresses masked)
    local tH = T.px(TABS_H)
    ZeD.Surface.fill(self, x + T.px(1), y + T.px(1), w - 2 * T.px(1), tH, "surf2")
    local tx = x + T.px(8)
    local tY = y + tH - T.tabH + T.line(T.borderW)   -- (their foot is the line under the row, one line and not two:
                                                     -- place 8, the director's pick, Dec 24 2026)
    for _, t in ipairs({ { "saved", ZeD.tr("UI_ZeD_Join_TabSaved") }, { "public", ZeD.tr("UI_ZeD_Join_TabPublic") } }) do
        local hid = "join:tab:" .. t[1]
        local tw = ZeD.Molecules.drawTab(self, tx, tY, t[2], self.tab == t[1], MM.ctx.hot == hid, false)
        self._hits[#self._hits + 1] = { id = hid, x = ax + tx, y = ay + tY, w = tw, h = T.tabH, fn = function() self:setTab(t[1]) end }
        tx = tx + tw + T.sp.tabGap
    end
    if m and m.showIPAddressesTickBox then
        local on = m.showIPAddressesTickBox:isSelected(1)
        local label = getText("UI_servers_streamerMode")
        local tw = T.checkboxSz + T.px(6) + MM.textW(T.fontF2, label)
        self:tick("streamer", x + w - T.px(10) - tw, y + math.floor((tH - T.checkboxSz) / 2), label, on, function()
            m.showIPAddressesTickBox:setSelected(1, not on)
            m:onToggleShowIPs()
        end)
    end
    ZeD.Atoms.drawDividerH(self, x, y + tH, w, true)
    local cy = y + tH + T.px(1)
    local rows
    if self.tab == "public" then
        -- Find, then the filters, then the column heads
        local fH = T.px(FIND_H)
        ZeD.Surface.fill(self, x + T.px(1), cy, w - 2 * T.px(1), fH - T.px(1), "surf2")
        local f2, c = T.fontF2, T.text
        local findLabel = ZeD.tr("UI_ZeD_Join_Find")
        self:drawText(findLabel, x + T.px(8), cy + math.floor((fH - MM.fontH(f2)) / 2), c.r, c.g, c.b, c.a or 1, f2)
        local ex = x + T.px(8) + MM.textW(f2, findLabel) + T.px(8)
        self:place(self.find, ex, cy + math.floor((fH - T.px(24)) / 2), x + w - T.px(8) - ex, T.px(24))
        cy = cy + fH
        -- the "show" filters, wrapped onto as many lines as the pane needs
        local ffH = T.px(FILTER_H)
        local gap = T.px(14)
        local lines, lineW = 1, T.px(8)
        for _, fdef in ipairs(FILTERS) do
            local tw = T.checkboxSz + T.px(6) + MM.textW(T.fontF2, ZeD.tr(fdef[2]))
            if lineW + tw > w - T.px(8) and lineW > T.px(8) then lines = lines + 1; lineW = T.px(8) end
            lineW = lineW + tw + gap
        end
        ZeD.Surface.fill(self, x + T.px(1), cy, w - 2 * T.px(1), ffH * lines, "surf2")
        local fx, fy = x + T.px(8), cy
        for _, fdef in ipairs(FILTERS) do
            local tb = m and m[fdef[1]]
            if tb then
                local tw = T.checkboxSz + T.px(6) + MM.textW(T.fontF2, ZeD.tr(fdef[2]))
                if fx + tw > x + w - T.px(8) and fx > x + T.px(8) then fx = x + T.px(8); fy = fy + ffH end
                local on = tb.selected[1] == true
                self:tick("flt:" .. fdef[1], fx, fy + math.floor((ffH - T.checkboxSz) / 2), ZeD.tr(fdef[2]), on, function()
                    tb.selected[1] = not on
                    m:onChangeFilter()
                    m.listChanged = true
                end)
                fx = fx + tw + gap
            end
        end
        cy = cy + ffH * lines
        ZeD.Atoms.drawDividerH(self, x, cy, w, true)
        cy = cy + T.px(1)
        rows = self:publicRows()
        cy = self:drawColumnHeads(x, cy, w)
    else
        rows = self:savedRows()
    end
    self._rows = rows
    if (not self.sel or not self:selectedRow(rows)) and rows[1] and rows[1].kind ~= "newServer" then
        self.sel = rows[1].key
        if rows[1].server and m then pcall(askDetails, m, rows[1].server) end
    end
    if self.tab == "public" and MM.gamepad() then self:keepHand(rows) end
    -- the rows, scrolled as one
    local vy, vh = cy, y + h - T.px(1) - cy
    local total = 0
    for _, r in ipairs(rows) do total = total + T.px(r.h) end
    local sbW = T.sp.scrollbarW
    local over = total > vh
    local rw = w - T.px(2) - (over and sbW or 0)
    -- (a pick the window made itself, a server just saved or the one after Forget: its row comes into sight, and the
    -- controller's hand starts on it. Out of sight the hand went past the list, to Streamer mode, and the next A turned
    -- that on. QA's F7, its second read, Dec 24 2026. The same for the last pick as Join opens again: whenever the hand
    -- is on nothing yet, or waits for the rows, UI.landHand)
    if self._showPick or (MM.gamepad() and (self.focusId == nil or self.focusId == self._handWaits)) then
        self._showPick = nil
        local py = 0
        for _, r in ipairs(rows) do
            local rh = T.px(r.h)
            if r.key == self.sel then
                if py < self.scroll then self.scroll = py elseif py + rh > self.scroll + vh then self.scroll = py + rh - vh end
                break
            end
            py = py + rh
        end
    end
    self.scroll = math.max(0, math.min(self.scroll, math.max(0, total - vh)))
    self._list = { x = x, y = vy, w = w, h = vh }
    local gp = MM.gamepad()
    self:setStencilRect(x + T.px(1), vy, w - T.px(2), vh)
    local ry = vy - self.scroll
    for i, r in ipairs(rows) do
        local rh = T.px(r.h)
        local fid = "row:" .. i
        self._specs[#self._specs + 1] = { id = fid, listRow = true, row = i, col = 1, rowRef = r, ry = ry + self.scroll - vy, rh = rh, fn = function() self:pick(r); self:connectOrOpen(r) end }
        if ry + rh > vy and ry < vy + vh then
            local onFocus = MM.rowLook(self, x + T.px(1), ry, rw, rh, r.key == self.sel, (not gp) and MM.ctx.hot == "join:" .. r.key, gp and self.focusId == fid)
            if (not gp) and MM.ctx.hot == "join:" .. r.key then ZeD.Help.set(self, ZeD.tr("UI_ZeD_MMHelp_JoinRow")) end
            self:drawRect(x + T.px(1), ry + rh - T.px(1), rw, T.px(1), T.border.a, T.border.r, T.border.g, T.border.b)
            self:drawRow(r, x + T.px(1), ry, rw, rh, onFocus)
            local top, bot = math.max(ry, vy), math.min(ry + rh, vy + vh)
            self._hits[#self._hits + 1] = { id = "join:" .. r.key, x = ax + x, y = ay + top, w = rw, h = bot - top, fn = function() self:pick(r) end }
        end
        ry = ry + rh
    end
    self:clearStencilRect()
    if #rows == 0 and self.tab == "public" then
        ZeD.Molecules.drawEmptyLine(self, x + T.px(12), vy + T.px(8), w - T.px(24), ZeD.tr("UI_ZeD_Join_NoServers"))
    end
    if over then
        local sx = x + w - T.px(1) - sbW
        MM.scrollBar(self, "join:track", sx, vy, sbW, vh, self.scroll, total, function(v) self.scroll = v end)
    end
end

-- A on a row: an account connects, the add rows open their forms
function ZeD_MMJoin:connectOrOpen(r)
    if self.confirm then return end   -- (LJ34, Nov 27 2026: never under a question)
    if r.kind == "account" or r.kind == "public" then self:connect() end
end

-- PUBLIC's column heads: Name / Players / Ping, a click sorts (again: the other way)
function ZeD_MMJoin:drawColumnHeads(x, y, w)
    local T = ZeD.T
    local m = mp()
    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
    local hH = T.px(COLS_H)
    -- the column heads: 20u, F5, sentence case, surface 2 without stacking, a content line under
    ZeD.Surface.fill(self, x + T.px(1), y, w - 2 * T.px(1), hH, "surf2")
    ZeD.Atoms.drawDividerH(self, x, y + hH, w, false)
    local f1, la = T.fontF5, T.toneNorm
    local cols = self:columnX(x, w)
    for _, c in ipairs({ { "name", ZeD.textCase(ZeD.tr("UI_servers_sortType_Name")), cols.name }, { "player", ZeD.textCase(ZeD.trBare("UI_servers_players")), cols.players }, { "ping", ZeD.textCase(ZeD.tr("UI_servers_sortType_Ping")), cols.ping } }) do
        local cx = c[3]
        local tw = MM.textW(f1, c[2])
        local sortFn = function() if m then m:onClickSort({ internal = c[1] }) end end
        -- (LJ36, Nov 27 2026: each head is a controller stop too, A sorts as the click does; its mark under the words)
        local onF = self:padStop("sort:" .. c[1], cx - T.px(4), y, tw + T.px(20), hH, sortFn)
        local ink, triC = la, T.textDim
        if onF then ink, triC = T.textOnFocus, T.textOnFocus end
        self:drawText(c[2], cx, y + math.floor((hH - MM.fontH(f1)) / 2), ink.r, ink.g, ink.b, ink.a or 1, f1)
        if m and m.sortType == c[1] then
            local tri = T.px(7)
            if m.sortDown then ZeD.Atoms.drawTriangleDown(self, cx + tw + T.px(6), y + math.floor((hH - T.px(4)) / 2), tri, triC)
            else ZeD.Atoms.drawTriangleUp(self, cx + tw + T.px(6), y + math.floor((hH - T.px(4)) / 2), tri, triC) end
        end
        self._hits[#self._hits + 1] = { id = "join:sort:" .. c[1], x = ax + cx - T.px(4), y = ay + y, w = tw + T.px(20), h = hH, sound = true, fn = sortFn }
    end
    return y + hH + T.px(1)
end

function ZeD_MMJoin:columnX(x, w)
    local T = ZeD.T
    local f2 = T.fontF2
    local pingW = MM.textW(f2, "99999") + T.px(10)
    local plW = MM.textW(f2, "999/999") + T.px(16)
    local sbW = T.sp.scrollbarW
    return { name = x + T.px(12), players = x + w - sbW - T.px(8) - pingW - plW, ping = x + w - sbW - T.px(8) - pingW, pingW = pingW, plW = plW }
end

function ZeD_MMJoin:drawRow(r, x, y, w, h, onFocus)
    local T = ZeD.T
    local f2, f3 = T.fontF2, T.fontF3
    local tc, d = T.text, T.textDim
    local hc = T.textHead
    if onFocus then tc, d, hc = T.textOnFocus, T.textOnFocus, T.textOnFocus end
    local sv = r.server
    if r.kind == "server" or r.kind == "public" then
        local cols = self:columnX(x, w + T.sp.scrollbarW)
        local nx = x + T.px(12)
        if r.kind == "server" then
            -- a saved server: a dot for whether it answered
            local dsz = T.px(7)
            ZeD.Atoms.drawStatusDot(self, nx, y + T.px(8) + math.floor((MM.fontH(f2) - dsz) / 2), sv:isResponded() and T.positive or T.textDim, dsz)
            nx = nx + dsz + T.px(8)
        end
        -- the players and the ping (right), the name, then the address, version and what it asks
        local players = (sv:getPlayers() and sv:getMaxPlayers()) and (s(sv:getPlayers()) .. "/" .. s(sv:getMaxPlayers())) or "-/-"
        local ping = sv:getPing() and tonumber(sv:getPing()) and tonumber(sv:getPing()) > -1 and s(sv:getPing()) or "-"
        local midY = y + math.floor((h - MM.fontH(f2)) / 2)
        self:drawText(players, cols.players, midY, tc.r, tc.g, tc.b, tc.a or 1, f2)
        self:drawText(ping, cols.ping, midY, tc.r, tc.g, tc.b, tc.a or 1, f2)
        local maxW = cols.players - T.px(12) - nx
        self:drawText(ZeD.Atoms.truncateText(s(sv:getName()), f2, maxW), nx, y + T.px(6), hc.r, hc.g, hc.b, hc.a or 1, f2)
        local bits = { s(sv:getDisplayAddress()) }
        if sv:getVersion() and sv:getVersion() ~= "" then bits[#bits + 1] = "v" .. s(sv:getVersion()) end
        -- what it asks, once the server has answered (a saved server that has not reads as open)
        if r.kind == "public" or sv:isResponded() then
            if sv:isPasswordProtected() then bits[#bits + 1] = ZeD.tr("UI_ZeD_Join_Password") end
            if not sv:isOpen() then bits[#bits + 1] = ZeD.tr("UI_ZeD_Join_Whitelist") end
            if sv:getMods() and sv:getMods() ~= "" then bits[#bits + 1] = ZeD.tr("UI_ZeD_Join_Modded") end
        end
        self:drawText(ZeD.Atoms.truncateText(table.concat(bits, MM.DOT), f3, maxW), nx, y + h - T.px(6) - MM.fontH(f3), d.r, d.g, d.b, d.a or 1, f3)
    elseif r.kind == "account" then
        local acc = r.account
        local nx = x + T.px(34)
        local name = s(acc:getUserName())
        if acc:getPlayerFirstAndLastName() then name = name .. "  (" .. s(acc:getPlayerFirstAndLastName()) .. ")" end
        self:drawText(ZeD.Atoms.truncateText(name, f2, w - T.px(46)), nx, y + T.px(5), tc.r, tc.g, tc.b, tc.a or 1, f2)
        local played = playedLine(acc:getTimePlayed())
        local last = acc:getLastLogon() and (MM.DOT .. ZeD.tr("UI_ZeD_Join_LastOn", s(acc:getLastLogon()))) or ""
        self:drawText(ZeD.Atoms.truncateText(played .. last, f3, w - T.px(46)), nx, y + h - T.px(5) - MM.fontH(f3), d.r, d.g, d.b, d.a or 1, f3)
        -- the tree line from the server
        local bc = T.border
        self:drawRect(x + T.px(18), y, T.px(1), h, bc.a, bc.r, bc.g, bc.b)
        self:drawRect(x + T.px(18), y + math.floor(h / 2), T.px(10), T.px(1), bc.a, bc.r, bc.g, bc.b)
    elseif r.kind == "newAccount" then
        local bc = T.border
        self:drawRect(x + T.px(18), y, T.px(1), math.floor(h / 2), bc.a, bc.r, bc.g, bc.b)
        self:drawRect(x + T.px(18), y + math.floor(h / 2), T.px(10), T.px(1), bc.a, bc.r, bc.g, bc.b)
        self:drawText(getText("UI_servers_add_new_account"), x + T.px(34), y + math.floor((h - MM.fontH(f2)) / 2), d.r, d.g, d.b, d.a or 1, f2)
    elseif r.kind == "newServer" then
        self:drawText(getText("UI_servers_addserver"), x + T.px(12), y + math.floor((h - MM.fontH(f2)) / 2), d.r, d.g, d.b, d.a or 1, f2)
    end
end

-- the chosen server's facts, description and mods
function ZeD_MMJoin:drawDetails(x, y, w, h)
    local T = ZeD.T
    local bs = T.borderS
    ZeD.Atoms.frame(self, x, y, w, h, bs)
    local m = mp()
    -- (QA's F13, Dec 24 2026: the game's public pick shows on Public only; on Saved with no server saved it stood here,
    -- a server nobody picked)
    local sv = self.tab == "public" and m and m.selectedInternetServer or nil
    local r = self:selectedRow()
    if self.page == "list" and r and r.server then sv = r.server end
    if self.page ~= "list" and self.form then sv = self.form.server end
    if not sv then return end
    local pad = T.px(12)
    local ix, iw = x + pad, w - pad * 2
    local cy = y + pad
    local hf = ZeD.Font.sdf.head
    local z = 20 * (T.scale or 1) / (hf.face or 64)
    local bigH = math.floor(ZeD.Text.height(hf, z))
    local tc = T.textHead
    -- (QA's hunt c31-S2, Dec 22 2026: the name's cut and the lines under the facts are kept while the server's words,
    -- the width and the measures (ZeD.Text.wordsEpoch: theme, scale, language) stay the same)
    local ep = ZeD.Text.wordsEpoch and ZeD.Text.wordsEpoch() or nil
    local name = s(sv:getName())
    local nk = self._nameKept
    if ep and nk and nk.full == name and nk.w == iw and nk.z == z and nk.ep == ep then name = nk.cut
    else
        local full = name
        if ZeD.Text.width(hf, name, z) > iw then
            while #name > 1 and ZeD.Text.width(hf, name .. "...", z) > iw do name = name:sub(1, #name - 1) end
            name = name .. "..."
        end
        self._nameKept = { full = full, w = iw, z = z, ep = ep, cut = name }
    end
    ZeD.Text.draw(self, hf, name, ix, cy, z, tc.r, tc.g, tc.b, tc.a or 1, "l")
    cy = cy + bigH + T.px(8)
    local f1, f2, f3 = T.fontF1, T.fontF2, T.fontF3
    local kvH = T.px(KV_ROW_H)
    local vx = ix + T.px(KV_LABEL_W)
    local function kv(label, value)
        local la, c = T.accent, T.text
        self:drawText(label, ix, cy + math.floor((kvH - MM.fontH(f1)) / 2), la.r, la.g, la.b, la.a or 1, f1)
        self:drawText(ZeD.Atoms.truncateText(value, f2, ix + iw - vx), vx, cy + math.floor((kvH - MM.fontH(f2)) / 2), c.r, c.g, c.b, c.a or 1, f2)
        cy = cy + kvH
    end
    kv(ZeD.tr("UI_ZeD_Join_KvAddress"), (sv:getDisplayIp() and sv:getDisplayIp() ~= "") and s(sv:getDisplayIp()) or "-")
    kv(ZeD.textCase(ZeD.trBare("UI_servers_Port")), s(sv:getDisplayPort() or "-"))
    kv(ZeD.textCase(ZeD.trBare("UI_servers_players")), (sv:getPlayers() and sv:getMaxPlayers()) and ZeD.tr("UI_ZeD_Join_PlayersOf", s(sv:getPlayers()), s(sv:getMaxPlayers())) or "-")
    kv(ZeD.textCase(ZeD.tr("UI_servers_sortType_Ping")), (sv:getPing() and tonumber(sv:getPing()) and tonumber(sv:getPing()) > -1) and ZeD.tr("UI_ZeD_Join_PingMs", s(sv:getPing())) or "-")
    kv(ZeD.textCase(ZeD.trBare("UI_servers_Map")), (sv:getMapName() and sv:getMapName() ~= "") and s(sv:getMapName()) or "-")
    kv(ZeD.textCase(ZeD.trBare("UI_servers_version")), (sv:getVersion() and sv:getVersion() ~= "") and s(sv:getVersion()) or "-")
    local known = sv:isResponded()
    kv(ZeD.textCase(ZeD.trBare("UI_servers_password")), known and getText(sv:isPasswordProtected() and "UI_Yes" or "UI_No") or "-")
    kv(ZeD.tr("UI_ZeD_Join_KvWhitelist"), known and getText(sv:isOpen() and "UI_No" or "UI_Yes") or "-")
    local wipe = sv:getLastWipe() or 0
    if wipe and wipe > 0 then
        local days = math.floor((getTimestamp() - wipe) / 86400)
        kv(ZeD.textCase(ZeD.trBare("UI_servers_last_wipe")), ((days <= 0) and getText("UI_servers_wipe_today") or getText("UI_servers_wipe_days_ago", days)))
    end
    cy = cy + T.px(8)
    -- the description and the mods (plain), as far as the box allows
    local descRaw, mods = s(sv:getDescription()), s(sv:getMods())
    local lk = self._linesKept
    local lines = ep and lk and lk.desc == descRaw and lk.mods == mods and lk.w == iw and lk.ep == ep and lk.T == T and lk.lines or nil
    if not lines then
        lines = {}
        local desc = descRaw:gsub("<LINE>", "\n"):gsub("<BR>", "\n")
        for para in (desc .. "\n"):gmatch("([^\n]*)\n") do
            local p = UI.plain(para)
            if p ~= "" then for _, l in ipairs(ZeD.Atoms.wrapText(p, f2, iw)) do lines[#lines + 1] = { l, f2, T.text } end end
        end
        if mods ~= "" then
            lines[#lines + 1] = { "", f2, T.text }
            lines[#lines + 1] = { ZeD.textCase(ZeD.trBare("UI_servers_mods")), f1, T.accent }
            local list = mods:gsub(";", ","):gsub(",%s*", ", ")
            for _, l in ipairs(ZeD.Atoms.wrapText(list, f3, iw)) do lines[#lines + 1] = { l, f3, T.textDim } end
        end
        self._linesKept = { desc = descRaw, mods = mods, w = iw, ep = ep, T = T, lines = lines }
    end
    for _, l in ipairs(lines) do
        local lh = MM.fontH(l[2]) + T.px(3)
        if cy + lh > y + h - pad then break end
        local c = l[3]
        self:drawText(l[1], ix, cy, c.r, c.g, c.b, c.a or 1, l[2])
        cy = cy + lh
    end
end

-- a form field's name: vanilla's label without its colon, in sentence case
local function formLabel(key)
    local t = getText(key):gsub(":%s*$", "")
    return ZeD.textCase(t)
end

-- a form: a label over each field, the reason under it, ticks below
function ZeD_MMJoin:drawForm(x, y, w, h)
    local T = ZeD.T
    UI.insetBox(self, x, y, w, h)
    local pad = T.px(16)
    local ix, iw = x + pad, w - pad * 2
    local cy = y + pad
    local f1, f2 = T.fontF1, T.fontF2
    local lh, fh = T.px(18), T.px(24)
    local function field(label, e, problem)
        local la = T.accent
        self:drawText(label, ix, cy, la.r, la.g, la.b, la.a or 1, f1)
        cy = cy + lh
        self:place(e, ix, cy, iw, fh)
        cy = cy + fh
        if problem then
            local dsz = T.px(7)
            ZeD.Atoms.drawStatusDot(self, ix, cy + T.px(6) + math.floor((MM.fontH(f2) - dsz) / 2), T.danger, dsz)
            local c = T.text
            self:drawText(ZeD.Atoms.truncateText(problem, f2, iw - dsz - T.px(6)), ix + dsz + T.px(6), cy + T.px(4), c.r, c.g, c.b, c.a or 1, f2)
        end
        cy = cy + T.px(NOTE_H) + T.px(6)
    end
    if self.page == "server" then
        local p = self:serverProblems()
        field(formLabel("UI_servers_server_name"), self.fName, p.name)
        field(formLabel("UI_servers_ip_domain"), self.fAddr, p.addr)
        field(formLabel("UI_servers_port"), self.fPort, p.port)
        field(formLabel("UI_servers_server_password"), self.fSrvPwd, nil)
    else
        local p = self:accountProblems()
        local f = self.form
        field(formLabel("UI_servers_login"), self.fUser, p.user)
        field(formLabel("UI_servers_password"), self.fPwd, p.pwd)
        if f.account and f.account:isSavePwd() then
            local d = T.textDim
            self:drawText(ZeD.tr("UI_ZeD_Join_KeepPassword"), ix, cy - T.px(NOTE_H) - T.px(4), d.r, d.g, d.b, d.a or 1, T.fontF3)
        end
        self:tick("remember", ix, cy, getText("UI_servers_remember_password"), f.remember, function() f.remember = not f.remember end, 103)
        cy = cy + T.checkboxSz + T.px(12)
        if getSteamModeActive() then
            self:tick("relay", ix, cy, getText("UI_servers_useSteamRelay"), f.relay, function() f.relay = not f.relay end, 104)
            cy = cy + T.checkboxSz + T.px(12)
        end
        -- vanilla's warning about sharing a server's address
        local warn = UI.plain(getText("UI_servers_serveripwarning"))
        if warn ~= "" then
            local d = T.textDim
            for _, l in ipairs(ZeD.Atoms.wrapText(warn, T.fontF3, iw)) do
                if cy + MM.fontH(T.fontF3) > y + h - pad then break end
                self:drawText(l, ix, cy, d.r, d.g, d.b, d.a or 1, T.fontF3)
                cy = cy + MM.fontH(T.fontF3) + T.px(2)
            end
        end
    end
end

-- the band: a question (a password, with its field standing in the band; a removal), a form's Cancel and
-- Save, or the tab's own buttons
function ZeD_MMJoin:buildStrip(stripY, stripH, w)
    local T = ZeD.T
    local row = 1000
    local r = self:selectedRow()
    local m = mp()
    local function fieldIn(label)
        local fx = MM.bandFieldX(label)
        local firstBtn = w
        for _, b in ipairs(self._specs) do if b.row == row then firstBtn = math.min(firstBtn, b.x) end end
        local fh = T.px(24)
        local fy, fw = stripY + math.floor((stripH - fh) / 2), math.max(T.px(80), firstBtn - T.px(12) - fx)
        UI.styleEntry(self.field, fx, fy, fw, fh)
        self._shown[self.field] = true
        -- (LJ25, Nov 27 2026: a click on the field takes the caret again, as the forms' fields do)
        self._hits[#self._hits + 1] = { id = "join:f:band", x = self:getAbsoluteX() + fx, y = self:getAbsoluteY() + fy, w = fw, h = fh, fn = function() self.field:focus() end }
        -- the controller's stop on it, left of the buttons: A opens the pad keyboard (punch list 252)
        if UI.fieldStop then UI.fieldStop(self, self.field, "field:band", fx, fy, fw, fh, row, 0) end
    end
    if self.confirm == "pwd" then
        local ask = ZeD.tr("UI_ZeD_Join_AskPassword", s(self._pwdFor and self._pwdFor.account:getUserName()))
        UI.stripSpecs(self, stripY, w, row, {}, {
            { "confirm:no", getText("UI_btn_cancel"), function() self:setConfirm(false) end },
            { "confirm:yes", getText("UI_servers_connect"), function() self:answerPassword() end, "primary", (self.field:getText() or "") == "" } }, ask, true)
        fieldIn(ask)
    elseif self.confirm == "srvpwd" then
        local ask = getText("UI_servers_server_password")
        UI.stripSpecs(self, stripY, w, row, {}, {
            { "confirm:no", getText("UI_btn_cancel"), function() self:setConfirm(false) end },
            { "confirm:yes", ZeD.tr("UI_Ok"), function() self:answerPassword() end, "primary", (self.field:getText() or "") == "" } }, ask, true)
        fieldIn(ask)
    elseif self.confirm == "delServer" or self.confirm == "forget" then
        local sv = self._cRow and self._cRow.server   -- (LJ33: the row the question opened on)
        UI.stripSpecs(self, stripY, w, row, {}, {
            { "confirm:no", getText("UI_btn_cancel"), function() self:setConfirm(false) end },
            { "confirm:yes", getText("UI_btn_remove"), function() self:forgetServer(sv) end, "danger" } },
            ZeD.tr("UI_ZeD_Join_AskRemoveServer", s(sv and sv:getName())))
    elseif self.confirm == "delAccount" then
        local acc = self._cRow and self._cRow.account   -- (LJ33)
        local sv = self._cRow and self._cRow.server
        UI.stripSpecs(self, stripY, w, row, {}, {
            { "confirm:no", getText("UI_btn_cancel"), function() self:setConfirm(false) end },
            { "confirm:yes", getText("UI_btn_delete"), function() self:deleteAccount(acc, sv) end, "danger" } },
            ZeD.tr("UI_ZeD_Join_AskDeleteAccount", s(acc and acc:getUserName())))
    elseif self.page == "server" then
        UI.stripSpecs(self, stripY, w, row,
            { { "cancel", getText("UI_btn_cancel"), function() self:back() end } },
            { { "save", getText("UI_btn_save"), function() self:saveServerForm() end, "primary", any(self:serverProblems()) } })
    elseif self.page == "account" then
        local f = self.form
        UI.stripSpecs(self, stripY, w, row,
            { { "cancel", getText("UI_btn_cancel"), function() self:back() end } },
            { { "save", getText((f and f.connectAfter) and "UI_servers_connect" or "UI_btn_save"), function() self:saveAccountForm() end, "primary", any(self:accountProblems()) } })
    elseif self.tab == "public" then
        local wait = self:refreshWait()
        local fav = r and m and m:getServerFeatured(r.server)
        local rights = {
            { "refresh", (wait > 0) and ZeD.tr("UI_ZeD_Join_RefreshWait", wait) or getText("UI_servers_refresh"), function() self:refresh() end, "default", wait > 0 },
        }
        if r and r.server then
            if fav then rights[#rights + 1] = { "fav", ZeD.tr("UI_ZeD_Join_Forget"), function() self:setConfirm("forget") end }
            else rights[#rights + 1] = { "fav", ZeD.tr("UI_ZeD_Join_SaveServer"), function() self:saveServer(r.server) end } end
        end
        rights[#rights + 1] = { "connect", getText("UI_servers_connect"), function() self:connect() end, "primary", not (r and r.server) }
        UI.stripSpecs(self, stripY, w, row, { { "back", getText("UI_btn_back"), function() self:back() end } }, rights)
    else
        local rights = {}
        if r and r.kind == "server" then
            rights[#rights + 1] = { "edit", getText("UI_servers_button_edit"), function() self:openServerForm(r.server) end }
            rights[#rights + 1] = { "del", getText("UI_btn_remove"), function() self:setConfirm("delServer") end }
            rights[#rights + 1] = { "addAcc", ZeD.tr("UI_ZeD_Join_AddAccount"), function() self:openAccountForm(r.server, nil, false) end }
        elseif r and r.kind == "account" then
            rights[#rights + 1] = { "edit", getText("UI_servers_button_edit"), function() self:openAccountForm(r.server, r.account, false) end }
            rights[#rights + 1] = { "del", getText("UI_btn_delete"), function() self:setConfirm("delAccount") end }
        end
        if not (r and (r.kind == "server" or r.kind == "account")) then
            rights[#rights + 1] = { "addSrv", ZeD.tr("UI_ZeD_Join_AddServer"), function() self:openServerForm(nil) end }
        end
        local canConnect = r and (r.kind == "account" or (r.kind == "server" and r.server:getAccounts():size() == 1))
        rights[#rights + 1] = { "connect", getText("UI_servers_connect"), function() self:connect() end, "primary", not canConnect }
        UI.stripSpecs(self, stripY, w, row, { { "back", getText("UI_btn_back"), function() self:back() end } }, rights)
    end
end

-- CONTROLLER + KEYS + WHEEL --------------------------------------------------------------
-- the D-pad's focus is the selection: the chosen row follows it and is scrolled into view
function ZeD_MMJoin:joyDir(dir)
    -- (LJ33, LJ34, Nov 27 2026: up and down would land on a row and pick it: not while a question is open, as Load)
    if self.confirm and (dir == "up" or dir == "down") then return end
    ZeD_MMWindow.joyDir(self, dir)
    for _, b in ipairs(self._specs) do
        if b.id == self.focusId and b.rowRef then
            if self.sel ~= b.rowRef.key then
                self._lastClick = nil   -- (LJ18's rule: a move ends a double click)
                -- (Dec 22 2026: a public row's description, mods and last wipe come only when asked for, as a click asks)
                local m = mp()
                if m and b.rowRef.kind == "public" then pcall(askDetails, m, b.rowRef.server) end
            end
            self.sel = b.rowRef.key
            local vh = self._list and self._list.h or 0
            if b.ry < self.scroll then self.scroll = b.ry
            elseif b.ry + b.rh > self.scroll + vh then self.scroll = b.ry + b.rh - vh end
        end
    end
end
function ZeD_MMJoin:joyB()
    if self.confirm then self:setConfirm(false); return end
    self:back()
end
function ZeD_MMJoin:joyBumper(dir) if self.page == "list" and not self.confirm then self:setTab((dir < 0) and "saved" or "public") end end
function ZeD_MMJoin:joyY() if self.page == "list" and not self.confirm and self.tab == "public" then self:refresh() end end

function ZeD_MMJoin:getFooterPrompts()
    if not MM.gamepad() then return nil end
    if self.confirm then return { { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") }, { glyph = "B", label = getText("UI_Cancel") } } end
    return { { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") }, { glyph = "LB", label = "" }, { glyph = "RB", label = ZeD.tr("UI_ZeD_Join_PromptTabs") }, { glyph = "B", label = ZeD.btnCase(getText("UI_btn_back")) } }
end

function ZeD_MMJoin:keyEscape()
    if self.confirm then self:setConfirm(false); return true end
    for _, e in ipairs(self._fields) do if e:isFocused() then e:unfocus(); return true end end
    self:back()
    return true
end

function ZeD_MMJoin:keyOther(key)
    -- (the Return that finished a field must not also press the band's main button)
    if key == Keyboard.KEY_RETURN and self._enterAt and MM.now() - self._enterAt < 400 then return true end
    for _, e in ipairs(self._fields) do if e:isFocused() then return false end end
    if self.confirm then return false end
    if key == Keyboard.KEY_RETURN then
        if self.page == "server" then self:saveServerForm()
        elseif self.page == "account" then self:saveAccountForm()
        else self:connect() end
        return true
    end
    return false
end

function ZeD_MMJoin:close() self:back() end

function ZeD_MMJoin:wheel(del)
    local l = self._list
    if not l or self.page ~= "list" then return false end
    local mx, my = getMouseX() - self:getAbsoluteX(), getMouseY() - self:getAbsoluteY()
    if mx < l.x or mx > l.x + l.w or my < l.y or my > l.y + l.h then return false end
    self.scroll = self.scroll + del * ZeD.T.px(ROW_H)
    return true
end
function ZeD_MMJoin:onMouseWheel(del) return MM.wheel(del) end

-- ============================================================================
-- CONNECTING: vanilla's ConnectToServer, mirrored
-- ============================================================================
ZeD_MMConnect = ZeD_MMWindow:derive("ZeD_MMConnect")

function ZeD_MMConnect:new()
    local o = ZeD_MMWindow.new(self, "connect")
    o.noResetControl = true
    return o
end

function ZeD_MMConnect:createChildren()
    ZeD_Window.createChildren(self)
    self.code = UI.newEntry(self)        -- the authenticator code, when the server asks
    self.code:setVisible(false)
    self.code.onCommandEntered = function() self._enterAt = MM.now(); self:sendCode() end
end

function ZeD_MMConnect:onShow() self.focusId = "back" end

function ZeD_MMConnect:back()
    local c = cts()
    MM.clickSound()
    if c then c:onBackButton() else MM.showView("main") end
end

function ZeD_MMConnect:sendCode()
    local c = cts()
    if not c then return end
    sendGoogleAuth(c.userName:getName(), self.code:getText() or "")
    c.googleAuthPopup:setVisible(false)
    self.code:setText("")
    MM.clickSound()
end

function ZeD_MMConnect:prerender()
    local T = ZeD.T
    self._specs, self._hits = {}, {}
    local c = cts()
    local wantH = T.px(330)
    local w, h = UI.placeOnTube(self, wantH)
    self.title = ZeD.tr("UI_ZeD_Join_TitleConnect", c and c.title and c.title:getName() or ZeD.tr("UI_ZeD_Join_Connecting"))
    self.titleStats = {}
    ZeD_Window.prerender(self)
    if not c then return end
    local tb = T.titleBarH
    local pad = T.px(U.STACK_PAD)
    local stripH = MM.bandH()
    local stripY = h - self:footerHeight() - stripH
    local bx, by, bw, bh = pad, tb + pad, w - pad * 2, stripY - tb - pad * 2
    UI.insetBox(self, bx, by, bw, bh)
    local ix, iw = bx + T.px(20), bw - T.px(40)
    local cy = by + T.px(18)
    -- the server (or address) and the account
    local hf = ZeD.Font.sdf.head
    local z = 20 * (T.scale or 1) / (hf.face or 64)
    local tc = T.textHead
    if c.serverName:isVisible() then
        ZeD.Text.draw(self, hf, s(c.serverName:getName()), ix, cy, z, tc.r, tc.g, tc.b, tc.a or 1, "l")
        cy = cy + math.floor(ZeD.Text.height(hf, z)) + T.px(4)
    end
    local f1, f2, f3 = T.fontF1, T.fontF2, T.fontF3
    local d = T.textDim
    self:drawText(ZeD.tr("UI_ZeD_Join_AsUser", s(c.userName:getName())), ix, cy, d.r, d.g, d.b, d.a or 1, f2)
    cy = cy + MM.fontH(f2) + T.px(18)
    -- the status: a square mark (blinking while it tries, red when it failed) and vanilla's words
    local dsz = T.px(9)
    local failed = (not c.connecting) and (c.backBtn:getTitle() == getText("UI_btn_back"))
    -- (Dec 22 2026: by the game's own button: once the server answers, connecting is false while the world still loads)
    local abort = getText("UI_coopscreen_btn_abort")
    local aborting = c.backBtn:getTitle() == abort
    local dc = failed and T.danger or T.accent
    local blink = c.connecting and (clockStep(MM.now(), 450, 2) == 0)
    if not c.connecting or blink then ZeD.Atoms.drawStatusDot(self, ix, cy + math.floor((MM.fontH(f2) - dsz) / 2), dc, dsz) end
    local status = s(c.connectLabel.name)
    local tcol = T.text
    local sy = cy
    for line in (status .. "\n"):gmatch("([^\n]*)\n") do
        for _, l in ipairs(ZeD.Atoms.wrapText(UI.plain(line), f2, iw - dsz - T.px(10))) do
            self:drawText(l, ix + dsz + T.px(10), sy, tcol.r, tcol.g, tcol.b, tcol.a or 1, f2)
            sy = sy + MM.fontH(f2) + T.px(3)
        end
    end
    cy = math.max(sy, cy + MM.fontH(f2)) + T.px(14)
    -- banned: the owner's appeal line, kept from the last time on this server. As text, never a link
    if failed and ZeD.Community and ZeD.Community.isRemoved(status) then
        -- (from its file once for each try: this draws every frame)
        if not MM.appealRead then MM.appealRead, MM.appealKept = true, ZeD.Community.kept(MM.connectKey) end
        local appeal = MM.appealKept
        if appeal then
            for _, l in ipairs(ZeD.Atoms.wrapText(ZeD.tr("UI_ZeD_Adm_SeeAppeal", appeal), f2, iw)) do
                self:drawText(l, ix, cy, tcol.r, tcol.g, tcol.b, tcol.a or 1, f2)
                cy = cy + MM.fontH(f2) + T.px(3)
            end
            cy = cy + T.px(11)
        end
    end
    -- the authenticator code, when the server asks for it
    local codeOn = c.googleAuthPopup and c.googleAuthPopup:isVisible()
    if codeOn then
        local la = T.accent
        self:drawText(ZeD.textCase(UI.plain(getText("UI_ConnectToServer_GoogleAuth_Request"))), ix, cy, la.r, la.g, la.b, la.a or 1, f1)
        cy = cy + T.px(18)
        UI.styleEntry(self.code, ix, cy, T.px(160), T.px(24))
        if not self.code:isVisible() then
            self.code:setVisible(true); self.code:focus()
            if MM.gamepad() then self.focusId = "field:code" end   -- (LJ49: the hand lands on the field)
        end
        local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
        self._hits[#self._hits + 1] = { id = "connect:code", x = ax + ix, y = ay + cy, w = T.px(160), h = T.px(24), fn = function() self.code:focus() end }
        -- (LJ49, Nov 27 2026: the controller's stop on the code field, A opens the pad keyboard, as every other
        -- menu field; Send stays its own press)
        if UI.fieldStop then UI.fieldStop(self, self.code, "field:code", ix, cy, T.px(160), T.px(24), 1) end
        cy = cy + T.px(34)
    elseif self.code:isVisible() then
        if self.code:isFocused() then self.code:unfocus() end
        self.code:setVisible(false)
        if self.focusId == "field:code" or self.focusId == "send" then self.focusId = "back" end   -- (LJ49)
    end
    -- vanilla's reminder
    local rem = UI.plain(s(c.richText and c.richText.text))
    for _, l in ipairs(ZeD.Atoms.wrapText(rem, f3, iw)) do
        if cy + MM.fontH(f3) > by + bh - T.px(10) then break end
        self:drawText(l, ix, cy, d.r, d.g, d.b, d.a or 1, f3)
        cy = cy + MM.fontH(f3) + T.px(2)
    end
    local rights = {}
    if codeOn then rights[#rights + 1] = { "send", UI.plain(getText("UI_ConnectToServer_GoogleAuth_Send")), function() self:sendCode() end, "primary" } end
    UI.stripSpecs(self, stripY, w, 1000, { { "back", aborting and abort or getText("UI_btn_back"), function() self:back() end } }, rights)
end

function ZeD_MMConnect:render()
    UI.drawStripAndButtons(self)
    ZeD_Window.render(self)
end

function ZeD_MMConnect:joyB() self:back() end
function ZeD_MMConnect:keyEscape() self:back(); return true end
function ZeD_MMConnect:keyOther(key)
    -- (the Return that sent the code is not a second press)
    if key == Keyboard.KEY_RETURN and self._enterAt and MM.now() - self._enterAt < 400 then return true end
    return false
end
function ZeD_MMConnect:close() self:back() end
function ZeD_MMConnect:getFooterPrompts()
    if not MM.gamepad() then return nil end
    local c = cts()
    local abort = getText("UI_coopscreen_btn_abort")
    local bp = { glyph = "B", label = ZeD.btnCase((c and c.backBtn:getTitle() == abort) and abort or getText("UI_btn_back")) }
    -- (LJ49, Nov 27 2026: with the code asked, A types it or sends it)
    if c and c.googleAuthPopup and c.googleAuthPopup:isVisible() then return { { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") }, bp } end
    return { bp }
end

-- ============================================================================
-- the wheel on "join": an open pop-up first, else the list (each screen chains its view onto MM.wheel)
local _wheel = MM.wheel
function MM.wheel(del)
    if MM.view == "join" and MM.root and MM.root.joinWin then
        if MM.dropWheel and MM.dropWheel(del) then return true end
        return MM.root.joinWin:wheel(del)
    end
    return _wheel(del)
end

-- on the desk: vanilla's multiplayer screen lands on "join"; its connecting screen stays
-- shown off the screen (it follows the connection only while visible) and "connect" mirrors it
MM.addView("join", "joinWin", function() return ZeD_MMJoin:new() end, "multiplayer")
MM.addView("connect", "connectWin", function() return ZeD_MMConnect:new() end, "connectToServer", true)
