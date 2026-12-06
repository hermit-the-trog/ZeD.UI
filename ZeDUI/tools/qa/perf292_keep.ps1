#Requires -Version 7.0
# ZeDUI/tools/qa/perf292_keep.ps1  (Dec 6 2026, QA; punch 292): the game left open for checks by hand with performance
# mode Off (1), On (2) or Strong (3), from a separate game folder ($env:USERPROFILE\ZomboidStaged, as perf292_batch.ps1),
# so the mode's writes (options.ini, Lua/ZeD_perfmode_was.txt) never reach the real Zomboid folder. -Ref is checked out
# into a scratch worktree outside Zomboid\mods, copied into the folder and removed at once. Drive the game with
# gallery_clicks_lib.ps1 after pointing its paths at the folder:
#   . gallery_clicks_lib.ps1; $Z = "$env:USERPROFILE\ZomboidStaged"; $ClkLua = "$Z\Lua"; $ClkLog = "$Z\console.txt"; $ClkShots = "$Z\Screenshots"
# (Dec 6 2026) -Manifest picks the start list (perf292_keep.txt; qa_keep_kitchen.txt starts in the West Point kitchen);
# -Extra "Folder:id,..." adds mods from Zomboid\mods to the folder and to the save copy's mod list (an add-on's checks).
param([int]$Level = 2, [string]$Ref = "main", [string]$Mode = "fullscreen4k", [int]$Width = 1280, [int]$Height = 800,
      [string]$Save = "$env:USERPROFILE\p292_save", [string]$Report = "", [string]$Manifest = "perf292_keep.txt",
      [string]$Extra = "")
$Qa = $PSScriptRoot
$Root = "$env:USERPROFILE\Zomboid\mods\ZeD-UI"
$Z = "$env:USERPROFILE\Zomboid"
$Stg = "$env:USERPROFILE\ZomboidStaged"
$Wt = "$env:USERPROFILE\p292_keep_tree"
$env:ZEDQA_NOSTEAM = "1"
if (Get-Process ProjectZomboid64 -ErrorAction SilentlyContinue) { Write-Output "the game is running, stop"; exit 2 }
Set-Location $Root
git worktree add --detach $Wt $Ref 2>&1 | Out-Null
Write-Output "tree: $(git -C $Wt rev-parse --short HEAD) ($Ref)"
if (Test-Path $Stg) { Remove-Item $Stg -Recurse -Force }
foreach ($d in "mods\ZeD-UI", "Lua", "Saves\Sandbox", "Screenshots") { New-Item -ItemType Directory -Force "$Stg\$d" | Out-Null }
Copy-Item "$Wt\42" "$Stg\mods\ZeD-UI\42" -Recurse
Copy-Item "$Wt\common" "$Stg\mods\ZeD-UI\common" -Recurse -ErrorAction SilentlyContinue
git worktree remove --force $Wt 2>&1 | Out-Null
foreach ($m in "ZeD-Loadouts", "Dishes", "ZeD_Picks") { Copy-Item "$Z\mods\$m" "$Stg\mods\$m" -Recurse }
Copy-Item $Save "$Stg\Saves\Sandbox\ZeD-QA" -Recurse
if (Test-Path "$Z\version.txt") { Copy-Item "$Z\version.txt" "$Stg\version.txt" }
Set-Content "$Stg\latestSave.ini" "ZeD-QA`r`nSandbox" -NoNewline
Copy-Item "$Z\mods\reset-mods-*.txt" "$Stg\mods\" -ErrorAction SilentlyContinue
$ids = @("ZeD_UI")
foreach ($e in ($Extra -split "," | Where-Object { $_ })) {
    $folder, $id = $e -split ":"
    Copy-Item "$Z\mods\$folder" "$Stg\mods\$folder" -Recurse
    Remove-Item "$Stg\mods\$folder\.git" -Recurse -Force -ErrorAction SilentlyContinue
    $ids += $id
    $mt = "$Stg\Saves\Sandbox\ZeD-QA\mods.txt"
    if ((Test-Path $mt) -and -not (Select-String -Path $mt -Pattern "mod = $id," -SimpleMatch -Quiet)) {
        (Get-Content $mt -Raw) -replace "(mods\s*\{[^}]*)\}", "`$1    mod = $id,`r`n}" | Set-Content $mt -NoNewline
    }
    Write-Output "extra mod: $folder ($id)"
}
$list = ($ids | ForEach-Object { "    mod = $_,`r`n" }) -join ""
Set-Content "$Stg\mods\default.txt" "VERSION = 1,`r`n`r`nmods`r`n{`r`n$list}`r`n`r`nmaps`r`n{`r`n}`r`n" -NoNewline
Set-Content "$Stg\Lua\zedqa.lock" "free" -NoNewline
$fps = @{ 2 = 30; 3 = 20 }[$Level]
$opt = (Get-Content "$Z\options.ini") | ForEach-Object {
    if ($_ -match '^uiRenderFPS=') { "uiRenderFPS=$(if ($fps) { $fps } else { 60 })" }
    elseif ($_ -match '^uiRenderOffscreen=') { "uiRenderOffscreen=true" } else { $_ } }
Set-Content "$Stg\options.ini" $opt
$mo = @((Get-Content "$Z\Lua\ModOptions.ini") | Where-Object { $_ -notmatch '\|ZeD_UI\|perfMode\|' })
$mo += "combobox|ZeD_UI|perfMode|$Level"
Set-Content "$Stg\Lua\ModOptions.ini" $mo
if ($fps) { Set-Content "$Stg\Lua\ZeD_perfmode_was.txt" "1 60 $fps" -NoNewline }
$man = "$Qa\$Manifest"
$runArgs = @("-NoProfile", "-File", "$Qa\zedqa_run.ps1", "-Manifest", $man, "-KeepOpen", "-Mode", $Mode)
if ($Mode -eq "windowed") { $runArgs += @("-Width", "$Width", "-Height", "$Height") }
if ($Report) { $runArgs += @("-Report", $Report) }
$env:ZEDQA_ZDIR = $Stg
& pwsh @runArgs 2>&1 | Select-Object -Last 4
Remove-Item Env:\ZEDQA_ZDIR -ErrorAction SilentlyContinue
