#Requires -Version 7.0
# ZeDUI/tools/qa/v12_run.ps1  (Dec 10 2026, QA): 1.2 (wt/v12, branch bridges-12) in the game with a set of mods, from a
# game folder of its own (-cachedir %USERPROFILE%\ZomboidV12), so neither the shared checkout, the real Zomboid folder nor
# a save of his is touched. The mods come from SteamCMD's downloads (v12_sets.json, written by v12_sets.py); the set
# "none" is ZeD alone. Each set is its own start of the game, one after another; a report a set.
#   pwsh -File v12_run.ps1 -List                 the sets, biggest question first, with the size to copy
#   pwsh -File v12_run.ps1 -Set none -Dry        everything but the game: the folder is made and the scripts are checked
#   pwsh -File v12_run.ps1 -Set none,rows,map    run them
# Needs: the director's go, no game running, the lock free.
param(
    [string]$Set = "",
    [switch]$List, [switch]$Dry,
    [switch]$ZeDFirst,                    # ZeD before the mods in the list (else after)
    [string]$Mode = "fullscreen4k",
    [int]$Width = 0, [int]$Height = 0,    # windowed only
    [string]$Wt = "$($env:USERPROFILE)\Zomboid\wt\v12",
    [string]$Ref = "HEAD"                 # which commit of it
)
$ErrorActionPreference = "Stop"
$Qa = $PSScriptRoot
$Z = "$($env:USERPROFILE)\Zomboid"
$Stg = "$($env:USERPROFILE)\ZomboidV12"
$Mark = "$Stg\made_by_v12_run.txt"
$Lock = "$Z\Lua\zedqa.lock"
$Utf8 = New-Object System.Text.UTF8Encoding($false)
$Sets = Get-Content "$Qa\v12_sets.json" -Raw | ConvertFrom-Json -AsHashtable
$Order = @("none", "rows", "storage", "carts", "dashes", "dashes2", "dashes3", "power", "map", "dash", "craft", "practice", "stations",
    "guns", "cards", "menus", "body", "exercise", "words", "words2", "moodles", "wear", "horse", "media", "hud", "bind")

function Get-SetOf([string]$n) {
    if ($n -eq "none") { return @{ what = "no other mod"; checks = "16 to 19"; mods = @(); folders = @{} } }
    if (-not $Sets.ContainsKey($n)) { throw "no set '$n'; the sets: $($Order -join ', ')" }
    return $Sets[$n]
}
if ($List) {
    foreach ($n in $Order) {
        $s = Get-SetOf $n
        $mb = 0
        foreach ($f in $s.folders.Values) { $mb += (Get-ChildItem $f -Recurse -File | Measure-Object Length -Sum).Sum / 1MB }
        "{0,-9} {1,5:N0} MB  {2}: {3}" -f $n, $mb, $s.what, ($s.mods -join ", ")
    }
    exit 0
}
if (-not $Set) { "say -Set <names> or -List"; exit 1 }
$names = @($Set -split "," | ForEach-Object { $_.Trim() } | Where-Object { $_ })
foreach ($n in $names) { [void](Get-SetOf $n) }
if (Get-Process ProjectZomboid64 -ErrorAction SilentlyContinue) { "a game is running: not started"; exit 1 }
if (-not $Dry -and (Test-Path $Lock) -and ((Get-Content $Lock -Raw).Trim() -ne "free")) { "the lock reads busy: not started"; exit 1 }
$commit = (git -C $Wt rev-parse --short $Ref).Trim()

