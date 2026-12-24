-- ZeD-UI/42/media/lua/client/ZeD/ZeD_MainMenuHost.lua
-- ============================================================================
-- HOST A GAME ON THE MONITOR: the main menu's co-op host screen. Client; an
-- organism (a window on the desk, the "host" view, mirroring vanilla's screen).
--
-- Vanilla's CoopOptionsScreen launches a co-op server and follows it only
-- while it is visible, so it stays shown but off the screen (MM.mirror) and
-- this window drives it: its account name (outside Steam), the server
-- settings to host with (Edit settings opens the server settings window,
-- ZeD_MainMenuServer.lua, in place of vanilla's editor; its Back returns
-- here), the memory to give the server, the world's upkeep
-- (reset, delete the world, delete the player: each asks in the band), and
-- Start / Abort. While the server starts: vanilla's status line and its
-- progress as a framed bar.
-- ============================================================================

require "ZeD/ZeD_MainMenu"
require "ZeD/ZeD_MainMenuSaves"
require "OptionScreens/CoopOptionsScreen"

local MM = ZeD.MainMenu
local U  = MM.U
local UI = MM.ui

-- design units
local LABEL_W, ROW_H, BOX_W = 170, 40, 300

-- (a clock in ms over a step: which of m steps it is on, 0 .. m-1. Not `math.floor(t / ms) % m`: the game's Lua gets
-- % wrong once the left side passes 2^31, and a clock in ms divided by a few hundred is far past it)
local function clockStep(t, ms, m)
    local n = math.floor(t / ms)
    return n - math.floor(n / m) * m
end

local function ms() return MainScreen and MainScreen.instance end
local function coop() local m = ms(); return m and m.onlineCoopScreen end
local function s(v) if v == nil then return "" end; return tostring(v) end
local function comboText(c, i) local ok, t = pcall(function() return c:getOptionText(i) end); return ok and tostring(t or "") or "" end
-- vanilla's translated text can carry a backslash and an n for a line break: real breaks. Two backslashes are
-- one backslash, so a folder path put in with esc() keeps its own backslashes (LJ57, Nov 27 2026: a settings
-- name starting with n broke "...\Multiplayer\nightly" in two; vanilla escapes the path the same way, COS:383)
local function unescape(t)
    local out, i, n = {}, 1, #t
    while i <= n do
        local a = t:find("\\", i, true)
        if not a then out[#out + 1] = t:sub(i); break end
        out[#out + 1] = t:sub(i, a - 1)
        local nx = t:sub(a + 1, a + 1)
        if nx == "n" then out[#out + 1] = "\n"; i = a + 2
        elseif nx == "\\" then out[#out + 1] = "\\"; i = a + 2
        else out[#out + 1] = "\\"; i = a + 1 end
    end
    return table.concat(out)
end
local function esc(p) return (tostring(p or ""):gsub("\\", "\\\\")) end

ZeD_MMHost = ZeD_MMWindow:derive("ZeD_MMHost")

function ZeD_MMHost:new()
    local o = ZeD_MMWindow.new(self, "host")
    o.noResetControl = true
    o.confirm = false     -- false | "reset" | "deleteWorld" | "deletePlayer"
    return o
end

function ZeD_MMHost:createChildren()
    ZeD_Window.createChildren(self)
    self.account = UI.newEntry(self)
    self.account:setVisible(false)
    self.account.onCommandEntered = function() self._enterAt = MM.now(); self.account:unfocus() end
    self.account.onTextChange = function() local c = coop(); if c then c.accountNameEntry:setText(self.account:getText() or ""); c.checkPlayer = true end end
end

function ZeD_MMHost:onShow()
    local c = coop()
    self.confirm = false
    self.focusId = nil
    self._zedFor = nil   -- (the server's mods may have been edited since)
    if c then self.account:setText(s(c.accountNameEntry:getText())) end
end

-- vanilla's screen is waiting (no server starting)
function ZeD_MMHost:idle()
    local c = coop()
    return c ~= nil and c.uiStatus == "idle"
end

-- ACTIONS (vanilla's own) -------------------------------------------------------------
-- (Ache, Dec 10 2026) each is run by the game (ZeD_GameCall.lua): 42.23 up to RC3 refuses the settings files and the
-- saved world (ServerSettings.saveFiles and loadFiles, checkSaveFolderExists, deleteSave and more) to anything ZeD
-- started, and the server then never launched. One at a time: a second press in the moment between is let go.
local busyAt = nil
local function byGame(c, fn, args, opts)
    local now = MM.now()
    if busyAt and now >= busyAt and now - busyAt < 2000 then return false end
    busyAt = now
    opts = opts or {}
    local after = opts.done
    opts.done = function() busyAt = nil; if after then after() end end
    return ZeD.GameCall.call(c, fn, args, opts)
end

function ZeD_MMHost:back()
    local c = coop()
    MM.clickSound()
    if not c then MM.showView("main"); return end
    if not self:idle() then return end
    byGame(c, c.onBackButtonDown)
end

function ZeD_MMHost:start()
    local c = coop()
    if not c or not self:idle() or self:problem() then return end
    MM.clickSound()
    byGame(c, c.onStartButtonDown)
end

function ZeD_MMHost:abort()
    local c = coop()
    if not c then return end
    MM.clickSound()
    c:onAbortButtonDown()
end

-- MANAGE SETTINGS...: vanilla's editor, on the monitor as the server settings window
-- (ZeD_MainMenuServer.lua); its BACK shows the host screen again, landing here
function ZeD_MMHost:editSettings()
    local c = coop()
    if not c then return end
    MM.clickSound()
    byGame(c, c.onEditSettings)
end

function ZeD_MMHost:answer(yes)
    local c = coop()
    local mode = self.confirm
    self:setConfirm(false)
    if not yes or not c then return end
    local fn
    if mode == "reset" then fn = c.onSoftResetStep2
    elseif mode == "deleteWorld" then fn = c.onDeleteWorldStep2
    elseif mode == "deletePlayer" then fn = c.onDeletePlayerStep2 end
    if fn then byGame(c, fn, nil, { fields = { internal = "YES" } }) end
end

-- The answer the controller lands on when a question opens: each of these loses
-- work (a reset, a deleted world, a deleted player), so it lands on Cancel, and
-- the answer that does it needs a deliberate move.
local SAFE_ANSWER = { reset = "confirm:no", deleteWorld = "confirm:no", deletePlayer = "confirm:no" }
function ZeD_MMHost:setConfirm(mode)
    if self.confirm == mode then return end
    -- (B on a question goes back to the stop it was asked from)
    if mode and not self.confirm then self._backFocus = self.focusId end
    self.confirm = mode
    if mode then
        -- (the pad keyboard up on the account goes first: its keys give the field the caret again. Dec 24 2026)
        local KB = ZeD.Keyboard
        if KB and KB.instance and KB.instance.textEntryBox == self.account then KB.hide() end
        if self.account:isFocused() then self.account:unfocus() end
    end
    MM.ctx.open = nil
    self.focusId = mode and (SAFE_ANSWER[mode] or "confirm:yes") or self._backFocus
    if not mode then self._backFocus = nil end
    MM.clickSound()
end

-- what keeps START from going: the account name (outside Steam), the server's name, the saved world
function ZeD_MMHost:problem()
    local c = coop()
    if not c then return nil end
    if not getSteamModeActive() and not isValidUserName(s(c.accountNameEntry:getText())) then return ZeD.tr("UI_ZeD_Host_BadAccount") end
    local err = checkServerName(s(CoopConnection.servername))
    if err then return UI.plain(err) end
    if c.richText and c.richText:isVisible() and c.richText.text then return UI.plain(c.richText.text) end
    return nil
end

-- (Hermit, Dec 10 2026: a new server starts with no mods, the game's rule, so a game hosted from here can drop
-- ZeD on the way in with nothing said.) Is ZeD in this server's mods? True, false, or nil where the game will not
-- say (42.23 up to RC3 refuses a server's settings files to mods). The .ini only; read, never written.
local function zedOnServer(name)
    local on
    local ok, err = pcall(function()
        if ZeD.Compat.refuses("serverModsRead") then return end
        -- (a server never started or edited has no files yet: Start makes them with no mods)
        if not serverFileExists(name .. ".ini") then on = false; return end
        local st = ServerSettings.new(name)
        st:loadFiles()
        local mods = st:getServerOptions():getOptionByName("Mods"):getValue()
        on = (";" .. s(mods):gsub("\\", ""):gsub("%s", "") .. ";"):find(";ZeD_UI;", 1, true) ~= nil
        -- (Ache, Dec 11 2026: on the Mods list but not in the Steam Workshop list, a Workshop copy of ZeD is not found
        -- by the server, which runs without it. A copy from a folder needs no number.)
        if on and MM.serverWorkshopMissing then
            local have = {}
            for w in s(st:getServerOptions():getOptionByName("WorkshopItems"):getValue()):gmatch("[^;%s]+") do have[w] = true end
            if #MM.serverWorkshopMissing({ "ZeD_UI" }, have) > 0 then on = false end
        end
    end)
    if not ok then
        if not ZeD.Compat.noteRefused("serverModsRead", err) then print("[ZeD] Host: the server's mods not read: " .. tostring(err)) end
        return nil
    end
    return on
end

-- the note under the server's name when ZeD is not among its mods, or nil. Read as the screen opens and as the
-- choice changes, not every frame.
function ZeD_MMHost:zedOffNote()
    local name = s(CoopConnection.servername)
    if name == "" then return nil end
    if self._zedFor ~= name then
        self._zedFor = name
        self._zedOn = zedOnServer(name)
    end
    if self._zedOn ~= false then return nil end
    -- (the button's name without the dots it ends on; 8230 is the three dots as one letter)
    local b = UI.plain(getText("UI_coopscreen_edit_settings"))
    while #b > 1 and (b:sub(-1) == "." or b:sub(-1) == " " or b:byte(#b) == 8230) do b = b:sub(1, #b - 1) end
    return ZeD.tr("UI_ZeD_Host_ZedOff", b)
end

-- a vanilla combo box as one of the desk's pop-up menus: the chosen row marked with a guillemet
-- (string.char(171)), the list opened scrolled to it
function ZeD_MMHost:openCombo(c, anchor)
    local items = {}
    for i = 1, #(c.options or {}) do
        local t = comboText(c, i)
        if i == c.selected then t = t .. "  " .. string.char(171) end
        items[#items + 1] = { text = t, fn = function()
            c.selected = i
            -- (run by the game: the settings' pick looks at their saved world. Both take no more than the screen)
            if c.onChange then byGame(c.target, c.onChange, c.onChangeArgs) end
        end }
    end
    MM.openPopup("host", items, anchor, false)
    MM.ctx.dropFocus = c.selected or 1
    MM.ctx.dropScroll = math.max(0, ((c.selected or 1) - 4) * ZeD.T.px(26))
end

-- ============================================================================
-- DRAWING
-- ============================================================================
function ZeD_MMHost:prerender()
    local T = ZeD.T
    self._specs, self._hits = {}, {}
    local w, h = UI.placeOnTube(self)
    local c = coop()
    self.title = ZeD.tr("UI_ZeD_Host_Title")
    self.titleStats = {}
    ZeD_Window.prerender(self)
    if not c then return end
    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
    local tb = T.titleBarH
    local pad = T.px(U.STACK_PAD)
    local stripH = MM.bandH()
    local stripY = h - self:footerHeight() - stripH
    local bx, by, bw, bh = pad, tb + pad, w - pad * 2, stripY - tb - pad * 2
    UI.insetBox(self, bx, by, bw, bh)
    local ix = bx + T.px(24)
    local cy = by + T.px(20)
    local f1, f2 = T.fontF1, T.fontF2
    local rowH = T.px(ROW_H)
    local vx = ix + T.px(LABEL_W)
    local boxW = math.min(T.px(BOX_W), bx + bw - T.px(24) - vx)
    local idle = self:idle()
    local gp = MM.gamepad()
    local function label(text, ry)
        local la = T.accent
        self:drawText(text, ix, ry + math.floor((rowH - MM.fontH(f1)) / 2), la.r, la.g, la.b, la.a or 1, f1)
    end
    local function box(id, ry, combo)
        local bh2 = T.px(24)
        local yy = ry + math.floor((rowH - bh2) / 2)
        local hid = "host:" .. id
        MM.drawDropBox(self, vx, yy, boxW, bh2, comboText(combo, combo.selected), (not gp) and idle and MM.ctx.hot == hid, not idle, gp and self.focusId == id)
        local anchor = { x = ax + vx, y = ay + yy, w = boxW, h = bh2 }
        -- (QA's F10, Dec 24 2026: not under a question: another server's settings picked there were the world it deleted)
        local fn = function() if not self.confirm then self:openCombo(combo, anchor) end end
        if idle then self._hits[#self._hits + 1] = { id = hid, x = anchor.x, y = anchor.y, w = boxW, h = bh2, fn = fn, sound = true } end
        self._specs[#self._specs + 1] = { id = id, listRow = true, row = 10 + #self._specs, col = 1, fn = fn, x = vx, y = yy, w = boxW, h = bh2 }
    end
    local function button(id, text, ry, fn, disabled)
        local bh2 = T.buttonH
        local b = { id = id, text = text, x = vx, y = ry + math.floor((rowH - bh2) / 2), w = ZeD.Molecules.buttonW(text), h = bh2,
                    fn = fn, variant = "default", disabled = disabled or not idle, row = 10 + #self._specs, col = 1 }
        self._specs[#self._specs + 1] = b
    end

    if idle then
        -- the account (its own name outside Steam; Steam hosts as the Steam user)
        label(ZeD.tr("UI_ZeD_Host_LabelAccount"), cy)
        if getSteamModeActive() then
            local tc = T.text
            self:drawText(s(getCurrentUserProfileName()), vx, cy + math.floor((rowH - MM.fontH(f2)) / 2), tc.r, tc.g, tc.b, tc.a or 1, f2)
            if self.account:isVisible() then self.account:setVisible(false) end
        else
            UI.styleEntry(self.account, vx, cy + math.floor((rowH - T.px(24)) / 2), boxW, T.px(24))
            if not self.account:isVisible() then self.account:setVisible(true) end
            self._hits[#self._hits + 1] = { id = "host:account", x = ax + vx, y = ay + self.account.y, w = boxW, h = T.px(24),
                -- (not under a question: outside Steam this name is the player Delete player deletes, read as Yes is
                -- pressed. QA's F10, its second read, Dec 24 2026. disabled: MM.entryUnder keeps the press from the field)
                disabled = self.confirm and true or nil,
                fn = function() if not self.confirm then self.account:focus() end end }
            -- the controller's stop on it: A opens the pad keyboard (punch list 252; last in the old grid, so the hand
            -- still lands on Settings)
            if UI.fieldStop and not self.confirm then UI.fieldStop(self, self.account, "account", vx, self.account.y, boxW, T.px(24), 999) end
        end
        cy = cy + rowH
        label(ZeD.tr("UI_ZeD_Host_LabelSettings"), cy)
        box("settings", cy, c.settingsComboBox)
        cy = cy + rowH
        local off = self:zedOffNote()
        if off then
            local dsz = T.px(7)
            local tc = T.text
            cy = cy + T.px(4)
            for i, l in ipairs(ZeD.Atoms.wrapText(off, f2, bx + bw - T.px(24) - vx - dsz - T.px(8))) do
                if i == 1 then ZeD.Atoms.drawStatusDot(self, vx, cy + math.floor((MM.fontH(f2) - dsz) / 2), T.warningText, dsz) end
                self:drawText(l, vx + dsz + T.px(8), cy, tc.r, tc.g, tc.b, tc.a or 1, f2)
                cy = cy + MM.fontH(f2) + T.px(3)
            end
            cy = cy + T.px(4)
        end
        button("edit", UI.plain(getText("UI_coopscreen_edit_settings")), cy, function() self:editSettings() end)
        cy = cy + rowH
        label(ZeD.textCase(ZeD.tr("IGUI_GameStats_Memory")), cy)
        box("memory", cy, c.memoryComboBox)
        cy = cy + rowH + T.px(10)
        -- the world's upkeep
        self:drawRect(ix, cy, bx + bw - T.px(24) - ix, T.px(1), T.border.a, T.border.r, T.border.g, T.border.b)
        cy = cy + T.px(12)
        label(ZeD.tr("UI_ZeD_Host_LabelWorld"), cy)
        local wx = vx
        for _, a in ipairs({
            { "reset", UI.plain(getText("UI_coopscreen_softreset")), function() self:setConfirm("reset") end, not c.softResetButton.enable },
            { "delWorld", UI.plain(getText("UI_coopscreen_delete_world")), function() self:setConfirm("deleteWorld") end, not c.deleteWorldButton.enable },
            { "delPlayer", UI.plain(getText("UI_coopscreen_delete_player")), function() self:setConfirm("deletePlayer") end, not c.deletePlayerButton.enable } }) do
            local bh2 = T.buttonH
            local bw2 = ZeD.Molecules.buttonW(a[2])
            if wx + bw2 > bx + bw - T.px(24) then wx = vx; cy = cy + bh2 + T.px(8) end
            self._specs[#self._specs + 1] = { id = a[1], text = a[2], x = wx, y = cy + math.floor((rowH - bh2) / 2), w = bw2, h = bh2, fn = a[3],
                                              variant = "default", disabled = a[4], row = 40, col = #self._specs }
            wx = wx + bw2 + T.px(8)
        end
        cy = cy + rowH
        -- a world question: vanilla's whole explanation (what a soft reset keeps and clears, the
        -- folders a delete removes, the character), the short question in the band
        if self.confirm then
            local text
            if self.confirm == "reset" then text = getText("UI_coopscreen_softreset_prompt", esc(getAbsoluteSaveFolderName(c:getServerSaveFolder())))   -- (LJ57)
            elseif self.confirm == "deleteWorld" then
                local folder = esc(getAbsoluteSaveFolderName(c:getServerSaveFolder()))   -- (LJ57)
                text = getText("UI_coopscreen_delete_world_prompt", folder, folder .. "_player")
            else text = getText("UI_coopscreen_delete_player_prompt", s(c.accountNameEntry:getText())) end
            text = unescape(s(text))
            cy = cy + T.px(8)
            local tc = T.text
            for line in (text .. "\n"):gmatch("([^\n]*)\n") do
                if line == "" then cy = cy + T.px(6) end
                for _, l in ipairs(ZeD.Atoms.wrapText(UI.plain(line), f2, bx + bw - T.px(24) - ix)) do
                    if cy + MM.fontH(f2) > by + bh - T.px(8) then break end
                    self:drawText(l, ix, cy, tc.r, tc.g, tc.b, tc.a or 1, f2)
                    cy = cy + MM.fontH(f2) + T.px(3)
                end
            end
        end
        -- (LJ56, Nov 27 2026: why the server stopped, or the last thing it said: vanilla always draws its status line)
        local st = UI.plain(s(c.serverStatus))
        if st ~= "" then
            cy = cy + T.px(8)
            local tc = T.text
            for _, l in ipairs(ZeD.Atoms.wrapText(st, f2, bx + bw - T.px(24) - ix)) do
                if cy + MM.fontH(f2) > by + bh - T.px(8) then break end
                self:drawText(l, ix, cy, tc.r, tc.g, tc.b, tc.a or 1, f2)
                cy = cy + MM.fontH(f2) + T.px(3)
            end
        end
        -- what keeps START from going
        local why = self:problem()
        if why then
            cy = cy + T.px(8)
            local dsz = T.px(7)
            local tc = T.text
            local lines = ZeD.Atoms.wrapText(why, f2, bx + bw - T.px(24) - ix - dsz - T.px(8))
            for i, l in ipairs(lines) do
                if i == 1 then ZeD.Atoms.drawStatusDot(self, ix, cy + math.floor((MM.fontH(f2) - dsz) / 2), T.danger, dsz) end
                self:drawText(l, ix + dsz + T.px(8), cy, tc.r, tc.g, tc.b, tc.a or 1, f2)
                cy = cy + MM.fontH(f2) + T.px(3)
            end
        end
    else
        if self.account:isVisible() then if self.account:isFocused() then self.account:unfocus() end; self.account:setVisible(false) end
        -- starting: vanilla's status line and its progress as a framed bar
        local hf = ZeD.Font.sdf.head
        local z = 20 * (T.scale or 1) / (hf.face or 64)
        local tc = T.textHead
        ZeD.Text.draw(self, hf, s(CoopConnection.servername), ix, cy, z, tc.r, tc.g, tc.b, tc.a or 1, "l")
        cy = cy + math.floor(ZeD.Text.height(hf, z)) + T.px(16)
        local dsz = T.px(9)
        local blink = clockStep(MM.now(), 450, 2) == 0
        if blink then ZeD.Atoms.drawStatusDot(self, ix, cy + math.floor((MM.fontH(f2) - dsz) / 2), T.accent, dsz) end
        local t2 = T.text
        for _, l in ipairs(ZeD.Atoms.wrapText(UI.plain(s(c.serverStatus)), f2, bw - T.px(60))) do
            self:drawText(l, ix + dsz + T.px(10), cy, t2.r, t2.g, t2.b, t2.a or 1, f2)
            cy = cy + MM.fontH(f2) + T.px(3)
        end
        cy = cy + T.px(12)
        -- the progress: the System 7 bar (a framed strip, a flat solid fill)
        local barW = bw - T.px(48)
        local prog = math.max(0, math.min(1, tonumber(c.progress) or 0))
        ZeD.Atoms.drawSmoothBar(self, ix, cy, barW, prog)   -- (progress: smooth)
        cy = cy + T.fillBarH + T.px(14)
        if c.softresetProgress then
            local la = T.accent
            self:drawText(ZeD.tr("UI_ZeD_Host_Resetting"), ix, cy, la.r, la.g, la.b, la.a or 1, f1)
            cy = cy + T.px(18)
            ZeD.Atoms.drawSmoothBar(self, ix, cy, barW, math.max(0, math.min(1, tonumber(c.softresetProgress) or 0)))
        end
    end
    self:buildStrip(stripY, stripH, w)
end

function ZeD_MMHost:render()
    UI.drawStripAndButtons(self)
    ZeD_Window.render(self)
end

-- the band at the foot: Back, Start (Abort while the server starts), or the question in their place
function ZeD_MMHost:buildStrip(stripY, stripH, w)
    local c = coop()
    local row = 1000
    local cancel = { "confirm:no", getText("UI_btn_cancel"), function() self:answer(false) end }
    if self.confirm == "reset" then
        UI.stripSpecs(self, stripY, w, row, {}, { cancel, { "confirm:yes", ZeD.tr("UI_ZeD_Host_Reset"), function() self:answer(true) end, "danger", false, ZeD.tr("UI_ZeD_MMHelp_HostReset") } },
            ZeD.tr("UI_ZeD_Host_AskReset"))
    elseif self.confirm == "deleteWorld" then
        UI.stripSpecs(self, stripY, w, row, {}, { cancel, { "confirm:yes", getText("UI_btn_delete"), function() self:answer(true) end, "danger", false, ZeD.tr("UI_ZeD_MMHelp_HostDeleteWorld") } },
            ZeD.tr("UI_ZeD_Host_AskDeleteWorld"))
    elseif self.confirm == "deletePlayer" then
        UI.stripSpecs(self, stripY, w, row, {}, { cancel, { "confirm:yes", getText("UI_btn_delete"), function() self:answer(true) end, "danger", false, ZeD.tr("UI_ZeD_MMHelp_HostDeletePlayer") } },
            ZeD.tr("UI_ZeD_Host_AskDeletePlayer"))
    else
        local idle = self:idle()
        local rights = {}
        if not idle then rights[#rights + 1] = { "abort", getText("UI_coopscreen_btn_abort"), function() self:abort() end, "danger", not (c and c.abortButton.enable) } end
        rights[#rights + 1] = { "start", UI.plain(getText("UI_coopscreen_btn_start")), function() self:start() end, "primary", (not idle) or self:problem() ~= nil, ZeD.tr("UI_ZeD_MMHelp_HostStart") }
        UI.stripSpecs(self, stripY, w, row, { { "back", getText("UI_btn_back"), function() self:back() end, "default", not idle } }, rights)
    end
end

-- CONTROLLER + KEYS -----------------------------------------------------------------------
function ZeD_MMHost:joyB()
    if self.confirm then self:answer(false); return end
    self:back()
end
function ZeD_MMHost:getFooterPrompts()
    if not MM.gamepad() then return nil end
    if self.confirm then return { { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") }, { glyph = "B", label = getText("UI_Cancel") } } end
    return { { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") }, { glyph = "B", label = ZeD.btnCase(getText("UI_btn_back")) } }
end
function ZeD_MMHost:keyEscape()
    if self.confirm then self:answer(false); return true end
    if self.account:isFocused() then self.account:unfocus(); return true end
    self:back()
    return true
end
function ZeD_MMHost:keyOther(key)
    -- (the Return that finished the account name must not also press Start)
    if key == Keyboard.KEY_RETURN and self._enterAt and MM.now() - self._enterAt < 400 then return true end
    if self.account:isFocused() or self.confirm then return false end
    if key == Keyboard.KEY_RETURN then self:start(); return true end
    return false
end
function ZeD_MMHost:close() self:back() end

-- (LJ2, Nov 27 2026) the desk left for another view (the menu bar) while the host screen waits: vanilla's screen,
-- parked off the screen, is put away as its own Back would (its options saved), so it does not stay shown. Not while
-- a server starts: that one keeps following its server. MM.showView calls it.
function ZeD_MMHost:onViewLeft()
    local c = coop()
    if not c or not self:idle() or not c:isVisible() then return end
    pcall(function() c:saveOptions() end)
    c:setVisible(false)
end

-- on the desk: vanilla's host screen stays shown off the screen (it follows its server only
-- while visible) and "host" mirrors it
MM.addView("host", "hostWin", function() return ZeD_MMHost:new() end, "onlineCoopScreen", true)
