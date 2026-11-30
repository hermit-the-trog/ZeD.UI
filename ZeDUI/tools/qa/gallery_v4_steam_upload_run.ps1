#Requires -Version 7.0
# The uploader pictures mm4_11-16 with Steam on (Nov 30 2026, Hermit: "Yes, run with Steam"). Under -nosteam the uploader
# lists nothing, so this one run goes without it. With Steam the game would load the Workshop download of ZeD before the
# dev mod (no QA bridge), so that folder is moved out of Steam's content folder for the run and put back after.
# Build's staged copy (Zomboid\Workshop\ZeD-UI\Contents) is already gone. Nothing is uploaded: gallery_v4_menus.lua and
# gallery_v4_upload.lua never call upload() and answer the question Cancel. Pictures to gallery_v3_stage\m_menus_steam.
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"
$WD = "E:\Project Zomboid\steamapps\workshop\content\108600\3824968485"
$Hold = "E:\zed_steamrun_hold"; $Held = "$Hold\3824968485"
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
if ((Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue) -match '^busy') { "STOP: the lock says busy"; exit 1 }
if (-not (Get-Process steam -EA SilentlyContinue)) { "STOP: Steam is not running"; exit 1 }
if (Test-Path $Held) { "STOP: $Held already there (an earlier run did not put it back)"; exit 1 }
Remove-Item Env:ZEDQA_NOSTEAM -EA SilentlyContinue
$out = "$Z\Screenshots\gallery_v3_stage\m_menus_steam"; New-Item -ItemType Directory -Force $out | Out-Null
Get-ChildItem $out -File -EA SilentlyContinue | Remove-Item -Force
$t0 = Get-Date
$moved = $false
try {
  New-Item -ItemType Directory -Force $Hold | Out-Null
  Move-Item -LiteralPath $WD -Destination $Held
  $moved = $true
  "moved aside: the Workshop download of ZeD -> $Held"
  [IO.File]::WriteAllText("$Z\latestSave.ini", "ZeD-Shots-Gallery`r`nSandbox`r`n")
  "== menus with Steam $(Get-Date -Format HH:mm:ss)"
  & pwsh -NoProfile -File "$qa\gallery_b11_menus_run.ps1" 2>&1 | ForEach-Object { "  $_" }
  $f = @(Get-ChildItem "$Z\Screenshots\*.png" -EA SilentlyContinue | Where-Object { $_.LastWriteTime -gt $t0 })
  $f | Move-Item -Destination "$out\" -Force
  "   $($f.Count) pictures -> gallery_v3_stage\m_menus_steam"
  $dl = Get-ChildItem "$Z\console.txt" -EA SilentlyContinue
  $s = Select-String -Path "$Z\console.txt" -Pattern "zomboid.steam=1|SteamUtils initialised|Steam is not running" -SimpleMatch:$false -EA SilentlyContinue | Select-Object -First 3
  "   steam in the log: " + (($s | ForEach-Object { $_.Line.Trim() }) -join " / ")
}
finally {
  if (Get-Process ProjectZomboid64 -EA SilentlyContinue) {
    "the game still runs: the Workshop download stays at $Held until it closes; put it back by hand"
  } elseif ($moved) {
    Move-Item -LiteralPath $Held -Destination $WD
    Remove-Item $Hold -EA SilentlyContinue
    "put back: the Workshop download of ZeD -> $WD (" + (Test-Path "$WD\mods\ZeD-UI\42\mod.info") + ")"
  }
  Copy-Item "$Z\zed_backups\latestSave_director_20261114.ini" "$Z\latestSave.ini" -Force
  $ini = "$Z\options.ini"; $t = [IO.File]::ReadAllText($ini)
  $t = [regex]::Replace($t, '(?m)^fontSize=.*$', 'fontSize=3'); $t = [regex]::Replace($t, '(?m)^language=.*$', 'language=EN')
  [IO.File]::WriteAllText($ini, $t)
  "latestSave back: " + ((Get-Content "$Z\latestSave.ini") -join " ")
  "STEAM RUN DONE $(Get-Date -Format HH:mm:ss)"
}
