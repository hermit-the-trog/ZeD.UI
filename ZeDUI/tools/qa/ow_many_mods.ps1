#Requires -Version 7.0
<#
.SYNOPSIS
    Makes small made-up mods for the main menu's checks, and the -ModFolders list for them (Dec 23 2026, QA).

.DESCRIPTION
    ow_many_mods.ps1 -Out <a new folder> [-Count 1500]     for ow_menu_many.txt (punch 37, 41, 72c, 259)
    ow_many_mods.ps1 -Out <a new folder> -Second           for ow_menu.txt's last part (punch 315, S91)

    -Count: each mod in a folder of its own with 42\mod.info (id, name, author, modversion, versionMin, description, icon,
    poster), a small icon and a poster. The ids say where each belongs, zqa_f<folder>_m<number>: 30 folders by topic, every
    25th mod in none (f00). Every tenth mod of a folder needs the folder's first one (require=). They do nothing in the game.
    -Second: one mod, zqa_second, with one Lua file: it goes on with ow_menu.lua's last part after the game has loaded its
    Lua again, and does nothing at any other time.

    Writes only under -Out, and only when -Out is not there yet. Refuses a place in the player's own Zomboid folder, in the
    test game folder (stage_branch_run.ps1 empties it) and in the game's or the Workshop's folders. Deletes nothing: the
    folder is yours to remove after the runs. Prints the path of the list to give to -ModFolders.
    Exit 0 made, 2 refused.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Out,
    [ValidateRange(1, 5000)][int]$Count = 1500,
    [switch]$Second
)
$ErrorActionPreference = "Stop"

