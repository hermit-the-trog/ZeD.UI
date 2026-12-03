#Requires -Version 7.0
# ZeDUI/tools/qa/night_stable_20261202.ps1  (Dec 2 2026, QA): the overnight stress run before the next [STABLE] upload.
# Hermit, Dec 2: Build finishes Roadworthy (c2acc902c), then QA stress-tests overnight to compile a new [STABLE]. The code
# is frozen for the run (Build told; Hermit: one test on frozen code, no fix-and-retest loops): the chain stops before a
# run if anything under 42/ differs from the frozen tree (main 3917e3fdf).
#   1-2  the release test, 4K and the Deck (1280x800 window)
#   3-5  the release test at 4K in Large text, High contrast + Large, Light + Lite (in Lite the Full-only checks fail by design)
#   6    rw_diesel at 4K: Roadworthy's diesel side and the action bar's words for its actions
#   7    rw_pump at 4K: gasoline at the pump, with ZeD
#   8-10 rw_fig: 4K with and without Roadworthy, 1080p, the Deck
# At the end the Roadworthy copies go back to the Recycle Bin (Hermit plays them from the Workshop).
$Qa = $PSScriptRoot
$Root = "$($env:USERPROFILE)\Zomboid\mods\ZeD-UI"
$Rep = "$Root\ZeDUI\qa\regression"
$Out = "$Root\ZeDUI\qa\night_stable_20261202.log"
$Frozen = "3917e3fdf"
function Note($s) { $l = "$(Get-Date -Format HH:mm:ss) $s"; $l | Add-Content $Out; $l }
function Thawed {
    $d = (git -C $Root diff --name-only $Frozen -- 42) + (git -C $Root status --porcelain -- 42)
    return ($d | Where-Object { $_ }).Count -gt 0
}
$env:ZEDQA_NOSTEAM = "1"
$runs = @(
    @{ n = "release test 4K"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\release_test.txt" -Mode fullscreen4k -Report "$Rep\2026-12-02n_release_test_4k" } },
    @{ n = "release test Deck"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\release_test.txt" -Mode windowed -Width 1280 -Height 800 -Report "$Rep\2026-12-02n_release_test_deck" } },
    @{ n = "release test 4K Large text"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\release_test_large.txt" -Mode fullscreen4k -Report "$Rep\2026-12-02n_release_test_large_4k" } },
    @{ n = "release test 4K High contrast Large"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\release_test_hicon_large.txt" -Mode fullscreen4k -Report "$Rep\2026-12-02n_release_test_hicon_large_4k" } },
    @{ n = "release test 4K Light Lite"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\release_test_light_lite.txt" -Mode fullscreen4k -Report "$Rep\2026-12-02n_release_test_light_lite_4k" } },
    @{ n = "rw_diesel 4K"; f = { & pwsh -NoProfile -File "$Qa\rw_look_run.ps1" -Test rw_diesel -Only zed } },
    @{ n = "rw_pump 4K"; f = { & pwsh -NoProfile -File "$Qa\rw_look_run.ps1" -Test rw_pump -Only zed } },
    @{ n = "rw_fig 4K"; f = { & pwsh -NoProfile -File "$Qa\rw_look_run.ps1" -Test rw_fig -Only "zed,zednr" } },
    @{ n = "rw_fig 1080p"; f = { & pwsh -NoProfile -File "$Qa\rw_look_run.ps1" -Test rw_fig -Only zed -Mode windowed -Width 1920 -Height 1080 } },
    @{ n = "rw_fig Deck"; f = { & pwsh -NoProfile -File "$Qa\rw_look_run.ps1" -Test rw_fig -Only zed -Mode windowed -Width 1280 -Height 800 } }
)
Note "##### night run on $(git -C $Root rev-parse --short HEAD) (frozen $Frozen)"
foreach ($r in $runs) {
    if (Thawed) { Note "STOP: 42/ changed since $Frozen (the freeze broke): nothing more runs"; break }
    if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { Note "STOP: a game is running: nothing more runs"; break }
    # (Dec 3 2026: the release test continues only Saves/Sandbox/ZeD-QA and refuses otherwise; the night run of Dec 2
    # found latestSave.ini on the director's save and skipped all five. Set before each run; the director's put back at the end)
    [IO.File]::WriteAllText("$($env:USERPROFILE)\Zomboid\latestSave.ini", "ZeD-QA`r`nSandbox")
    Note "##### $($r.n)"
    $o = & $r.f 2>&1
    $o | ForEach-Object { "   $_" } | Add-Content $Out
    $o | Select-Object -Last 3 | ForEach-Object { "   $_" }
}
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
