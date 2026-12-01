-- ZeDUI/tools/qa/zedqa_4223_copy.lua  (Nov 30 2026, QA; tag q4223c): MAIN MENU ONLY, with the gallery's sample mods
-- (zedqa_4223_copy_run.ps1 puts them in). The Mods screen's read-only help on 42.23 (Build dff524333, the director's
-- call): "Copy details" on a file conflict (Sample Loot Rebalance's Conflicts) and on a file card (its Files tab) puts
-- the details on the clipboard with no user folder in them; the conflict's button reads "Hide". The clipboard is kept
-- at the start and put back at the end. Pictures: q4223c_conflicts, q4223c_files. grep "ZEDQA q4223c".
local TAG = "q4223c"
local MM = ZeD and ZeD.MainMenu
local S = { pass = 0, fail = 0, i = 1, steps = {} }
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local function W() return MM and MM.root and MM.root.modsWin end
-- a pane button by its id: the pane's verbs are stops in w._specs (paneVerbs), click boxes in w._hits
local function hit(w, id)
    for _, h in ipairs((w and w._specs) or {}) do if h.id == id and h.fn then return h end end
    for _, h in ipairs((w and w._hits) or {}) do if h.id == id and h.fn then return h end end
    return nil
end
local function clip() local t = nil; pcall(function() t = Clipboard.getClipboard() end); return t end
-- the text as it may be printed: a user folder, if one slipped in, shown as <user>
local function safe(t) return (tostring(t):gsub("[Uu]sers[\\/][^\\/]+", "Users/<user>")) end
local function noUser(t) return type(t) == "string" and not t:find("[Uu]sers[\\/]") and not t:find("^%a:[\\/]") and not t:find("[\n ]%a:[\\/]") end

step(30, function()
    S.clip0 = clip()
    say("clipboard kept (" .. tostring(S.clip0 and #S.clip0) .. " characters)")
    pcall(MM.openMods)   -- (the way the menu opens it: the game's mod list built first; showView alone shows an empty list)
end)
step(150, function()
    local w = W()
    local n = 0
    pcall(function() n = #ModSelector.instance.model.sortedMods end)
    check(w ~= nil and w:isVisible() and n > 0, "the Mods window is up with the mods listed", "view " .. tostring(MM.view) .. ", " .. n .. " mods")
    if not w then return end
    w.filter = "all"; w.sel = "SampleLootRebalance"; w.dtab = "conflicts"; w.dscroll = 0
end)
step(40, function()
    local w = W()
    if not w then return end
    check(ZeD.tr("UI_ZeD_Mods_VerbHide") == "Hide", "the conflict's button reads Hide", ZeD.tr("UI_ZeD_Mods_VerbHide"))
    local hide, copy = hit(w, "cf:hide:1"), hit(w, "cf:copy:1")
    check(hide ~= nil, "Conflicts: the first conflict has its Hide button")
    check(copy ~= nil, "Conflicts: the first conflict has Copy details")
    pcall(function() getCore():TakeFullScreenshot("q4223c_conflicts.png") end)
    pcall(function() Clipboard.setClipboard("zedqa-before") end)
    if copy then pcall(copy.fn) end
end)
step(10, function()
    local t = clip()
    say("conflict copied:\n" .. safe(t))
    check(type(t) == "string" and t ~= "zedqa-before" and #t > 20, "Conflicts: Copy details puts the details on the clipboard", t and (#t .. " characters"))
    check(noUser(t), "Conflicts: the details hold no user folder (no Users/, no drive letter)")
    check(type(t) == "string" and t:find("Sample Loot", 1, true) ~= nil, "Conflicts: the details name the mods")
    local w = W()
    check(w and w.note and tostring(w.note.text) == ZeD.tr("UI_ZeD_Mods_SayDetailsCopied"), "Conflicts: the window says it was copied", w and w.note and w.note.text)
end)
step(10, function()
    local w = W()
    if not w then return end
    w.dtab = "files"; w.dscroll = 0; w.fileSel = nil
end)
step(40, function()
    local w = W()
    if not w then return end
    -- the first file's row: its stop (the controller's A, as a click on the row picks the file)
    local row = nil
    for _, s in ipairs(w._specs or {}) do if s.listRow and s.paneStop and type(s.row) == "number" and s.row > 700 and s.row < 800 and not row then row = s end end
    check(row ~= nil, "Files: the tab lists the mod's files")
    if row then pcall(row.fn) end
end)
step(30, function()
    local w = W()
    if not w then return end
    say("file picked: " .. tostring(w.fileSel))
    -- (Build 4c8d0daa3) on 42.23 the tab has no tick boxes (no ":cb" click boxes on the file rows), no line on
    -- switching files off, and one file reads "1 code file"
    local boxes = 0
    for _, h in ipairs(w._hits or {}) do if tostring(h.id):sub(-3) == ":cb" then boxes = boxes + 1 end end
    local P = ZeD.ModPicks
    local canWrite = P and P.canWrite and P.canWrite()
    check(canWrite or boxes == 0, "Files: no tick boxes where the game cannot write (42.23)", boxes .. " box(es), can write " .. tostring(canWrite))
    check(ZeD.tr("UI_ZeD_Mods_FilesCountOne", 1) == "1 code file", "Files: one file reads \"1 code file\"", ZeD.tr("UI_ZeD_Mods_FilesCountOne", 1))
    local copy = hit(w, "mf:copy")
    check(copy ~= nil, "Files: the file's card has Copy details", tostring(w.fileSel))
    pcall(function() getCore():TakeFullScreenshot("q4223c_files.png") end)
    pcall(function() Clipboard.setClipboard("zedqa-before") end)
    if copy then pcall(copy.fn) end
end)
step(10, function()
    local t = clip()
    say("file copied:\n" .. safe(t))
    check(type(t) == "string" and t ~= "zedqa-before" and #t > 20, "Files: Copy details puts the file's details on the clipboard", t and (#t .. " characters"))
    check(noUser(t), "Files: the details hold no user folder (no Users/, no drive letter)")
    local w = W()
    check(type(t) == "string" and w and w.fileSel and t:find(w.fileSel, 1, true) ~= nil, "Files: the details hold the file's path", w and w.fileSel)
end)
step(10, function()
    local w = W()
    if w then w.dtab = "about"; w.sel = nil; w.fileSel = nil end
    if S.clip0 ~= nil then pcall(function() Clipboard.setClipboard(S.clip0) end) end
    say("clipboard put back: " .. tostring(clip() == S.clip0))
    pcall(MM.showView, "main")
end)

local frames, fin = 0, 0
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnFETick.Remove(tick); say("DONE") end
        return
    end
    local st = S.steps[S.i]
    if not st then
        say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
        say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
        fin = 1
        return
    end
    frames = frames + 1
    if frames >= st.n then
        frames = 0
        S.i = S.i + 1
        local ok, err = pcall(st.fn)
        if not ok then check(false, "step " .. (S.i - 1) .. " ran without an error", err) end
    end
end
Events.OnFETick.Add(tick)
