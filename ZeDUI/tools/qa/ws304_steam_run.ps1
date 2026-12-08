#Requires -Version 7.0
# Punch 304's check (Dec 8 2026): the main menu's Workshop window on 42.23 in Steam mode (it lists nothing under
# -nosteam). With Steam on, the game would load the Workshop downloads of ZeD (stable 3848838351 and Unstable
# 3824968485, both mod id ZeD-UI) before the dev mod, which has the QA bridge; both are moved out of Steam's content
# folder for the run and put back after. Game sound off (every volume 0, options.ini put back byte for byte), and
# ZeD's Workshop memory (Lua/ZeD_workshop.txt) put back. Nothing is uploaded: ws304_menu.lua never presses Upload.
$Z = "$env:USERPROFILE\Zomboid"; $qa = $PSScriptRoot
$C = "E:\Project Zomboid\steamapps\workshop\content\108600"
$Ids = @("3848838351", "3824968485")
$Hold = "E:\zed_steamrun_hold"
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 2 }
if ((Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue) -match '^busy') { "STOP: the lock says busy"; exit 2 }
if (-not (Get-Process steam -EA SilentlyContinue)) { "STOP: Steam is not running"; exit 2 }
foreach ($id in $Ids) { if (Test-Path "$Hold\$id") { "STOP: $Hold\$id already there (an earlier run did not put it back)"; exit 2 } }
Remove-Item Env:ZEDQA_NOSTEAM -EA SilentlyContinue
$t0 = Get-Date
$ini = "$Z\options.ini"; $iniWas = [IO.File]::ReadAllBytes($ini)
$wsf = "$Z\Lua\ZeD_workshop.txt"; $wsWas = $(if (Test-Path $wsf) { [IO.File]::ReadAllBytes($wsf) } else { $null })
$moved = @()
$code = 1
try {
  $t = [IO.File]::ReadAllText($ini)
  foreach ($k in @("soundVolume", "musicVolume", "ambientVolume", "vehicleEngineVolume", "jumpScareVolume", "voiceVolumePlayers")) {
    $t = [regex]::Replace($t, "(?m)^$k=.*$", "$k=0")
  }
  [IO.File]::WriteAllText($ini, $t)
  "sound off for the run"
  New-Item -ItemType Directory -Force $Hold | Out-Null
  foreach ($id in $Ids) {
    if (Test-Path "$C\$id") { Move-Item -LiteralPath "$C\$id" -Destination "$Hold\$id"; $moved += $id; "moved aside: Workshop download $id" }
  }
  $ml = Join-Path $env:TEMP "ws304_modlist.txt"; Set-Content $ml "ZeD_UI"
  & pwsh -NoProfile -File "$qa\zedqa_menu_mods_run.ps1" -ModList $ml -Script "$qa\ws304_menu.lua" -Tag ws304 -TimeoutSec 240 2>&1 | ForEach-Object { "  $_" }
  $code = $LASTEXITCODE
  $s = Select-String -Path "$Z\console.txt" -Pattern "zomboid.steam=1|SteamUtils initialised|Steam is not running|Workshop: the game's folder list" -EA SilentlyContinue | Select-Object -First 4
  "steam in the log: " + (($s | ForEach-Object { $_.Line.Trim() }) -join " / ")
  $f = @(Get-ChildItem "$Z\Screenshots\ws304_*.png" -EA SilentlyContinue | Where-Object { $_.LastWriteTime -gt $t0 })
  "$($f.Count) pictures: " + (($f | ForEach-Object Name) -join ", ")
}
finally {
  if (Get-Process ProjectZomboid64 -EA SilentlyContinue) {
    "the game still runs: the downloads stay in $Hold and options.ini keeps volume 0 until it closes; put them back by hand"
  } else {
    foreach ($id in $moved) { Move-Item -LiteralPath "$Hold\$id" -Destination "$C\$id"; "put back: Workshop download $id (" + (Test-Path "$C\$id\mods\ZeD-UI") + ")" }
    if (-not (Get-ChildItem $Hold -EA SilentlyContinue)) { Remove-Item $Hold -EA SilentlyContinue }
    [IO.File]::WriteAllBytes($ini, $iniWas); "options.ini put back byte for byte"
    if ($null -eq $wsWas) { Remove-Item $wsf -EA SilentlyContinue } else { [IO.File]::WriteAllBytes($wsf, $wsWas) }
    "ZeD_workshop.txt put back"
  }
  "WS304 RUN DONE $(Get-Date -Format HH:mm:ss)"
}
exit $code
