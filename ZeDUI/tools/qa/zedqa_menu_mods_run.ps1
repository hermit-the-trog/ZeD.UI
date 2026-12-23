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
    puts back what it changed (default.txt, ModOptions.ini and the rest, kept in
    Zomboid\Lua as zedqa_keep_* until then, so a killed run is mended by the next).
    Prints the script's ZEDQA lines. Exit 0 the script said DONE and no FAIL, 1 not,
    2 not started (the lock is busy or the game runs).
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
$Z = $(if ($env:ZEDQA_ZDIR) { $env:ZEDQA_ZDIR } else { "$($env:USERPROFILE)\Zomboid" })   # (Dec 22 2026: another game folder, stage_branch_run.ps1 -Menu)
$LuaDir = Join-Path $Z "Lua"
$LockFile = "$($env:USERPROFILE)\Zomboid\Lua\zedqa.lock"   # (the one lock there is, whatever the folder)
. (Join-Path $PSScriptRoot "zedqa_lib.ps1")
$Default = Join-Path $Z "mods\default.txt"
$ModOptions = Join-Path $LuaDir "ModOptions.ini"
$AutoFile = Join-Path $LuaDir "zedqa.autoload"
$GameDir = "E:\Project Zomboid\SteamApps\common\ProjectZomboid"
function Log { return (Read-FreshConsole $mark) }
function Bump {
    $c = Join-Path $LuaDir "zedqa.counter"
    [long]$n = 9999; $t = ([string](Read-Text $c)).Trim(); if ($t -match '^\d+$') { $n = [long]$t }
    $n++; Write-Text $c "$n"; Write-Text (Join-Path $LuaDir "zedqa.go") "$n"
}

