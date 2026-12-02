#Requires -Version 7.0
<#
.SYNOPSIS
    This Is Your Life's in-game screens, the mod alone and with ZeD (Dec 1 2026, QA, for the director's side by side).

.DESCRIPTION
    Two throwaway copies of the QA save with the mod added (deleted after): Saves/Sandbox/ZeD-Shots-TiylVan (ZeDQAShim
    and ThisIsYourLife: ZeD off) and ZeD-Shots-TiylZed (ZeD_UI and ThisIsYourLife). Each runs tiyl_game.lua through
    zedqa_run.ps1 -ShotSave at 4K. The mod must be in Zomboid/mods/ThisIsYourLife (a copy of the Workshop item for
    -nosteam). Pictures tiylgv_* and tiylgz_* in Zomboid/Screenshots.
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/tiyl_game_run.ps1
#>
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
if (-not (Test-Path "$Z\mods\ThisIsYourLife")) { "STOP: copy the mod to Zomboid/mods/ThisIsYourLife first"; exit 1 }
if (Test-Path "$Z\Workshop\ZeD-GUI\Contents") { "STOP: a staged ZeD-GUI copy is in Zomboid/Workshop"; exit 1 }
$env:ZEDQA_NOSTEAM = "1"
$runs = @(
    @{ save = "ZeD-Shots-TiylVan"; mods = @("ZeDQAShim", "ThisIsYourLife"); man = "tiyl_game_van.txt"; tag = "van" },
    @{ save = "ZeD-Shots-TiylZed"; mods = @("ZeD_UI", "ThisIsYourLife"); man = "tiyl_game_zed.txt"; tag = "zed" }
)
foreach ($r in $runs) {
    $save = "$Z\Saves\Sandbox\$($r.save)"
    try {
        if (Test-Path $save) { throw "$($r.save) is already there: look, then delete it" }
        Copy-Item "$Z\Saves\Sandbox\ZeD-QA" $save -Recurse
        $mods = "VERSION = 1,`r`n`r`nmods`r`n{`r`n" + (($r.mods | ForEach-Object { "    mod = $_," }) -join "`r`n") + "`r`n}`r`n`r`nmaps`r`n{`r`n}`r`n"
        [IO.File]::WriteAllText("$save\mods.txt", $mods)
        "== $($r.tag): $($r.save), mods $($r.mods -join ', ') $(Get-Date -Format HH:mm:ss)"
        & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest "$qa\$($r.man)" -Mode fullscreen4k -ShotSave $r.save -Report "$reg\$(Get-Date -Format yyyy-MM-dd)_tiyl_game_$($r.tag)" 2>&1 | Select-Object -Last 2
        $l = ([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", ""
        [regex]::Matches($l, "ZEDQA tiylg [^\r\n]*") | ForEach-Object { "   " + $_.Value.Substring(12) }
    }
    finally {
        if (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) {
            if (Test-Path $save) { Remove-Item $save -Recurse -Force; "   the throwaway save deleted" }
        } else { "NOT put back: the game still runs ($($r.save) left)" }
    }
}
Copy-Item "$Z\zed_backups\latestSave_director_20261114.ini" "$Z\latestSave.ini" -Force
"lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
"TIYL GAME DONE $(Get-Date -Format HH:mm:ss)"
