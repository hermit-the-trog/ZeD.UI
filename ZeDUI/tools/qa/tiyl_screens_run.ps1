#Requires -Version 7.0
<#
.SYNOPSIS
    This Is Your Life's new-character pages in ZeD's parts (Dec 1 2026, QA; Build 702b236dc): tiyl_screens.lua on the
    main menu with ZeD and the mod, at 4K (fullscreen, 1.75x) and in a 1280x800 window. Puts back Lua/saved_builds.txt
    (the form's Y check files one build and removes it) and latestSave.ini. Pictures tiyls_<size>_* in Zomboid/Screenshots.
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/tiyl_screens_run.ps1
    -Script tiyl_looks.lua -Tag tiylk (Dec 1 2026): the clothing rows on the ID record and ZeD's own Looks instead.
#>
param([string]$Script = "tiyl_screens.lua", [string]$Tag = "tiyls", [int]$Theme = 1)
# (-Theme 3, Dec 1 2026: High contrast as the player's theme: a copy of the script with its theme and tag changed,
# tiyl_screens_hc.lua, tag tiylh, removed after)
$madeCopy = $null
if ($Theme -ne 1) {
    $src = [IO.File]::ReadAllText("$env:USERPROFILE\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\$Script")
    $newTag = "tiylh"
    $src = $src.Replace("S.themeIdx = 1", "S.themeIdx = $Theme").Replace("local TAG = `"$Tag`"", "local TAG = `"$newTag`"").Replace("`"$($Tag)_%s_%02d_%s`"", "`"$($newTag)_%s_%02d_%s`"")
    $madeCopy = "tiyl_screens_hc.lua"
    [IO.File]::WriteAllText("$env:USERPROFILE\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\$madeCopy", $src, (New-Object Text.UTF8Encoding $false))
    $Script = $madeCopy; $Tag = $newTag
}
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
if (-not (Test-Path "$Z\mods\ThisIsYourLife")) { "STOP: copy the mod to Zomboid/mods/ThisIsYourLife first"; exit 1 }
if (Test-Path "$Z\Workshop\ZeD-GUI\Contents") { "STOP: a staged ZeD-GUI copy is in Zomboid/Workshop"; exit 1 }
$env:ZEDQA_NOSTEAM = "1"
$builds = "$Z\Lua\saved_builds.txt"
$buildsKeep = $(if (Test-Path $builds) { [IO.File]::ReadAllBytes($builds) } else { $null })
foreach ($size in @(@{ tag = "4k"; args = @() }, @{ tag = "deck"; args = @("-Width", "1280", "-Height", "800") })) {
    try {
        "== $($size.tag) $(Get-Date -Format HH:mm:ss)"
        & pwsh -NoProfile -File "$qa\zedqa_menu_mods_run.ps1" -ModList "$qa\tiyl_zed_mods.txt" -Script "$qa\$Script" -Tag $Tag -TimeoutSec 600 @($size.args) 2>&1 | Select-Object -Last 3
        $l = ([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", ""
        [regex]::Matches($l, "ZEDQA $Tag [^\r\n]*") | ForEach-Object { "   " + $_.Value.Substring(12) }
    }
    finally {
        if (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) {
            if ($null -ne $buildsKeep) { [IO.File]::WriteAllBytes($builds, $buildsKeep) } elseif (Test-Path $builds) { Remove-Item $builds -Force }
        } else { "NOT put back: the game still runs (saved_builds.txt)" }
    }
}
Copy-Item "$Z\zed_backups\latestSave_director_20261114.ini" "$Z\latestSave.ini" -Force
"lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
if ($madeCopy) { Remove-Item "$qa\$madeCopy" -Force -EA SilentlyContinue }
"TIYL SCREENS DONE $(Get-Date -Format HH:mm:ss)"
