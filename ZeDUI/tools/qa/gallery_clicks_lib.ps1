# ZeDUI/tools/qa/gallery_clicks_lib.ps1  (Dec 5 2026, QA): helpers for the moving gallery pictures of common tasks.
# Dot-source it while the game is open on Saves/Sandbox/ZeD-Shots-Clicks (gallery_clicks_keep.txt, -KeepOpen):
#   . ZeDUI/tools/qa/gallery_clicks_lib.ps1
#   Clk-Lua 'say("hi")'                  run Lua through the bridge; returns its "ZEDQA clk <go>" lines
#   Clk-Front; Clk-Move 1200 900; Clk-RClick; Clk-LClick
#   Clk-Shot "clk_eat_01"                a 4K picture (Zomboid/Screenshots/clk_eat_01.png) of what the game draws now
# The real pointer is what the game reads for hovers, so it is moved for real; the game's pictures never show the
# pointer itself (the OS draws it), so every step is written to a timeline (Clk-Note) and the pointer is drawn later.
$Z = "$env:USERPROFILE\Zomboid"; $ClkLua = "$Z\Lua"; $ClkLog = "$Z\console.txt"; $ClkShots = "$Z\Screenshots"
Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
public static class ClkInput {
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, UIntPtr e);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
}
"@ -ErrorAction SilentlyContinue
[void][ClkInput]::SetProcessDPIAware()

