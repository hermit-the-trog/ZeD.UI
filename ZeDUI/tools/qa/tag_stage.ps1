#Requires -Version 7.0
<#
.SYNOPSIS
    A tagged ZeD build in front of the game without touching the repo or the real Zomboid folder (Dec 7 2026, QA; the way
    Build asked for the 1.0.23 stress test). It makes a git worktree of the tag outside mods (Zomboid/wt/<tag>), then a
    separate game folder (-cachedir, zedqa_run.ps1's ZEDQA_ZDIR) holding:
      mods/       ZeD-UI (the worktree's 42/, so mod.info says the tag's version), plus ZeD-Loadouts and Dishes as they
                  are now (the QA save's own mod list), and default.txt with ZeD_UI only, as the real folder has it
      the rest    the QA save, options.ini, latestSave.ini, version.txt, Lua/ModOptions.ini, mod_storage/zed_ui and the
                  reset-mods marker, copied from the real folder; its own zedqa.lock
    Then, with -Run, it holds the REAL folder's zedqa.lock (so no other session starts the game or fast-forwards main),
    runs hell_run.ps1 with ZEDQA_ZDIR set, and frees the lock after. The stage folder is left for a look; the next run
    remakes it.
        pwsh -File ZeDUI/tools/qa/tag_stage.ps1 -Tag v1.0.23 [-Run] [-Only 4k|deck] [-Out hell_v1023]
#>
param([string]$Tag = "v1.0.23", [string]$Stg = "", [switch]$Run, [string]$Only = "", [string]$Out = "")
$R = "$env:USERPROFILE\Zomboid"; $repo = "$R\mods\ZeD-UI"; $qa = "$repo\ZeDUI\tools\qa"
$short = $Tag -replace '[^0-9A-Za-z]', ''
if (-not $Stg) { $Stg = "$env:USERPROFILE\ZomboidQA$($short -replace '^v', '')" }
if (-not $Out) { $Out = "hell_$short" }
$wt = "$R\wt\$short"
$realLock = "$R\Lua\zedqa.lock"
function Test-GameFree {
    if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { Write-Host "STOP: the game runs"; return $false }
    $lk = (Get-Content $realLock -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { Write-Host "STOP: lock $lk"; return $false }
    return $true
}
# (staging needs no game: only -Run waits for the game to be shut and the lock free)
if (Test-Path "$Stg\Lua\zedqa.lock") { $sl = (Get-Content "$Stg\Lua\zedqa.lock" -Raw); if ($sl.Trim() -ne "free") { "STOP: the stage's own lock is $sl (a run in it?)"; exit 1 } }

# the worktree (a detached checkout of the tag; the main checkout is not touched)
if (-not (Test-Path "$wt\42\mod.info")) {
    & git -C $repo worktree add --detach $wt $Tag 2>&1 | Select-Object -Last 2
    if (-not (Test-Path "$wt\42\mod.info")) { "STOP: no worktree at $wt"; exit 1 }
}
$ver = (Select-String -Path "$wt\42\mod.info" -Pattern '^modversion=(.+)$').Matches[0].Groups[1].Value.Trim()
"worktree $wt : modversion $ver"

# the stage folder (remade each time; only a folder this script made is removed)
if (Test-Path $Stg) {
    if (-not (Test-Path "$Stg\.zedqa_stage")) { "STOP: $Stg is there and not a stage this script made"; exit 1 }
    Remove-Item $Stg -Recurse -Force
}
foreach ($d in "mods", "Lua", "Saves\Sandbox", "Screenshots", "mod_storage") { New-Item -ItemType Directory -Force "$Stg\$d" | Out-Null }
Set-Content "$Stg\.zedqa_stage" "made by tag_stage.ps1 for $Tag" -NoNewline
$null = robocopy "$wt\42" "$Stg\mods\ZeD-UI\42" /E /NFL /NDL /NJH /NJS /NP
foreach ($m in "ZeD-Loadouts", "Dishes") { $null = robocopy "$R\mods\$m" "$Stg\mods\$m" /E /XD .git /NFL /NDL /NJH /NJS /NP }
Copy-Item "$R\Saves\Sandbox\ZeD-QA" "$Stg\Saves\Sandbox\ZeD-QA" -Recurse
foreach ($f in "options.ini", "latestSave.ini", "version.txt") { if (Test-Path "$R\$f") { Copy-Item "$R\$f" "$Stg\$f" } }
Copy-Item "$R\Lua\ModOptions.ini" "$Stg\Lua\ModOptions.ini"
if (Test-Path "$R\mod_storage\zed_ui") { Copy-Item "$R\mod_storage\zed_ui" "$Stg\mod_storage\zed_ui" -Recurse }
Copy-Item "$R\mods\reset-mods-*.txt" "$Stg\mods\" -EA SilentlyContinue   # (without it the game clears the mod list on its first start in a folder)
Set-Content "$Stg\mods\default.txt" "VERSION = 1,`r`n`r`nmods`r`n{`r`n    mod = ZeD_UI,`r`n}`r`n`r`nmaps`r`n{`r`n}`r`n" -NoNewline
Set-Content "$Stg\Lua\zedqa.lock" "free" -NoNewline
$sv = (Select-String -Path "$Stg\mods\ZeD-UI\42\mod.info" -Pattern '^modversion=(.+)$').Matches[0].Groups[1].Value.Trim()
"stage $Stg : ZeD-UI $sv, ZeD-Loadouts, Dishes, the QA save"
if (-not $Run) { exit 0 }

# the run: the real lock held throughout
if (-not (Test-GameFree)) { exit 1 }
Set-Content $realLock "busy" -NoNewline
try {
    $env:ZEDQA_ZDIR = $Stg; $env:ZEDQA_NOSTEAM = "1"
    $a = @("-NoProfile", "-File", "$qa\hell_run.ps1", "-Out", $Out); if ($Only) { $a += @("-Only", $Only) }
    & pwsh @a 2>&1
    $con = ([IO.File]::ReadAllText("$Stg\console.txt")) -replace "`0", ""
    $mv = [regex]::Match($con, "ZeD[^\r\n]{0,40}1\.0\.\d+[^\r\n]{0,60}")
    "loaded (last console): " + $(if ($mv.Success) { $mv.Value } else { "no version line found" })
}
finally {
    Remove-Item Env:\ZEDQA_ZDIR -EA SilentlyContinue
    if (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) { Set-Content $realLock "free" -NoNewline; "real lock: free" }
    else { "real lock left busy: the game still runs" }
}
