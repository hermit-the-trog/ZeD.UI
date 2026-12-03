#Requires -Version 7.0
# ZeDUI/tools/qa/qa_4222_20261203.ps1  (Dec 3 2026, QA): stable 1.0.17 on Build 42.22.
# -Pick "rw_diesel 4K","rw_pump 4K" runs only those (a rerun after a test fix).
param([string[]]$Pick)
# Hermit switched the game off the 42.23 RC back to the public 42.22 and asked for the tests there. Same runs as the
# overnight stable pass (night_stable_20261202.ps1) on the same code (3917e3fdf, shipped as v1.0.17).
# Before this runs: the QA save must be a 42.22 world (42.22 can't open the 42.23 one; that copy is in
# Zomboid/QA_save_backups/ZeD-QA_42.23_20261203) and the Roadworthy copies must be in Zomboid/mods.
$Qa = $PSScriptRoot
$Root = "$($env:USERPROFILE)\Zomboid\mods\ZeD-UI"
$Rep = "$Root\ZeDUI\qa\regression"
$Out = "$Root\ZeDUI\qa\qa_4222_20261203.log"
$Frozen = "3917e3fdf"
function Note($s) { $l = "$(Get-Date -Format HH:mm:ss) $s"; $l | Add-Content $Out; $l }
function Thawed {
    $d = (git -C $Root diff --name-only $Frozen -- 42) + (git -C $Root status --porcelain -- 42)
    return ($d | Where-Object { $_ }).Count -gt 0
}
$env:ZEDQA_NOSTEAM = "1"
$P = "$Rep\2026-12-03_4222"
$runs = @(
    @{ n = "release test 4K"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\release_test.txt" -Mode fullscreen4k -Report "${P}_release_test_4k" } },
    @{ n = "release test Deck"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\release_test.txt" -Mode windowed -Width 1280 -Height 800 -Report "${P}_release_test_deck" } },
    @{ n = "release test 4K Large text"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\release_test_large.txt" -Mode fullscreen4k -Report "${P}_release_test_large_4k" } },
    @{ n = "release test 4K High contrast Large"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\release_test_hicon_large.txt" -Mode fullscreen4k -Report "${P}_release_test_hicon_large_4k" } },
    @{ n = "release test 4K Light Lite"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\release_test_light_lite.txt" -Mode fullscreen4k -Report "${P}_release_test_light_lite_4k" } },
    @{ n = "rw_diesel 4K"; f = { & pwsh -NoProfile -File "$Qa\rw_look_run.ps1" -Test rw_diesel -Only zed } },
    @{ n = "rw_pump 4K"; f = { & pwsh -NoProfile -File "$Qa\rw_look_run.ps1" -Test rw_pump -Only zed } },
    @{ n = "rw_fig 4K"; f = { & pwsh -NoProfile -File "$Qa\rw_look_run.ps1" -Test rw_fig -Only "zed,zednr" } },
    @{ n = "rw_fig 1080p"; f = { & pwsh -NoProfile -File "$Qa\rw_look_run.ps1" -Test rw_fig -Only zed -Mode windowed -Width 1920 -Height 1080 } },
    @{ n = "rw_fig Deck"; f = { & pwsh -NoProfile -File "$Qa\rw_look_run.ps1" -Test rw_fig -Only zed -Mode windowed -Width 1280 -Height 800 } }
)
if ($Pick) { $Pick = @($Pick | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
if ($Pick) { $runs = @($runs | Where-Object { $_.n -in $Pick }) }
$bid = (Select-String -Path "E:\Project Zomboid\SteamApps\appmanifest_108600.acf" -Pattern '"buildid"\s+"(\d+)"').Matches[0].Groups[1].Value
Note "##### 42.22 run (Steam build $bid) on $(git -C $Root rev-parse --short HEAD) (code $Frozen)"
# rw_look_run names its reports by date only; keep last night's 42.23 reports of the same date and give these a 4222 name
$Keep = Join-Path $env:TEMP "qa_4222_keep"; New-Item -ItemType Directory -Force $Keep | Out-Null
$today = Get-Date -Format yyyy-MM-dd
Get-ChildItem $Rep -Filter "${today}_rw_*" | Copy-Item -Destination $Keep -Force
$t0 = Get-Date
foreach ($r in $runs) {
    if (Thawed) { Note "STOP: 42/ changed since ${Frozen}: nothing more runs"; break }
    if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { Note "STOP: a game is running: nothing more runs"; break }
    [IO.File]::WriteAllText("$($env:USERPROFILE)\Zomboid\latestSave.ini", "ZeD-QA`r`nSandbox")
    Note "##### $($r.n)"
    $o = & $r.f 2>&1
    $o | ForEach-Object { "   $_" } | Add-Content $Out
    $o | Select-Object -Last 3 | ForEach-Object { "   $_" }
}
Get-ChildItem $Rep -Filter "${today}_rw_*" | Where-Object { $_.LastWriteTime -gt $t0 } |
    ForEach-Object { Move-Item $_.FullName (Join-Path $Rep ($_.Name -replace "^${today}_rw_", "${today}_4222_rw_")) -Force }
Get-ChildItem $Keep | Copy-Item -Destination $Rep -Force
if (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) {
    Copy-Item "$($env:USERPROFILE)\Zomboid\zed_backups\latestSave_director_20261114.ini" "$($env:USERPROFILE)\Zomboid\latestSave.ini" -Force
    Note "latestSave.ini put back (the director's save)"
    Add-Type -AssemblyName Microsoft.VisualBasic
    foreach ($m in "VehicleSwissKnife", "RealisticDrivingOverhaul") {
        $p = "$($env:USERPROFILE)\Zomboid\mods\$m"
        if (Test-Path $p) { [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory($p, 'OnlyErrorDialogs', 'SendToRecycleBin'); Note "$m back to the Recycle Bin" }
    }
}
Note "##### ALL DONE"