if (Test-GameRunning) { Write-Output "not starting: the game is running"; exit 2 }
$held = Enter-Lock "zedqa_menu_mods_run.ps1"
if ($held) { Write-Output "not starting: $LockFile says $held"; exit 2 }
$code = 1; $launched = $false
# what this changes of the director's, or lets a script change (Nov 19 2026, QA: the folder color checks and the report's Mods
# picture write ModFolders.cfg and ZeD_folder_colors.txt)
$kept = @($Default, $ModOptions, $AutoFile, (Join-Path $LuaDir "ModFolders.cfg"), (Join-Path $LuaDir "ZeD_folder_colors.txt"), (Join-Path $LuaDir "keysB42.ini"))   # (the keys: fm_menu.lua sets one on the keyboard map)
try {
    Restore-Left
    foreach ($f in $kept) { Save-Kept $f }
    Save-ModStore   # (Dec 4 2026, QA: each menu run left a ModOptions.ini in mod_storage\zed_ui, and the release test after it read that one)
    $mapLines = ""
    if ($Maps) { $mapLines = ((@(Get-Content $Maps | ForEach-Object { $_.Trim() } | Where-Object { $_ }) + @("Muldraugh, KY") | ForEach-Object { "    map = $_," }) -join "`r`n") + "`r`n" }
    $ids = @(Get-Content $ModList | ForEach-Object { $_.Trim() } | Where-Object { $_ -and $_ -ne "ZeD_UI" })
    if (-not $NoZeD) { $ids += @("ZeD_UI") }
    Write-Text $Default ("VERSION = 1,`r`n`r`nmods`r`n{`r`n" + (($ids | ForEach-Object { "    mod = $_," }) -join "`r`n") + "`r`n}`r`n`r`nmaps`r`n{`r`n" + $mapLines + "}`r`n")
    $lines = @((([string](Read-Text $ModOptions)) -split "\r?\n") | Where-Object { $_ -ne "" -and $_ -notmatch '\|ZeD_UI\|uiScale\|' })
    if ($Width -le 0) { $lines += "combobox|ZeD_UI|uiScale|7" }   # (windowed: no line, ZeD's Auto)
    Write-Text $ModOptions (($lines -join "`r`n") + "`r`n")
    Write-Text $AutoFile "0"
    $mark = Get-ConsoleMark (Join-Path $Z "console.txt")   # (the last session's console says "armed" too, for the first seconds)
    $launched = $true
    if ($Width -gt 0) {
        # (Nov 21 2026: the window launch also takes -NoSteam when ZEDQA_NOSTEAM is set, as the fullscreen launch below
        # does: without it the game came up with Steam, never entered the main menu and the bridge never armed)
        $out = $(if ($env:ZEDQA_NOSTEAM) { (& (Join-Path $PSScriptRoot "pzlaunchwin.ps1") -MainMenu -NoSteam -Width $Width -Height $Height 2>&1 | Out-String).Trim() }
                 else { (& (Join-Path $PSScriptRoot "pzlaunchwin.ps1") -MainMenu -Width $Width -Height $Height 2>&1 | Out-String).Trim() })
        Write-Output "pzlaunchwin.ps1: $out"
        if ($LASTEXITCODE -ne 0) { throw "the game did not finish loading" }
    } else {
        Start-Process -FilePath (Join-Path $GameDir "ProjectZomboid64.exe") -ArgumentList ("-debug" + $(if ($env:ZEDQA_NOSTEAM) { " -nosteam" }) + $(if ($env:ZEDQA_ZDIR) { " -cachedir=$Z" })) -WorkingDirectory $GameDir | Out-Null
    }
    Start-Sleep -Seconds 10
    $t0 = Get-Date
    while (-not ((Log) -match '\[ZeD\.QA\] bridge armed \(main menu')) {
        if (-not (Test-GameAlive)) { throw "the game closed while loading" }
        if (((Get-Date) - $t0).TotalSeconds -gt 600) { throw "the bridge never armed at the main menu" }
        Start-Sleep -Seconds 2
    }
    Start-Sleep -Seconds 5
    Copy-Item -LiteralPath $Script -Destination (Join-Path $LuaDir "zedqa.lua") -Force
    Bump
    $t0 = Get-Date
    $code = 0
    while (-not ((Log) -match "ZEDQA $Tag DONE")) {
        if (-not (Test-GameAlive)) { throw "the game closed during the script" }
        if (((Get-Date) - $t0).TotalSeconds -gt $TimeoutSec) { Write-Output "TIMEOUT"; $code = 1; break }
        Start-Sleep -Seconds 2
    }
    $said = @((Log) -split "\r?\n" | Where-Object { $_ -match "ZEDQA $Tag " } | ForEach-Object { ($_ -replace '^.*?ZEDQA ', 'ZEDQA ') })
    $said
    if (@($said -cmatch "^ZEDQA $Tag\s+(VERDICT )?FAIL\b").Count) { $code = 1 }
}
catch { $code = 1; Write-Output "stopped: $($_.Exception.Message)" }
finally {
    if ($launched -and (Test-GameRunning)) {
        # (Dec 9 2026, 42.23 RC3, punch 308: the game refuses MainScreen's quit when this script (a mod file) is on the
        # stack, so on 42.23 the game runs its own quit through ZeD.GameCall; a load already under way (Play) quits by
        # getCore():quit(), which the game lets mods call)
        Write-Text (Join-Path $LuaDir "zedqa.lua") "local GC = ZeD and ZeD.GameCall; local m = MainScreen and MainScreen.instance; if GC and GC.needed() and m and m:isVisible() and m.quitToDesktop then GC.call(m, MainScreen.quitToDesktop) elseif GC and GC.needed() then getCore():quit() elseif m and m.quitToDesktop then m:quitToDesktop() else getCore():quitToDesktop() end"
        Bump
        for ($i = 0; $i -lt 60 -and (Test-GameAlive); $i++) { Start-Sleep -Seconds 2 }
    }
    if ($Width -gt 0 -and -not (Test-GameRunning)) { $r = (& (Join-Path $PSScriptRoot "pzrestorewin.ps1") 2>&1 | Out-String).Trim(); Write-Output "pzrestorewin.ps1: $r" }
    if (Test-GameRunning) { Write-Output "the game is still running: default.txt, ModOptions.ini and the rest come back at the start of the next run (Lua\zedqa_keep_*)" }
    else {
        foreach ($f in $kept) { Invoke-PutBack (Split-Path $f -Leaf) { Restore-Kept $f } }
        Restore-ModStore
        Write-Output "default.txt, ModOptions.ini and autoload put back"
    }
    Exit-Lock "zedqa_menu_mods_run.ps1"
}
exit $code
