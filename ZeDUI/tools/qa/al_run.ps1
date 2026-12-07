#Requires -Version 7.0
<#
.SYNOPSIS
    The in-game check of ZeD's support for another Workshop mod with the real mouse and keyboard (Dec 7 2026, QA;
    first for bek's Atmospheric Looting, punch list 300). Copies the mod from the steamcmd download into
    Zomboid/mods, takes a throwaway copy of the QA save (Saves/Sandbox/ZeD-Shots-Mod) with the mod added to its mod
    list, starts wt_drive.ps1 beside the game and runs the manifest at 4K (or -Deck: a 1280x800 window). Afterwards
    the save and the mod's copy are deleted and options.ini, ModOptions.ini and latestSave.ini put back.
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/al_run.ps1 [-Manifest <txt>] [-Deck]
#>
param([string]$Manifest = "", [string]$WorkshopId = "3849562887", [string[]]$ModIds = @("Atmospheric_Looting_by_bek"),
      [string]$Tag = "al", [string]$Out = "atmospheric_looting", [switch]$Deck, [switch]$NoMod)
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
if (Test-Path "$Z\Workshop\ZeD-GUI\Contents") { "STOP: a staged ZeD-GUI copy is in Zomboid/Workshop"; exit 1 }
$src = "C:\steamcmd\steamapps\workshop\content\108600\$WorkshopId\mods"
$mods = @(Get-ChildItem -LiteralPath $src -Directory -EA SilentlyContinue)
# -NoMod: the same run with the mod left out (its check of ZeD as it is without it)
if ($NoMod) { $mods = @(); $ModIds = @() } elseif ($mods.Count -lt 1) { "STOP: no download at $src"; exit 1 }
$env:ZEDQA_NOSTEAM = "1"
$man = if ($Manifest) { $Manifest } else { "$qa\al_manifest.txt" }
$save = "$Z\Saves\Sandbox\ZeD-Shots-Mod"
$modOpt = "$Z\Lua\ModOptions.ini"; $modKeep = [IO.File]::ReadAllBytes($modOpt)
$latest = "$Z\latestSave.ini"; $latestKeep = [IO.File]::ReadAllBytes($latest)
$optFile = "$Z\options.ini"; $optKeep = [IO.File]::ReadAllBytes($optFile)
$copies = @(); $drv = $null
$day = Get-Date -Format yyyy-MM-dd
$size = if ($Deck) { "deck" } else { "4k" }
try {
    if (Test-Path $save) { throw "ZeD-Shots-Mod is already there: look, then delete it" }
    foreach ($m in $mods) {
        $dst = "$Z\mods\ZeDQA_ws_$WorkshopId" + "_" + ($m.Name -replace '[^A-Za-z0-9]', '')
        if (Test-Path -LiteralPath $dst) { throw "$dst is already there: look, then delete it" }
        Copy-Item -LiteralPath $m.FullName $dst -Recurse; $copies += $dst
        "   the mod copied: $($m.Name) -> $(Split-Path $dst -Leaf)"
    }
    Copy-Item "$Z\Saves\Sandbox\ZeD-QA" $save -Recurse
    $mt = Get-Content "$save\mods.txt" -Raw
    $add = ($ModIds | ForEach-Object { "    mod = $_,`r`n" }) -join ""
    $mt = $mt -replace '(mods\s*\{\s*\r?\n)', "`$1$add"
    [IO.File]::WriteAllText("$save\mods.txt", $mt, (New-Object System.Text.UTF8Encoding($false)))
    "   the save's mods: " + ((Select-String -LiteralPath "$save\mods.txt" -Pattern "mod = ").Line.Trim() -join " ")
    $drv = Start-Process pwsh -ArgumentList @("-NoProfile", "-File", "$qa\wt_drive.ps1") -WindowStyle Hidden -PassThru
    "   the driver runs, pid $($drv.Id)"
    $sz = if ($Deck) { @("-Mode", "windowed", "-Width", "1280", "-Height", "800") } else { @("-Mode", "fullscreen4k") }
    & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest $man @sz -ShotSave "ZeD-Shots-Mod" -Report "$reg\$($day)_$($Out)_$size.md" 2>&1 | Select-Object -Last 12
    $l = ([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", ""
    $lines = [regex]::Matches($l, "ZEDQA $Tag [^\r\n]*") | ForEach-Object { $_.Value.Substring(6) }
    $lines | Set-Content "$reg\$($day)_$($Out)_$size.txt"
    $lines | Where-Object { $_ -match "^$Tag " } | ForEach-Object { "   " + $_ }
    $err = [regex]::Matches($l, "(?m)^.*(ERROR: General|AtmosphericLooting|AL_bek_2026|YouAreHere|YAH_)[^\r\n]*(rror|xception)[^\r\n]*") | Select-Object -First 8
    $err | ForEach-Object { "   console: " + $_.Value.Trim() }
}
finally {
    if ($drv -and -not $drv.HasExited) { Stop-Process -Id $drv.Id -Force -EA SilentlyContinue; "   the driver stopped" }
    if (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) {
        [IO.File]::WriteAllBytes($modOpt, $modKeep); [IO.File]::WriteAllBytes($optFile, $optKeep); [IO.File]::WriteAllBytes($latest, $latestKeep)
        if (Test-Path $save) { Remove-Item $save -Recurse -Force; "   the throwaway save deleted" }
        foreach ($c in $copies) { Remove-Item -LiteralPath $c -Recurse -Force; "   the mod's copy removed: $(Split-Path $c -Leaf)" }
    }
    else { "NOT put back: the game still runs (options, ModOptions, latestSave, ZeD-Shots-Mod and the mod's copy left)" }
}
"lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
"AL DONE $(Get-Date -Format HH:mm:ss)"
