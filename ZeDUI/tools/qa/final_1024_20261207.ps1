#Requires -Version 7.0
# ZeDUI/tools/qa/final_1024_20261207.ps1  (Dec 7 2026, QA): the final check before the Unstable 1.0.24 upload, on
# Build's code at ff0391464 (the list timer: timed rebuilds every 3 s, each column on its own phase; an item's fixed
# facts kept between rebuilds). No fix-retest loop: findings go to Build, who decides with the director. Game sound is
# off in every run (zedqa_run.ps1), the FPS readout on.
#   1. release_test.txt at 4K and at 1280x800
#   2. hui5 (the fifth lag measuring, hui_run.ps1 on the throwaway save ZeD-Shots-Hell)
# Each run waits (up to an hour) for any other session's game and the QA lock to be free; it stops if 42/ changed.
# -Pick "release test 4K","hui5" runs only those.
# -Frozen, -Hui, -Name: a later run on newer code, e.g. -Frozen 798b87a08 -Hui hui6 -Name 1024b
param([string[]]$Pick, [string]$Frozen = "ff0391464", [string]$Hui = "hui5", [string]$Name = "1024")
$Qa = $PSScriptRoot
$Root = "$($env:USERPROFILE)\Zomboid\mods\ZeD-UI"
$Rep = "$Root\ZeDUI\qa\regression"
$Out = "$Root\ZeDUI\qa\final_1024_20261207.log"
$Lua = "$($env:USERPROFILE)\Zomboid\Lua"
function Note($s) { $l = "$(Get-Date -Format HH:mm:ss) $s"; $l | Add-Content $Out; $l }
function Thawed {
    $d = (git -C $Root diff --name-only $Frozen -- 42) + (git -C $Root status --porcelain -- 42)
    return ($d | Where-Object { $_ }).Count -gt 0
}
function Busy {
    if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { return "a game is running" }
    if ((Get-Content "$Lua\zedqa.lock" -Raw -EA SilentlyContinue) -match '^busy') { return "the QA lock is busy" }
    return ""
}
# Which ZeD folder the game loaded (Build's worktrees sit beside ZeD-UI with the same id)
function Loaded {
    $c = "$($env:USERPROFILE)\Zomboid\console.txt"
    if (-not (Test-Path $c)) { return "no console.txt" }
    $m = Select-String -Path $c -Pattern 'mods[/\\](ZeD-UI[^/\\]*)[/\\]42[/\\]' -AllMatches | ForEach-Object { $_.Matches } | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique
    return $(if ($m) { ($m -join ", ") } else { "no ZeD path in console.txt" })
}
$env:ZEDQA_NOSTEAM = "1"
$P = "$Rep\2026-12-07_$Name"
$runs = @(
    @{ n = "release test 4K"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\release_test.txt" -Mode fullscreen4k -Report "${P}_release_test_4k" } },
    @{ n = "release test 1280x800"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\release_test.txt" -Mode windowed -Width 1280 -Height 800 -Report "${P}_release_test_deck" } },
    @{ n = $Hui; f = { & pwsh -NoProfile -File "$Qa\hui_run.ps1" -Manifest "$Hui.txt" -Tag $Hui -Out "hidden_ui$($Hui -replace '\D', '')" } }
)
if ($Pick) { $Pick = @($Pick | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
if ($Pick) { $runs = @($runs | Where-Object { $_.n -in $Pick }) }
$bid = (Select-String -Path "E:\Project Zomboid\SteamApps\appmanifest_108600.acf" -Pattern '"buildid"\s+"(\d+)"').Matches[0].Groups[1].Value
Note "##### final check for Unstable 1.0.24 (Steam build $bid) on $(git -C $Root rev-parse --short HEAD) (code $Frozen): $($runs.Count) runs"
foreach ($r in $runs) {
    if (Thawed) { Note "STOP: 42/ changed since ${Frozen}: nothing more runs"; break }
    $w = Get-Date; $why = Busy
    if ($why) { Note "   waiting: $why" }
    while ($why -and ((Get-Date) - $w).TotalMinutes -lt 60) { Start-Sleep 30; $why = Busy }
    if ($why) { Note "STOP: still $why after an hour: nothing more runs"; break }
    if ($r.n -like "release test*") { [IO.File]::WriteAllText("$($env:USERPROFILE)\Zomboid\latestSave.ini", "ZeD-QA`r`nSandbox") }
    Note "##### $($r.n)"
    $t = Get-Date
    $o = & $r.f 2>&1
    $o | ForEach-Object { "   $_" } | Add-Content $Out
    $o | Select-Object -Last 3 | ForEach-Object { Note "   $_" }
    Note "   ZeD loaded from: $(Loaded); took $([int]((Get-Date) - $t).TotalMinutes) min"
}
if (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) {
    Copy-Item "$($env:USERPROFILE)\Zomboid\zed_backups\latestSave_director_20261114.ini" "$($env:USERPROFILE)\Zomboid\latestSave.ini" -Force
    Note "latestSave.ini put back (the director's save)"
}
Note "##### ALL DONE"
