#Requires -Version 7.0
<#
.SYNOPSIS
    A main menu script with other mods on (Oct 25 2026: the Looks screen with
    Spongie's Character Customisation, zedqa_spncc_looks.lua).

.DESCRIPTION
    Writes mods/default.txt as -ModList plus ZeD_UI, sets ZeD's UI scale to 1.75x in
    Lua/ModOptions.ini, launches ProjectZomboid64.exe -debug (fullscreen, the
    director's options.ini), waits for "[ZeD.QA] bridge armed (main menu", runs
    -Script through the bridge until "ZEDQA <tag> DONE", quits to the desktop and
    puts default.txt, ModOptions.ini and the lock back. Refuses to start (exit 2)
    while the lock is busy or the game runs. Prints the script's ZEDQA lines.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$ModList,
    [Parameter(Mandatory)][string]$Script,
    [Parameter(Mandatory)][string]$Tag,
    [int]$TimeoutSec = 300,
    [int]$Width = 0,    # (Nov 2 2026) with -Height: a window of that size (pzlaunchwin.ps1 -MainMenu), ZeD's UI scale Auto,
    [int]$Height = 0,   #   the fullscreen options put back after (pzrestorewin.ps1); 0 = fullscreen at 1.75x as before
    [string]$Maps = "",   # (Oct 26 2026, compat round 3) a file of map folder names for default.txt's maps section (Muldraugh, KY added last)
    [switch]$NoZeD        # (Nov 28 2026, QA) no ZeD_UI in default.txt, the ZeD-off main menu: -ModList holds ZeDQAShim, whose
                          #   bridge arms at the main menu the same way (its own copy of ZeD's QA bridge)
)
$ErrorActionPreference = "Stop"
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$Z = "$($env:USERPROFILE)\Zomboid"
$Lua = Join-Path $Z "Lua"
$Lock = Join-Path $Lua "zedqa.lock"
$Default = Join-Path $Z "mods\default.txt"
$ModOptions = Join-Path $Lua "ModOptions.ini"
$Console = Join-Path $Z "console.txt"
$GameDir = "E:\Project Zomboid\SteamApps\common\ProjectZomboid"
function Write-T([string]$p, [string]$t) { [System.IO.File]::WriteAllText($p, $t, $Utf8NoBom) }
function Read-T([string]$p) { try { return [string](Get-Content -LiteralPath $p -Raw -ErrorAction Stop) } catch { return "" } }
function Log { return ((Read-T $Console) -replace "`0", "") }
function Running { return [bool](Get-Process ProjectZomboid64 -ErrorAction SilentlyContinue) }
function Bump {
    $c = Join-Path $Lua "zedqa.counter"
    [long]$n = 9999; $t = Read-T $c; if ($t.Trim() -match '^\d+$') { $n = [long]$t.Trim() }
    $n++; Write-T $c "$n"; Write-T (Join-Path $Lua "zedqa.go") "$n"
}

if ((Read-T $Lock) -match '^busy') { Write-Output "not starting: the lock is busy"; exit 2 }
if (Running) { Write-Output "not starting: the game is running"; exit 2 }
Write-T $Lock "busy"
$keepDefault = Read-T $Default
$keepOptions = Read-T $ModOptions
$keepAuto = Read-T (Join-Path $Lua "zedqa.autoload")
# (Nov 19 2026, QA: the folder color checks and the report's Mods picture write the director's ModFolders.cfg and
# ZeD_folder_colors.txt: both kept as bytes and put back after, or removed when they were not there)
$keepFiles = @{}
foreach ($n in @("ModFolders.cfg", "ZeD_folder_colors.txt")) {
    $f = Join-Path $Lua $n
    $keepFiles[$n] = $(if (Test-Path -LiteralPath $f) { [IO.File]::ReadAllBytes($f) } else { $null })
}
$ModStores = @((Join-Path $Z "mod_storage\zed_ui"), (Join-Path $Z "mod_storage\zedqashim"))
$keepStores = @{}
try {
    # (Dec 4 2026, QA: on 42.23 a mod's file writes land in Zomboid/mod_storage/<mod id>/ and shadow the mod's later
    # reads of the same name, while the game reads Zomboid/Lua. The menu scripts put the game's ModOptions.ini back with
    # such a write, so each menu run left a copy in mod_storage\zed_ui, and the release test after them read it:
    # rt_system's "a changed setting is written to ModOptions.ini" failed "file 1, want 2" (Nov 30 and Dec 4). As
    # zedqa_run.ps1 does, the folders are now kept as found and put back after the run (what the run wrote there
    # removed), and a ModOptions.ini copy found there first is moved aside into Zomboid/zed_backups (ZeD never writes
    # one; it only reads the game's). Inside the try, so the finally always frees the lock.)
    $staleMo = Join-Path $Z "mod_storage\zed_ui\ModOptions.ini"
    if (Test-Path -LiteralPath $staleMo) {
        $bk = Join-Path $Z "zed_backups"; New-Item -ItemType Directory -Force $bk | Out-Null
        $to = Join-Path $bk ("mod_storage_zed_ui_ModOptions_" + (Get-Item -LiteralPath $staleMo).LastWriteTime.ToString("yyyyMMdd_HHmmss") + ".ini")
        Move-Item -LiteralPath $staleMo -Destination $to -Force
        Write-Output "a stale ModOptions.ini copy in mod_storage\zed_ui (QA's; it shadows the game's file on 42.23) moved aside to zed_backups\$(Split-Path $to -Leaf)"
    }
    foreach ($ms in $ModStores) {
        $was = @{}
        if (Test-Path -LiteralPath $ms) { Get-ChildItem -LiteralPath $ms -File | ForEach-Object { $was[$_.Name] = [IO.File]::ReadAllBytes($_.FullName) } }
        $keepStores[$ms] = $was
    }
    $mapLines = ""
    if ($Maps) { $mapLines = ((@(Get-Content $Maps | ForEach-Object { $_.Trim() } | Where-Object { $_ }) + @("Muldraugh, KY") | ForEach-Object { "    map = $_," }) -join "`r`n") + "`r`n" }
    $ids = @(Get-Content $ModList | ForEach-Object { $_.Trim() } | Where-Object { $_ -and $_ -ne "ZeD_UI" })
    if (-not $NoZeD) { $ids += @("ZeD_UI") }
    Write-T $Default ("VERSION = 1,`r`n`r`nmods`r`n{`r`n" + (($ids | ForEach-Object { "    mod = $_," }) -join "`r`n") + "`r`n}`r`n`r`nmaps`r`n{`r`n" + $mapLines + "}`r`n")
    $lines = @(($keepOptions -split "\r?\n") | Where-Object { $_ -ne "" -and $_ -notmatch '\|ZeD_UI\|uiScale\|' })
    if ($Width -le 0) { $lines += "combobox|ZeD_UI|uiScale|7" }   # (windowed: no line, ZeD's Auto)
    Write-T $ModOptions (($lines -join "`r`n") + "`r`n")
    Write-T (Join-Path $Lua "zedqa.autoload") "0"
    if ($Width -gt 0) {
        # (Nov 21 2026: the window launch also takes -NoSteam when ZEDQA_NOSTEAM is set, as the fullscreen launch below
        # does: without it the game came up with Steam, never entered the main menu and the bridge never armed)
        $out = $(if ($env:ZEDQA_NOSTEAM) { (& (Join-Path $PSScriptRoot "pzlaunchwin.ps1") -MainMenu -NoSteam -Width $Width -Height $Height 2>&1 | Out-String).Trim() }
                 else { (& (Join-Path $PSScriptRoot "pzlaunchwin.ps1") -MainMenu -Width $Width -Height $Height 2>&1 | Out-String).Trim() })
        Write-Output "pzlaunchwin.ps1: $out"
    } else {
        Start-Process -FilePath (Join-Path $GameDir "ProjectZomboid64.exe") -ArgumentList $(if ($env:ZEDQA_NOSTEAM) { "-debug -nosteam" } else { "-debug" }) -WorkingDirectory $GameDir | Out-Null
    }
    Start-Sleep -Seconds 10
    $t0 = Get-Date
    while (-not ((Log) -match '\[ZeD\.QA\] bridge armed \(main menu')) {
        if (-not (Running)) { throw "the game closed while loading" }
        if (((Get-Date) - $t0).TotalSeconds -gt 600) { throw "the bridge never armed at the main menu" }
        Start-Sleep -Seconds 2
    }
    Start-Sleep -Seconds 5
    Copy-Item -LiteralPath $Script -Destination (Join-Path $Lua "zedqa.lua") -Force
    Bump
    $t0 = Get-Date
    while (-not ((Log) -match "ZEDQA $Tag DONE")) {
        if (-not (Running)) { throw "the game closed during the script" }
        if (((Get-Date) - $t0).TotalSeconds -gt $TimeoutSec) { Write-Output "TIMEOUT"; break }
        Start-Sleep -Seconds 2
    }
    (Log) -split "\r?\n" | Where-Object { $_ -match "ZEDQA $Tag " } | ForEach-Object { ($_ -replace '^.*?ZEDQA ', 'ZEDQA ') }
}
finally {
    if (Running) {
        # (Dec 9 2026, 42.23 RC3, punch 308: the game refuses MainScreen's quit when this script (a mod file) is on the
        # stack, so on 42.23 the game runs its own quit through ZeD.GameCall; a load already under way (Play) quits by
        # getCore():quit(), which the game lets mods call)
        Write-T (Join-Path $Lua "zedqa.lua") "local GC = ZeD and ZeD.GameCall; local m = MainScreen and MainScreen.instance; if GC and GC.needed() and m and m:isVisible() and m.quitToDesktop then GC.call(m, MainScreen.quitToDesktop) elseif GC and GC.needed() then getCore():quit() elseif m and m.quitToDesktop then m:quitToDesktop() else getCore():quitToDesktop() end"
        Bump
        for ($i = 0; $i -lt 60 -and (Running); $i++) { Start-Sleep -Seconds 2 }
    }
    if ($Width -gt 0 -and -not (Running)) { $r = (& (Join-Path $PSScriptRoot "pzrestorewin.ps1") 2>&1 | Out-String).Trim(); Write-Output "pzrestorewin.ps1: $r" }
    if (Running) { Write-Output "the game is still running: default.txt and ModOptions.ini NOT put back" }
    else {
        Write-T $Default $keepDefault; Write-T $ModOptions $keepOptions; Write-T (Join-Path $Lua "zedqa.autoload") $keepAuto
        Write-Output "default.txt, ModOptions.ini and autoload put back"
        foreach ($n in $keepFiles.Keys) {
            $f = Join-Path $Lua $n
            if ($null -eq $keepFiles[$n]) { if (Test-Path -LiteralPath $f) { Remove-Item -LiteralPath $f -Force; Write-Output "$n removed (not there before)" } }
            else {
                $now = $(if (Test-Path -LiteralPath $f) { [IO.File]::ReadAllBytes($f) } else { $null })
                if (-not ($now -and [Convert]::ToBase64String($now) -eq [Convert]::ToBase64String($keepFiles[$n]))) { [IO.File]::WriteAllBytes($f, $keepFiles[$n]); Write-Output "$n put back byte for byte" }
            }
        }
        foreach ($ms in $ModStores) {
            $was = $keepStores[$ms]
            if ($null -eq $was -or -not (Test-Path -LiteralPath $ms)) { continue }
            $gone = 0; $back = 0
            Get-ChildItem -LiteralPath $ms -File | ForEach-Object { if (-not $was.ContainsKey($_.Name)) { Remove-Item -LiteralPath $_.FullName -Force; $gone++ } }
            foreach ($k in $was.Keys) {
                $q = Join-Path $ms $k
                $now = $null
                if (Test-Path -LiteralPath $q) { $now = [IO.File]::ReadAllBytes($q) }
                $same = ($null -ne $now) -and ($now.Length -eq $was[$k].Length) -and ([Convert]::ToBase64String($now) -eq [Convert]::ToBase64String($was[$k]))
                if (-not $same) { [IO.File]::WriteAllBytes($q, $was[$k]); $back++ }
            }
            if ($gone -or $back) { Write-Output "mod_storage\$(Split-Path $ms -Leaf) put back as found ($gone written by the run removed, $back restored)" }
        }
    }
    Write-T $Lock "free"
}