$Out = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Out).TrimEnd('\', '/')
if (Test-Path -LiteralPath $Out) { "refused: $Out is there already (name a new folder)"; exit 2 }
$parts = $Out -split '[\\/]'
foreach ($p in "Zomboid", "ZomboidBranch", "steamapps", "ProjectZomboid") {
    if ($parts -contains $p) { "refused: $Out lies in a folder named $p (never in the player's, the test game's or the game's own folders)"; exit 2 }
}
# (a link on the way could still lead there)
$up = Split-Path $Out -Parent
while ($up -and -not (Test-Path -LiteralPath $up)) { $up = Split-Path $up -Parent }
for ($d = $(if ($up) { Get-Item -LiteralPath $up -Force }); $d; $d = $d.Parent) {
    if ($d.LinkType) { "refused: $($d.FullName) is a link"; exit 2 }
}

$utf8 = [Text.UTF8Encoding]::new($false)
function Write-Lines([string]$path, [string[]]$lines) { [IO.File]::WriteAllText($path, ($lines -join "`r`n") + "`r`n", $utf8) }

Add-Type -AssemblyName System.Drawing
# a square in a folder's color with a lighter bar across it
function New-Picture([string]$path, [int]$size, [int]$n) {
    $hue = ($n * 47) % 360
    $c = 170; $x = [int]($c * (1 - [math]::Abs((($hue / 60) % 2) - 1)))
    $rgb = @(@($c, $x, 0), @($x, $c, 0), @(0, $c, $x), @(0, $x, $c), @($x, 0, $c), @($c, 0, $x))[[int][math]::Floor($hue / 60)]
    $bmp = [Drawing.Bitmap]::new($size, $size)
    $g = [Drawing.Graphics]::FromImage($bmp)
    $g.Clear([Drawing.Color]::FromArgb(40 + $rgb[0], 40 + $rgb[1], 40 + $rgb[2]))
    $b = [Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(235, 235, 225))
    $g.FillRectangle($b, [int]($size / 6), [int]($size * 0.42), [int]($size * 2 / 3), [math]::Max(2, [int]($size / 6)))
    $b.Dispose(); $g.Dispose()
    $bmp.Save($path, [Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
}

if ($Second) {
    $mod = Join-Path $Out "zqa_second"
    $lua = Join-Path $mod "42\media\lua\client"
    [IO.Directory]::CreateDirectory($lua) | Out-Null
    [IO.Directory]::CreateDirectory((Join-Path $mod "common")) | Out-Null
    New-Picture (Join-Path $mod "42\icon.png") 32 3
    Write-Lines (Join-Path $mod "42\mod.info") @("name=A second mod for the check", "id=zqa_second", "author=QA", "modversion=1.0", "versionMin=42.0", "icon=icon.png",
        "description=Goes on with QA's main menu check after the game has loaded its Lua again.")
    $code = @'
-- zqa_second.lua: made by ZeDUI/tools/qa/ow_many_mods.ps1 -Second. The second half of ow_menu.lua's last part (punch 315, S91):
-- new server settings with this mod picked, Next, the game's own reload of its Lua, and where the controller stands after it.
-- Does nothing unless ow_menu.lua left its word in zqa_ow_second.txt just before.
local FLAG, TAG = "zqa_ow_second.txt", "ow_menu"
local lines = {}
-- (42.23: each mod's files are its own, so the word ow_menu.lua left is in ZeD's storage; ZeD's own reader and writer go there)
local ZC = ZeD and ZeD.Compat
local rd = nil
if ZC and ZC.fileReader then rd = ZC.fileReader(FLAG) else rd = getFileReader(FLAG, false) end
if rd then
    local l = rd:readLine()
    while l ~= nil do lines[#lines + 1] = l; l = rd:readLine() end
    rd:close()
end
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = tonumber(lines[2] or "") or 0, fail = tonumber(lines[3] or "") or 0, name = tostring(lines[4]), stages = {}, si = 1, start = getTimestampMs() }
local P = { held = {}, dirs = {}, n = 0 }
local MM
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. (detail ~= nil and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function after(ms, fn) S.stages[#S.stages + 1] = { ms = ms, fn = fn } end
local function waitFor(cond, most, fn) S.stages[#S.stages + 1] = { ms = most, cond = cond, fn = fn or function() end } end
local function C(fn) return function(met) if not S.over then fn(met) end end end
local function win() return MM.root.srvWin end
local function where()
    local w = MM and MM.root and win()
    return "view " .. tostring(MM and MM.view) .. ", mode " .. tostring(w and w:mode()) .. ", on " .. tostring(w and w.focusId) .. ", question " .. tostring(w and w.confirm)
        .. (MM and MM.deskAt and (", the hand is on the " .. tostring(MM.deskAt)) or "")
end
-- the control the controller is on, when it is one that can be pressed and stands in sight (the window's own reckoning)
local function stop()
    local w = win()
    if MM.deskAt then return nil end
    for _, s in ipairs(w._specs or {}) do
        if s.id == w.focusId and not s.disabled and w:specRect(s) ~= nil then return s end
    end
    return nil
end
-- the stand-in controller, as in ow_menu.lua (the reload took that one away)
function P.up() P.held, P.dirs = {}, {} end
function P.on()
    for i = 0, 14 do
        local ok, b = pcall(JoypadButton.fromIndex, i)
        if ok and b ~= nil then P.n = i + 1; if b == Joypad.AButton then P.a = i end end
    end
    local c, jd = JoypadState.controllers[0], JoypadState.joypads[1]
    if not (c and jd) or c.joypad or not P.a then return false end
    local count, isDown, up, down, left, right, axis, ps = getButtonCount, JoypadButton.isButtonDown, isJoypadUp, isJoypadDown, isJoypadLeft, isJoypadRight,
        getControllerAxisValue, isPlaystationController
    local connected, pressed, was, active, menu = c.connected, c.pressed, c.wasPressed, jd.isActive, jd.inMainMenu
    getButtonCount = function(id) if id == 0 then return P.n end; return count(id) end
    JoypadButton.isButtonDown = function(id, i) if id == 0 then return P.held[i] == true end; return isDown(id, i) end
    isJoypadUp = function(id) if id == 0 then return P.dirs.up == true end; return up(id) end
    isJoypadDown = function(id) if id == 0 then return P.dirs.down == true end; return down(id) end
    isJoypadLeft = function(id) if id == 0 then return P.dirs.left == true end; return left(id) end
    isJoypadRight = function(id) if id == 0 then return P.dirs.right == true end; return right(id) end
    getControllerAxisValue = function(id, a) if id == 0 then return 0 end; return axis(id, a) end
    isPlaystationController = function(id) if id == 0 then return false end; return ps(id) end
    c.pressed, c.wasPressed = {}, {}
    for i = 0, P.n - 1 do c.pressed[i] = false end
    c.connected = true
    P.c = c
    P.off = function()
        P.up()
        c.connected = connected
        if jd.focus == MainScreen.instance then MainScreen.instance:onLoseJoypadFocus(jd) end
        jd.focus, jd.lastfocus = nil, nil
        jd:clearController()
        jd.inMainMenu = menu
        jd:setActive(active)
        c.pressed, c.wasPressed = pressed, was
        getButtonCount, JoypadButton.isButtonDown, isJoypadUp, isJoypadDown, isJoypadLeft, isJoypadRight = count, isDown, up, down, left, right
        getControllerAxisValue, isPlaystationController = axis, ps
    end
    return true
end

local function editUp()
    MM = ZeD and ZeD.MainMenu
    local m = MainScreen and MainScreen.instance
    return MM ~= nil and m ~= nil and MM.root ~= nil and MM.isUp(m) and not MM.waking and not MM.poweringOn() and not MM.powerOff and (m.delay or 0) <= 0
        and MM.root:isVisible() and MM.view == "srvset" and win() ~= nil and win():mode() == "edit" and #(win()._specs or {}) > 0
end
waitFor(editUp, 60000)
after(1500, function() end)
waitFor(editUp, 10000, function(met)
    local f = nil                                   -- (read once: a later reload finds nothing to do)
    if ZC and ZC.fileWriter then f = ZC.fileWriter(FLAG) else f = getFileWriter(FLAG, true, false) end
    f:write("\n")
    f:close()
    local pe = ServerSettingsScreen and ServerSettingsScreen.instance and ServerSettingsScreen.instance.pageEdit
    local st = pe and pe.settings
    local mods = st and st:getServerOptions():getOptionByName("Mods"):getValue()
    if not check(met and st ~= nil and st:getName() == S.name and tostring(mods):find("zqa_second", 1, true) ~= nil,
        "punch 315 after the reload the new server settings are open to edit, the second mod still picked", where() .. ", settings " .. tostring(st and st:getName()) .. ", mods '" .. tostring(mods) .. "'") then S.over = true; return end
    S.from = MM.gamepad()
    if not P.on() then S.over = true; check(false, "set-up: a stand-in controller after the reload (none may be in use)") end
end)
after(400, C(function()
    P.held[P.a] = true
    if P.c.joypad == nil then onJoypadActivate(0) end
end))
after(110, function() P.up() end)
after(700, C(function()
    local s = stop()
    S.at = win().focusId
    check(not S.from and MM.gamepad() and s ~= nil and MM.view == "srvset" and win():mode() == "edit" and not win().confirm,
        "punch 315 (S91) after the reload a controller's first A stands on a control of the server settings, in sight, and presses nothing", where())
end))
after(300, C(function()
    getCore():TakeFullScreenshot("zqa_ow_315_after.png")
    say("NOTE picture zqa_ow_315_after: the server settings to edit after the reload, the controller's mark seen on one of the page's own controls")
end))
after(2500, function() end)
for i, d in ipairs({ "down", "down", "up", "down" }) do
    after(80, C(function() P.dirs[d] = true end))
    after(90, function() P.up() end)
    after(250, C(function()
        local id = win().focusId
        if stop() and id ~= S.at then S.moved = (S.moved or 0) + 1 end
        S.way = (S.way or tostring(S.at)) .. " > " .. d .. " " .. (stop() and tostring(id) or ("lost (" .. where() .. ")"))
        S.lost = S.lost or stop() == nil
        S.at = id
    end))
end
after(60, C(function()
    check((S.moved or 0) >= 2 and not S.lost and win():mode() == "edit" and JoypadState.getMainMenuJoypad().focus == MainScreen.instance,
        "punch 315 (S91) from there the D-pad walks the page's controls, and the controller is never lost", S.way)
end))
S.tail = #S.stages + 1
after(60, function()
    if P.off then P.off() end
    say("VERDICT " .. (S.fail > 0 and ("FAIL " .. S.fail) or ("PASS " .. S.pass)))
    say("DONE")
end)

local tick
tick = function()
    local s = S.stages[S.si]
    if not s then Events.OnFETick.Remove(tick); return end
    local now = getTimestampMs()
    if not S.t0 then S.t0, S.n = now, 0 end
    S.n = S.n + 1
    local go, met = false, false
    if s.cond then
        local ok, r = pcall(s.cond)
        met = ok and r and true or false
        go = S.n >= 2 and (met or now - S.t0 >= s.ms)
    else
        go = now - S.t0 >= s.ms and S.n >= 3
    end
    if not go then return end
    S.si, S.t0 = S.si + 1, nil
    local ok, e = pcall(s.fn, met)
    if not ok then P.up(); S.over = true; check(false, "after the reload stage " .. (S.si - 1) .. " ran without an error", e) end
end
if lines[1] == "go" and getPlayer() == nil then
    say("NOTE the game has loaded its Lua again; the second mod goes on (" .. #S.stages .. " stages)")
    Events.OnFETick.Add(tick)
end
'@
    [IO.File]::WriteAllText((Join-Path $lua "zqa_second.lua"), $code.Replace("`r`n", "`n") + "`n", $utf8)
    $list = Join-Path $Out "ow_second_list.txt"
    Write-Lines $list @("# made by ow_many_mods.ps1 -Second: for ow_menu.txt, with -ModsOff", "zqa_second | $mod")
    "made: one mod"
    "list: $list"
    exit 0
}

$topics = "Vehicles", "Weapons", "Clothes", "Maps", "Farming", "Cooking", "Fishing", "Medical", "Building", "Furniture",
    "Radio", "Zombies", "Animals", "Traits", "Skills", "Books", "Music", "Weather", "Storage", "Tools",
    "Armor", "Backpacks", "Lighting", "Sounds", "Textures", "Hair", "Food", "Electrical", "Translations", "Libraries"   # (as TOPICS in ow_menu_many.lua)
$things = "extra", "overhaul", "expansion", "fixes", "rework", "pack", "tweaks", "additions"
$root = [IO.Directory]::CreateDirectory($Out).FullName
$pics = [IO.Directory]::CreateDirectory((Join-Path $root "_pictures")).FullName
for ($f = 0; $f -le $topics.Count; $f++) {
    New-Picture (Join-Path $pics "icon$f.png") 32 $f
    New-Picture (Join-Path $pics "poster$f.png") 256 $f
}
$list = [Collections.Generic.List[string]]::new()
$list.Add("# made by ow_many_mods.ps1: $Count mods that do nothing, for ow_menu_many.txt (mods on)")
$first = @{}; $inFolder = @{}; $k = 0
for ($i = 1; $i -le $Count; $i++) {
    $f = 0
    if ($i % 25 -ne 0) { $f = ($k % $topics.Count) + 1; $k++ }
    $id = "zqa_f{0:d2}_m{1:d4}" -f $f, $i
    $topic = $(if ($f) { $topics[$f - 1] } else { "Assorted" })
    $n = $inFolder[$f] = 1 + [int]$inFolder[$f]
    $lines = [Collections.Generic.List[string]]::new()
    $lines.Add(("name={0} {1} {2:d4}" -f $topic, $things[$i % $things.Count], $i))
    $lines.Add("id=$id")
    $lines.Add("author=QA")
    $lines.Add("modversion=1.$($i % 10)")
    $lines.Add("versionMin=42.0")
    $lines.Add("icon=icon.png")
    $lines.Add("poster=poster.png")
    $lines.Add("description=A made-up mod for QA's main menu checks, number $i of $Count. It does nothing in the game.")
    if ($f -and $n -eq 1) { $first[$f] = $id }
    elseif ($f -and $n % 10 -eq 0) { $lines.Add("require=\$($first[$f])") }
    $mod = Join-Path $root $id
    [IO.Directory]::CreateDirectory((Join-Path $mod "42")) | Out-Null
    Write-Lines (Join-Path $mod "42\mod.info") $lines
    [IO.File]::Copy((Join-Path $pics "icon$f.png"), (Join-Path $mod "42\icon.png"))
    [IO.File]::Copy((Join-Path $pics "poster$f.png"), (Join-Path $mod "42\poster.png"))
    $list.Add("$id | $mod")
}
$file = Join-Path $root "ow_many_list.txt"
Write-Lines $file $list
"made: $Count mods in $($topics.Count) folders and none"
"list: $file"
exit 0