function Clk-LogText { ((Get-Content $ClkLog -Raw -ErrorAction SilentlyContinue) -replace "`0", "") }
function Clk-NextGo {
    $cf = Join-Path $ClkLua "zedqa.counter"; $gf = Join-Path $ClkLua "zedqa.go"
    [long]$n = 9999
    $t = Get-Content $cf -Raw -ErrorAction SilentlyContinue
    if ($t -and $t.Trim() -match '^\d+$') { $n = [long]$t.Trim() }
    $cur = Get-Content $gf -Raw -ErrorAction SilentlyContinue
    if ($cur -and $cur.Trim() -match '^\d+$' -and [long]$cur.Trim() -ge $n) { $n = [long]$cur.Trim() }
    $n++
    Set-Content -Path $cf -Value "$n" -NoNewline
    return $n
}
$ClkPrelude = 'local G = "__GO__"; local function say(s) print("ZEDQA clk " .. G .. " " .. tostring(s)) end; local p = getPlayer(); local pn = 0; local function later(n, fn) local k = 0; local function f() k = k + 1; if k >= n then Events.OnTick.Remove(f); local ok, e = pcall(fn); if not ok then say("ERR " .. tostring(e)); say("END") end end end; Events.OnTick.Add(f) end; '
# Runs $code in the game. The code must print say("END") when it is done (at once, or later through later()).
function Clk-Lua([string]$code, [int]$sec = 30) {
    $n = Clk-NextGo
    $body = ($ClkPrelude -replace "__GO__", "$n") + "local ok, e = pcall(function() " + $code + " end); if not ok then say('ERR ' .. tostring(e)); say('END') end"
    if ($code -cnotmatch 'say\(.END.\)') { $body += "; say('END')" }
    [IO.File]::WriteAllText((Join-Path $ClkLua "zedqa.lua"), $body)
    Set-Content -Path (Join-Path $ClkLua "zedqa.go") -Value "$n`n" -NoNewline
    $pat = "ZEDQA clk $n END"
    for ($i = 0; $i -lt $sec * 5; $i++) {
        Start-Sleep -Milliseconds 200
        $t = Clk-LogText
        if ($t.Contains($pat)) { break }
    }
    $lines = ($t -split "`r?`n") | Where-Object { $_ -match "ZEDQA clk $n " -and $_ -notmatch " END$" } | ForEach-Object { $_.Substring($_.IndexOf("ZEDQA clk $n ") + ("ZEDQA clk $n ").Length) }
    if (-not $t.Contains($pat)) { $lines += "(no END after $sec s)" }
    return $lines
}
function Clk-Front { & "$PSScriptRoot\pzfront.ps1" }
function Clk-Move([int]$x, [int]$y) { [void][ClkInput]::SetCursorPos($x, $y) }
# a glide from where the pointer is to x, y in steps (hovers along the way happen as they would)
function Clk-Glide([int]$x0, [int]$y0, [int]$x, [int]$y, [int]$ms = 300) {
    $n = [Math]::Max(4, [int]($ms / 25))
    for ($i = 1; $i -le $n; $i++) { $t = $i / $n; $e = $t * $t * (3 - 2 * $t); [void][ClkInput]::SetCursorPos([int]($x0 + ($x - $x0) * $e), [int]($y0 + ($y - $y0) * $e)); Start-Sleep -Milliseconds 25 }
}
function Clk-RClick { [ClkInput]::mouse_event(0x8, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 90; [ClkInput]::mouse_event(0x10, 0, 0, 0, [UIntPtr]::Zero) }
function Clk-LClick { [ClkInput]::mouse_event(0x2, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 90; [ClkInput]::mouse_event(0x4, 0, 0, 0, [UIntPtr]::Zero) }
# a 4K picture of the frame the game draws next; waits for the file
function Clk-Shot([string]$name) {
    $f = Join-Path $ClkShots "$name.png"; $raw = Join-Path $ClkShots $name   # (the game writes it with no extension)
    foreach ($g in $f, $raw) { if (Test-Path $g) { Remove-Item $g -Force } }
    $r = Clk-Lua ("getCore():TakeFullScreenshot('" + $name + "'); say('shot " + $name + "')")
    for ($i = 0; $i -lt 50 -and -not (Test-Path $raw); $i++) { Start-Sleep -Milliseconds 200 }
    Start-Sleep -Milliseconds 600
    if (Test-Path $raw) { Move-Item $raw $f -Force }
    if (Test-Path $f) { return "shot $name" } else { return "NO PICTURE $name ($r)" }
}
# brings the game forward only when it is not already the front window (pzfront's Alt tap is left out when it is)
function Clk-FrontIfNeeded {
    $g = Get-Process ProjectZomboid64 -ErrorAction SilentlyContinue | Select-Object -First 1
    $fpid = [uint32]0; [void][ClkInput]::GetWindowThreadProcessId([ClkInput]::GetForegroundWindow(), [ref]$fpid)
    if ($g -and $fpid -eq $g.Id) { return "front already" } else { return (Clk-Front) }
}
# pictures while Jon's timed action runs, one after another (each 4K picture stalls the game about 1.5 s), until the
# queue is empty; each line says the action, its length in ticks and how far along it is
function Clk-ActionShots([string]$prefix, [int]$from, [int]$max = 20) {
    for ($k = $from; $k -le $max; $k++) {
        $name = "{0}_{1:d2}" -f $prefix, $k
        $f = "$ClkShots\$name"; if (Test-Path $f) { Remove-Item $f }
        $r = Clk-Lua ("local q = ISTimedActionQueue.getTimedActionQueue(p); local a = q and q.queue and q.queue[1]; local d = a and a.action and a.action:getJobDelta(); getCore():TakeFullScreenshot('" + $name + "'); say('action ' .. tostring(a and a.Type) .. ' max ' .. tostring(a and a.maxTime) .. ' delta ' .. tostring(d))")
        for ($i = 0; $i -lt 40 -and -not (Test-Path $f); $i++) { Start-Sleep -Milliseconds 150 }
        Start-Sleep -Milliseconds 300; if (Test-Path $f) { Move-Item $f "$f.png" -Force }
        "$name $r"
        if ("$r" -match "action nil") { break }
    }
}
# (Dec 5 2026, punch 289) each window's drawer as the game has it now: the window's left and width, the drawer's
# mode, open and width, the card's item and the card overlay's width (the last ZeD_Panel child by ID). BLANK: the
# drawer is open in item mode with no card on it, the look punch 289 removes.
$ClkStateLua = 'local function one(tag, w) if not w then say(tag .. " none") return end; local ov = w._itemDrawerPanel; local cv = w._itemCard and w._itemCard:isVisible(); local ow = (ov and ov:isVisible() and cv) and ov:getWidth() or 0; local it = w._drawerItem; local blank = w._drawerOpen and w._drawerMode == "item" and (w._drawerEffW or 0) > 0 and (it == nil or ow == 0); say(tag .. " x " .. math.floor(w:getX()) .. " w " .. math.floor(w:getWidth()) .. " mode " .. tostring(w._drawerMode) .. " open " .. tostring(w._drawerOpen) .. " drawerW " .. tostring(w._drawerEffW) .. " card " .. tostring(it and it:getName()) .. " cardW " .. math.floor(ow) .. (blank and " BLANK" or "") .. " drag " .. tostring(ISMouseDrag.dragging ~= nil)) end; one("char", ZeD_CharacterWindow.getWindow()); one("world", ZeD_WorldWindow.getWindow())'
function Clk-State { Clk-Lua $ClkStateLua }
# (Dec 5 2026, punch 290) every right-click menu on screen now: ZeD's lists and the game's menus, by type
function Clk-Menus {
    Clk-Lua 'local ui = UIManager.getUI(); local n = {}; for i = 0, ui:size() - 1 do local e = ui:get(i); local t = e and e:getTable(); if t and e:isVisible() and (t.Type == "ZeD_ContextList" or t.Type == "ISContextMenu") then table.insert(n, t.Type .. "(" .. tostring(t.title or (t.options and t.options[1] and t.options[1].name) or "") .. ")") end end; say("menus " .. #n .. " " .. table.concat(n, ", ")); say("mark " .. tostring(ZeD._dragCancelRight))'
}
# (Dec 5 2026, Lark's admin report) a real key press by its Windows key code (0x4D M, 0x1B Escape, 0x09 Tab)
Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
public static class ClkKeys { [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint f, UIntPtr e); }
"@ -ErrorAction SilentlyContinue
function Clk-Key([byte]$vk) { [ClkKeys]::keybd_event($vk, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 80; [ClkKeys]::keybd_event($vk, 0, 2, [UIntPtr]::Zero); Start-Sleep -Milliseconds 400 }
function Clk-RClickAt([int]$x, [int]$y) { Clk-Move ($x + $script:ClkOX) ($y + $script:ClkOY); Start-Sleep -Milliseconds 200; Clk-RClick; Start-Sleep -Milliseconds 500 }
# every item row in both lists, "char|world <name> x,y" (the row's middle, game coordinates)
function Clk-Rows {
    Clk-Lua 'for _, e in ipairs({{"char", ZeD_CharacterWindow.getWindow()}, {"world", ZeD_WorldWindow.getWindow()}}) do local c = e[2] and e[2]._contentPanel; for _, z in ipairs((c and c._hitZones) or {}) do local id = z.id; if type(id) ~= "string" and id.getName then say(e[1] .. " " .. id:getName() .. " " .. math.floor(c:getAbsoluteX() + z.x + z.w / 2) .. "," .. math.floor(c:getAbsoluteY() + z.y + z.h / 2) .. " w " .. math.floor(z.w)) end end end'
}
# the game's client area's top left on the desktop (0,0 fullscreen; the window's corner when windowed), for Clk-Move
$script:ClkOX = 0; $script:ClkOY = 0
Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
public static class ClkWin { [StructLayout(LayoutKind.Sequential)] public struct P { public int X; public int Y; }
  [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref P p); }
"@ -ErrorAction SilentlyContinue
function Clk-Origin {
    $g = Get-Process ProjectZomboid64 -ErrorAction SilentlyContinue | Select-Object -First 1
    $pt = New-Object ClkWin+P; if ($g) { [void][ClkWin]::ClientToScreen($g.MainWindowHandle, [ref]$pt) }
    $script:ClkOX = $pt.X; $script:ClkOY = $pt.Y; return "origin $($pt.X),$($pt.Y)"
}
# a press, a drag along a few points and a release, in game coordinates (Clk-Origin added); $mid runs while held
function Clk-Drag([int]$x0, [int]$y0, [int]$x1, [int]$y1, [scriptblock]$mid = $null) {
    $ox = $script:ClkOX; $oy = $script:ClkOY
    Clk-Move ($x0 + $ox) ($y0 + $oy); Start-Sleep -Milliseconds 250
    [ClkInput]::mouse_event(0x2, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 150
    Clk-Glide ($x0 + $ox) ($y0 + $oy) ($x1 + $ox) ($y1 + $oy) 500; Start-Sleep -Milliseconds 300
    if ($mid) { & $mid }
    [ClkInput]::mouse_event(0x4, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 400
}
# a left click in game coordinates (Clk-Origin added)
function Clk-ClickAt([int]$x, [int]$y) { Clk-Move ($x + $script:ClkOX) ($y + $script:ClkOY); Start-Sleep -Milliseconds 200; Clk-LClick; Start-Sleep -Milliseconds 400 }
# the clip's pictures into Screenshots/gallery_clicks/<clip>/raw as 01.png, 02.png ...
function Clk-File([string]$prefix, [string]$clip) {
    $d = "$env:USERPROFILE\Zomboid\Screenshots\gallery_clicks\$clip\raw"; New-Item -ItemType Directory -Force $d | Out-Null
    Remove-Item "$d\*.png" -ErrorAction SilentlyContinue
    Get-ChildItem "$ClkShots\$($prefix)_??.png" | ForEach-Object { Move-Item $_.FullName (Join-Path $d ($_.Name -replace "^$($prefix)_", '')) -Force }
    return ((Get-ChildItem $d).Name -join " ")
}