function Clear-Stage {
    if (-not (Test-Path $Stg)) { return }
    # (only a folder this script made, and to the Recycle Bin)
    if (-not (Test-Path $Mark)) { throw "$Stg is there and this script did not make it: left alone" }
    Add-Type -AssemblyName Microsoft.VisualBasic
    [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory($Stg, 'OnlyErrorDialogs', 'SendToRecycleBin')
}
function New-Stage([string]$n, $s) {
    Clear-Stage
    foreach ($d in "mods\ZeD-UI\common", "Lua", "Saves\Sandbox", "Screenshots", "qa") { New-Item -ItemType Directory -Force "$Stg\$d" | Out-Null }
    [IO.File]::WriteAllText($Mark, "v12_run.ps1, set $n, ZeD $commit", $Utf8)
    # 1.2 as committed (Build may be in the middle of an edit in the worktree)
    git -C $Wt archive -o "$Stg\zed.tar" $Ref 42
    & "$env:SystemRoot\System32\tar.exe" -xf "$Stg\zed.tar" -C "$Stg\mods\ZeD-UI"
    if (-not (Test-Path "$Stg\mods\ZeD-UI\42\media\lua\client\ZeD\QABridge.lua")) { throw "1.2 has no QA bridge" }
    foreach ($id in $s.mods) { $f = $s.folders[$id]; Copy-Item -LiteralPath $f -Destination "$Stg\mods\$(Split-Path $f -Leaf)" -Recurse -Force }  # -LiteralPath: a folder like "[SVRP] ClassicBows" is not a pattern
    Copy-Item "$Z\Saves\Sandbox\ZeD-QA" "$Stg\Saves\Sandbox\ZeD-QA" -Recurse
    Copy-Item "$Z\options.ini" "$Stg\options.ini"
    if (Test-Path "$Z\version.txt") { Copy-Item "$Z\version.txt" "$Stg\version.txt" }
    Copy-Item "$Z\Lua\ModOptions.ini" "$Stg\Lua\ModOptions.ini" -ErrorAction SilentlyContinue
    Copy-Item "$Z\mods\reset-mods-*.txt" "$Stg\mods\" -ErrorAction SilentlyContinue   # (without it the game clears the mod list on its first start in a folder)
    # the frame cap off (the script turns the game's own off too)
    $o = [IO.File]::ReadAllText("$Stg\options.ini") -replace '(?m)^vsync=.*?(\r?)$', 'vsync=false$1'
    [IO.File]::WriteAllText("$Stg\options.ini", $o, $Utf8)
    $ids = $(if ($ZeDFirst) { @("ZeD_UI") + $s.mods } else { @($s.mods) + @("ZeD_UI") })
    $txt = "VERSION = 1,`r`n`r`nmods`r`n{`r`n" + (($ids | ForEach-Object { "    mod = $_,`r`n" }) -join "") + "}`r`n`r`nmaps`r`n{`r`n}`r`n"
    [IO.File]::WriteAllText("$Stg\mods\default.txt", $txt, $Utf8)
    [IO.File]::WriteAllText("$Stg\Saves\Sandbox\ZeD-QA\mods.txt", $txt, $Utf8)
    [IO.File]::WriteAllText("$Stg\latestSave.ini", "ZeD-QA`r`nSandbox", $Utf8)
    [IO.File]::WriteAllText("$Stg\Lua\zedqa.lock", "free", $Utf8)
    # the set's name and mods for the scripts, and the list of scripts
    $l = (@($s.mods) | ForEach-Object { '"' + $_ + '"' }) -join ", "
    # (on the first script's own first line: a script of its own prints DONE before the bridge says it ran, and the
    # runner would wait for another)
    $head = "ZEDQA_V12 = { set = `"$n`", mods = { $l } } "
    [IO.File]::WriteAllText("$Stg\qa\v12_smoke.lua", $head + [IO.File]::ReadAllText("$Qa\v12_smoke.lua"), $Utf8)
    $man = "zedqa_prelude.lua | pre | timeout=180`nrt_kit.lua | rtk | timeout=60`n$Stg\qa\v12_smoke.lua | v12 | timeout=1200`nv12_spec.lua | vsp | timeout=600`n"
    [IO.File]::WriteAllText("$Stg\qa\v12.txt", $man, $Utf8)
}
$keep = "$Z\qa_v12"
try {
    if (-not $Dry) { Set-Content $Lock "busy" -NoNewline }
    $env:ZEDQA_NOSTEAM = "1"; $env:ZEDQA_ZDIR = $Stg; $env:ZEDQA_EXTRA_QADIR = "$Stg\qa"
    foreach ($n in $names) {
        $s = Get-SetOf $n
        "== $(Get-Date -Format HH:mm) $n ($($s.what)), ZeD $commit"
        New-Stage $n $s
        $a = @{ Manifest = "$Stg\qa\v12.txt"; Mode = $Mode; Report = "$keep\$n\report.md" }
        if ($Width -gt 0) { $a.Width = $Width; $a.Height = $Height }
        if ($Dry) { $a.Check = $true }
        else { New-Item -ItemType Directory -Force "$keep\$n" | Out-Null }
        # (a run of its own: zedqa_run.ps1 ends with exit)
        $line = @("-NoProfile", "-File", "$Qa\zedqa_run.ps1") + @($a.GetEnumerator() | ForEach-Object { if ($_.Value -is [bool]) { "-$($_.Key)" } else { "-$($_.Key)", "$($_.Value)" } })
        & pwsh @line 2>&1 | Where-Object { "$_" -notmatch "^Not in the manifest" } | Select-Object -Last 12
        if (-not $Dry) {
            Copy-Item "$Stg\console.txt" "$keep\$n\console.txt" -Force -ErrorAction SilentlyContinue
            Copy-Item "$Stg\Screenshots\v12_*.png" "$keep\$n\" -Force -ErrorAction SilentlyContinue
            if (Get-Process ProjectZomboid64 -ErrorAction SilentlyContinue) { "the game is still running after $n; stopped here"; break }
        }
    }
} finally {
    Remove-Item Env:\ZEDQA_ZDIR, Env:\ZEDQA_EXTRA_QADIR -ErrorAction SilentlyContinue
    if (-not $Dry) {
        Set-Content $Lock "free" -NoNewline
        "reports, logs and pictures: $keep | lock: free"
    }
}
