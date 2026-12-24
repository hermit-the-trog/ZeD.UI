#Requires -Version 7.0
<#
.SYNOPSIS
    ZeDUI/tools/qa/mp_queue_map.ps1  (Dec 23 2026, QA): mp_run.ps1 with mp_queue_map.txt, and Draw On The Map on the server and in the admin's game.
.DESCRIPTION
    mp_run.ps1 starts the server with ZeD and QA's shim alone. mp_server.ps1 can take another mod along (-Extra), but mp_run.ps1 does not pass that
    on, and it empties the admin's mods folder at its start. So this makes a folder of its own in the temp folder with copies of the runner's files
    and, under the name mp_server.ps1, a few lines that put the mod into the admin's mods folder and then call the real mp_server.ps1 with -Extra.
    mp_run.ps1 takes its helpers from the folder it lies in, so nothing in this folder is changed; the steps' scripts come from here (ZEDQA_EXTRA_QADIR).
      pwsh -File mp_queue_map.ps1 -ZedDir <worktree> -Report mp_queue_map
    -Check looks the steps over and starts nothing. Exit codes: mp_run.ps1's (0 every script passed, 1 not, 2 not started).
    What it puts back: its own folder, the environment variable, and the mod's copy among the server's mods when there was none before.
#>
param(
    [Parameter(Mandatory)][string]$ZedDir, [string]$Report = "mp_queue_map",
    [string]$ModDir = "E:\Project Zomboid\steamapps\workshop\content\108600\2804531012\mods\DrawOnMap",
    [int]$Width = 1280, [int]$Height = 800, [switch]$Check
)
$ErrorActionPreference = "Stop"
$Qa = $PSScriptRoot
$Kit = Join-Path ([IO.Path]::GetTempPath()) "zedqa_queue_map_kit"; $Mark = Join-Path $Kit "made_by_mp_queue_map.txt"
$ServerMod = "$($env:USERPROFILE)\Zomboid\zedqa_mp\mods\$(Split-Path $ModDir -Leaf)"
if (-not (Test-Path -LiteralPath $ModDir) -or -not @(Get-ChildItem -LiteralPath $ModDir -Recurse -Filter mod.info).Count) { "no mod in $ModDir`: not started"; exit 2 }
if ((Test-Path -LiteralPath $Kit) -and -not (Test-Path -LiteralPath $Mark)) { "$Kit is there and this script did not make it: not started"; exit 2 }
if (-not [IO.Path]::IsPathRooted($Report)) { $Report = Join-Path (Split-Path (Split-Path $Qa)) "qa\regression\$(Get-Date -Format 'yyyy-MM-dd_HHmm')_$Report.md" }
$had = Test-Path -LiteralPath $ServerMod
$extraWas = $env:ZEDQA_EXTRA_QADIR
$code = 2
try {
    if (Test-Path -LiteralPath $Kit) { Remove-Item -LiteralPath $Kit -Recurse -Force }
    New-Item -ItemType Directory $Kit | Out-Null
    Set-Content -LiteralPath $Mark "mp_queue_map.ps1 made this folder and removes it"
    foreach ($f in "mp_run.ps1", "zedqa_run.ps1", "zedqa_lib.ps1", "mp_client2.ps1", "pzfront.ps1", "mp_pin_only.txt", "mp_newchar.lua", "mp_p2_newchar.lua", "zedqa_pin_windows.lua") {
        Copy-Item -LiteralPath (Join-Path $Qa $f) $Kit
    }
    # the stand-in: the parameters mp_run.ps1 gives, handed on
    $lines = @'
param([switch]$Start, [switch]$Stop, [switch]$Status, [string]$Set, [string]$Mods, [string]$ModSrc, [string]$World, [switch]$NewWorld, [string[]]$ServerLua)
$ErrorActionPreference = "Stop"
$real = '@REAL@'; $mod = '@MOD@'
if ($Start) {
    # (mp_run.ps1 has just made the admin's folder anew, and starts his game after the server)
    Copy-Item -LiteralPath $mod "$($env:USERPROFILE)\ZomboidMpA\mods" -Recurse
    & $real @PSBoundParameters -Extra $mod
} else { & $real @PSBoundParameters }
exit $LASTEXITCODE
'@
    $lines = $lines.Replace('@REAL@', (Join-Path $Qa "mp_server.ps1").Replace("'", "''")).Replace('@MOD@', $ModDir.Replace("'", "''"))
    Set-Content -LiteralPath (Join-Path $Kit "mp_server.ps1") $lines
    $env:ZEDQA_EXTRA_QADIR = $Qa
    & (Join-Path $Kit "mp_run.ps1") -Steps (Join-Path $Qa "mp_queue_map.txt") -Report $Report -ZedDir $ZedDir -NewWorld -Width $Width -Height $Height -Check:$Check
    $code = $LASTEXITCODE
}
finally {
    $env:ZEDQA_EXTRA_QADIR = $extraWas
    if (Test-Path -LiteralPath $Mark) { Remove-Item -LiteralPath $Kit -Recurse -Force }
    if (-not $had -and -not $Check -and $code -ne 2 -and (Test-Path -LiteralPath $ServerMod)) { Remove-Item -LiteralPath $ServerMod -Recurse -Force }
}
exit $code
