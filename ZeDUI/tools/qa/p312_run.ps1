#Requires -Version 7.0
<#
.SYNOPSIS
    Punches 311 and 312 (Dec 10 2026, QA, Hermit: "Yes, run it"), at 4K, -nosteam, the frame cap and vsync off.
.DESCRIPTION
    -Plain  (with -Start) ZeD_UI alone.
    -Start  a throwaway copy of the QA save (ZeD-Shots-PunchA) with ZeD_UI and thirteen mods that add many recipes, copied
            into Zomboid/mods from the SteamCMD downloads; options.ini and ModOptions.ini kept; the game left open.
    -Back   with the game shut: the mods and the save out (Recycle Bin), options.ini, ModOptions.ini and latestSave.ini back.
#>
param([switch]$Start, [switch]$Back, [switch]$Plain, [string]$Manifest = "p312_punch.txt")
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
$WC = "C:\steamcmd\steamapps\workshop\content\108600"; $Keep = "$env:TEMP\zedqa_p312_keep"; $save = "$Z\Saves\Sandbox\ZeD-Shots-PunchA"
$mods = @(
    @("3577903007", "Vanilla Foods Expanded", "VanillaFoodsExpanded"), @("3409143790", "SapphCookingB42", "SapphCooking_B42"),
    @("2788256295", "AmmoMaker", "ammomaker"), @("3551124480", "HydeCoClay", "HydeCoClay"),
    @("3412969115", "Chinesecuisine", "Chinesecuisine4213"), @("515555911", "MoreBuilds", "MoreBuilds"),
    @("3742923053", "VanillaCraftableFoods", "VanillaCraftableFoods"), @("3488617262", "MoreMRE", "MREfood4213"),
    @("3597673472", "LongTermPreservationExtended", "LongTermPreservationExtended"), @("3795521454", "RealisticRecipes", "RealisticRecipes"),
    @("3811471690", "HydeCoUnderGround", "HydeCoUnderGround"), @("3430224478", "HydeCoBees", "HydeCoBees"), @("3814371646", "TrueCigarettes", "TrueCigarettes"))
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
Add-Type -AssemblyName Microsoft.VisualBasic
$FS = [Microsoft.VisualBasic.FileIO.FileSystem]
if ($Back) {
    if (Test-Path "$Keep\copied.txt") { foreach ($d in Get-Content "$Keep\copied.txt") { if (Test-Path -LiteralPath "$Z\mods\$d") { $FS::DeleteDirectory("$Z\mods\$d", "OnlyErrorDialogs", "SendToRecycleBin"); "mod out: $d" } } }
    if (Test-Path $save) { $FS::DeleteDirectory($save, "OnlyErrorDialogs", "SendToRecycleBin"); "the save out" }
    Copy-Item "$Keep\options.ini" "$Z\options.ini" -Force; Copy-Item "$Keep\ModOptions.ini" "$Z\Lua\ModOptions.ini" -Force
    Copy-Item "$Z\zed_backups\latestSave_director_20261114.ini" "$Z\latestSave.ini" -Force
    Remove-Item "$Z\Lua\zedqa_modoptions_keep.ini", "$Z\Lua\zedqa_volumes_was.txt" -EA SilentlyContinue
    "options, ModOptions and latestSave put back"; exit 0
}
if (-not $Start) { "use -Start or -Back"; exit 1 }
if ($Plain) { $mods = @() }
if (Test-Path $save) { "STOP: $save is already there"; exit 1 }
foreach ($m in $mods) { if (Test-Path -LiteralPath "$Z\mods\$($m[1])") { "STOP: $($m[1]) is already in Zomboid/mods"; exit 1 }; if (-not (Test-Path -LiteralPath "$WC\$($m[0])\mods\$($m[1])")) { "STOP: no download $($m[1])"; exit 1 } }
New-Item -ItemType Directory -Force $Keep | Out-Null
Copy-Item "$Z\options.ini" "$Keep\options.ini" -Force; Copy-Item "$Z\Lua\ModOptions.ini" "$Keep\ModOptions.ini" -Force
Set-Content "$Keep\copied.txt" ($mods | ForEach-Object { $_[1] })
foreach ($m in $mods) { Copy-Item -LiteralPath "$WC\$($m[0])\mods\$($m[1])" "$Z\mods\$($m[1])" -Recurse }
Copy-Item "$Z\Saves\Sandbox\ZeD-QA" $save -Recurse
$ids = @("ZeD_UI") + ($mods | ForEach-Object { $_[2] })
[IO.File]::WriteAllText("$save\mods.txt", "VERSION = 1,`r`n`r`nmods`r`n{`r`n" + (($ids | ForEach-Object { "    mod = $_," }) -join "`r`n") + "`r`n}`r`n`r`nmaps`r`n{`r`n}`r`n")
$t = [IO.File]::ReadAllText("$Z\options.ini")
$t = [regex]::Replace($t, '(?m)^uncappedFPS=\w+', 'uncappedFPS=true'); $t = [regex]::Replace($t, '(?m)^vsync=\w+', 'vsync=false')
[IO.File]::WriteAllText("$Z\options.ini", $t)
$env:ZEDQA_NOSTEAM = "1"
Set-Content "$Z\Lua\zedqa.lock" "free" -NoNewline
& pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest "$qa\$Manifest" -Mode fullscreen4k -ShotSave ZeD-Shots-PunchA -KeepOpen -Report "$reg\2026-12-10_p312_$(if ($Plain) { "plain" } else { "mods" })_4k" 2>&1 | Select-Object -Last 6
Set-Content "$Z\Lua\zedqa.lock" "busy (QA, punches 310-312)" -NoNewline
$l = ([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", ""
[regex]::Matches($l, "(?m)ZEDQA p311 [^\r\n]*") | ForEach-Object { $_.Value.Substring(6) }
"errors: " + [regex]::Matches($l, "(?m)^.*(Exception thrown|attempted index|tried to call nil)").Count
