#Requires -Version 7.0
# ZeDUI/tools/qa/stage_branch_run.ps1  (Nov 15 2026, QA): run the game on a branch's ZeD (a worktree) plus another mod,
# from a separate game folder (-cachedir %USERPROFILE%\ZomboidBranch), so neither the shared main checkout nor the real
# Zomboid folder is touched. Same rig as batch_stage_true.ps1: the staged mods, the bridge, a copy of the test save and
# the options, then zedqa_run.ps1 with ZEDQA_ZDIR pointing there.
# The real lock (Zomboid\Lua\zedqa.lock) is still the one the sessions share: this script refuses to start while a game
# runs or the lock is busy, holds it "busy" for the run and puts it back to "free" after.
# Example (the Dishes mod on the dishwasher-faces branch):
#   pwsh -File stage_branch_run.ps1 -ZedDir "$env:USERPROFILE\Zomboid\mods\ZeD-UI\.claude\worktrees\dishwasher-faces" `
#        -ExtraMod "$env:USERPROFILE\Zomboid\Dishes" -ExtraId Dishes -Manifest <manifest.txt> -Report dishes_faces_4k
# Pass -Mode windowed -Width 1280 -Height 800 for a Deck-sized window (default: fullscreen4k).
# Ends with the runner's exit code: 0 every script passed, 1 not, 2 (or 3) not started.
param(
    [Parameter(Mandatory)] [string]$ZedDir,       # the worktree (holds 42\ and mod.info under it)
    [string]$ExtraMod = "",                       # another mod's folder (holds 42\), optional
    [string]$ExtraId = "",                        # that mod's id from its 42\mod.info
    [string]$ModFolders = "",                        # a file of more mods in load order, "<mod id> | <its folder>" a line; ZeD comes after them
    [string]$ExtraQaDir = "",                    # the add-on's own tests folder: its manifest may name scripts there by full path
    [Parameter(Mandatory)] [string]$Manifest,
    [Parameter(Mandatory)] [string]$Report,
    [string]$Mode = "fullscreen4k",
    [int]$Width = 0, [int]$Height = 0,
    [switch]$Uncapped,                            # no frame limit and no vsync, for times (in the staged options only)
    [switch]$NoDebug,                             # the game without -debug, as players run it, for times (the staged bridge arms anyway)
    [string]$Language = "",                       # the game's language, RU for one (in the staged options only)
    [int]$Rounds = 1,                             # the list so many times in one game, what is alive in memory counted after each
    [ValidatePattern('^$|^ZeD-Shots-[A-Za-z]+$')][string]$SaveAs = "",   # the copy of the test save under this name (a script in which the character dies asks for one)
    [switch]$ModsOff,                             # -ModFolders' mods are there but not turned on (the Mods screen's checks)
    [switch]$Menu,                                # the list's scripts are for the main menu: one start of the game each, their lines in the report
    [string]$Then = "",                           # a second list, run in a new start of the game on what the first left (save and reload)
    [string]$Stg = "$($env:USERPROFILE)\ZomboidBranch"
)
$Qa = $PSScriptRoot
$Root = "$($env:USERPROFILE)\Zomboid\mods\ZeD-UI"
$Z = "$($env:USERPROFILE)\Zomboid"
$LuaDir = "$Z\Lua"; $LockFile = "$LuaDir\zedqa.lock"
. "$Qa\zedqa_lib.ps1"
$Mark = "$Stg\made_by_stage_branch_run.txt"

if (Test-GameRunning) { "a game is running: not started"; exit 2 }
if (-not (Test-Path "$ZedDir\42\mod.info")) { "no 42\mod.info in $ZedDir"; exit 2 }
if ($ExtraMod -and -not (Test-Path "$ExtraMod\42\mod.info")) { "no 42\mod.info in $ExtraMod"; exit 2 }
$others = @()
if ($ModFolders) {
    $others = @(Get-Content -LiteralPath $ModFolders -ErrorAction Stop | Where-Object { $_.Trim() -and $_ -notmatch '^\s*#' } | ForEach-Object { $id, $from = $_ -split '\|', 2 | ForEach-Object Trim; [pscustomobject]@{ Id = $id; From = [Environment]::ExpandEnvironmentVariables("$from") } })
    # (a folder that is no full path is named from the list's own folder)
    $here = Split-Path -Parent (Resolve-Path -LiteralPath $ModFolders).Path
    foreach ($o in $others) { if ($o.From -and -not [IO.Path]::IsPathRooted($o.From)) { $o.From = Join-Path $here $o.From } }
    $gone = @($others | Where-Object { -not $_.From -or -not (Get-ChildItem -LiteralPath $_.From -Filter mod.info -Recurse -Depth 1 -ErrorAction SilentlyContinue) })
    if ($gone) { "no mod.info for $($gone.Id -join ', ') ($ModFolders)"; exit 2 }
}
if ((Test-Path $Stg) -and (Split-Path $Stg -Leaf) -ne "ZomboidBranch" -and -not (Test-Path $Mark)) { "$Stg is there and this script did not make it: not started (the folder is emptied for each run)"; exit 2 }
$held = Enter-Lock "stage_branch_run.ps1"
if ($held) { "$LockFile says $held`: not started"; exit 2 }

$code = 1
try {
    # a fresh game folder each run
    if (Test-Path $Stg) { Remove-Item $Stg -Recurse -Force }
    foreach ($d in "mods\ZeD-UI", "Lua", "Saves\Sandbox", "Screenshots") { New-Item -ItemType Directory -Force "$Stg\$d" | Out-Null }
    Set-Content $Mark "a test game folder: stage_branch_run.ps1 empties it for each run"
    # the branch's ZeD (42\ and an empty common\, as the Workshop layout has it), with the QA bridge from main
    Copy-Item "$ZedDir\42" "$Stg\mods\ZeD-UI\42" -Recurse
    New-Item -ItemType Directory -Force "$Stg\mods\ZeD-UI\common" | Out-Null
    Copy-Item "$Root\42\media\lua\client\ZeD\QABridge.lua" "$Stg\mods\ZeD-UI\42\media\lua\client\ZeD\" -Force
    if ($NoDebug) {
        $b = "$Stg\mods\ZeD-UI\42\media\lua\client\ZeD\QABridge.lua"; $was = [IO.File]::ReadAllText($b); $now = $was.Replace("isDebugEnabled and isDebugEnabled()", "true")
        if ($now -eq $was) { throw "the bridge does not ask for debug mode as it did: -NoDebug needs a look" }
        [IO.File]::WriteAllText($b, $now)
    }
    $ids = @("ZeD_UI")
    if ($ExtraMod) {
        $name = Split-Path $ExtraMod -Leaf
        New-Item -ItemType Directory -Force "$Stg\mods\$name" | Out-Null
        Copy-Item "$ExtraMod\42" "$Stg\mods\$name\42" -Recurse
        if (Test-Path "$ExtraMod\common") { Copy-Item "$ExtraMod\common" "$Stg\mods\$name\common" -Recurse }
        else { New-Item -ItemType Directory -Force "$Stg\mods\$name\common" | Out-Null }
        $ids += $ExtraId
    }
    foreach ($m in $others) {
        $to = "$Stg\mods\$($m.Id -replace '[^\w.-]', '_')"
        Copy-Item -LiteralPath $m.From $to -Recurse
        New-Item -ItemType Directory -Force "$to\common" | Out-Null
    }
    if (-not $ModsOff) { $ids = @($others | ForEach-Object Id) + $ids }
    # the test save, the options and the ZeD settings, copied (the originals are never written)
    $save = $(if ($SaveAs) { $SaveAs } else { "ZeD-QA" })
    Copy-Item "$Z\Saves\Sandbox\ZeD-QA" "$Stg\Saves\Sandbox\$save" -Recurse
    if ($Menu) { Copy-Item "$Z\Saves\Sandbox\ZeD-QA" "$Stg\Saves\Sandbox\$save-2" -Recurse }   # (Load game's checks want two)
    if ($Menu) { Copy-Item "$Z\Lua\keysB42.ini" "$Stg\Lua\keysB42.ini" -ErrorAction SilentlyContinue }         # (and the keyboard map's the file of keys)
    Copy-Item "$Z\options.ini" "$Stg\options.ini"
    if ($Uncapped) { [IO.File]::WriteAllText("$Stg\options.ini", ([IO.File]::ReadAllText("$Z\options.ini") -replace '(?m)^uncappedFPS=\w+', 'uncappedFPS=true' -replace '(?m)^vsync=\w+', 'vsync=false')) }
    if ($Language) { [IO.File]::WriteAllText("$Stg\options.ini", ([IO.File]::ReadAllText("$Stg\options.ini") -replace '(?m)^language=\w*', "language=$Language")) }
    if (Test-Path "$Z\version.txt") { Copy-Item "$Z\version.txt" "$Stg\version.txt" }
    Copy-Item "$Z\Lua\ModOptions.ini" "$Stg\Lua\ModOptions.ini" -ErrorAction SilentlyContinue
    Copy-Item "$Z\mods\reset-mods-*.txt" "$Stg\mods\" -ErrorAction SilentlyContinue   # (without it the game clears the mod list on its first start in a folder)
    $list = "VERSION = 1,`r`n`r`nmods`r`n{`r`n" + (($ids | ForEach-Object { "    mod = $_,`r`n" }) -join "") + "}`r`n`r`nmaps`r`n{`r`n}`r`n"
    Set-Content "$Stg\mods\default.txt" $list -NoNewline
    Set-Content "$Stg\Saves\Sandbox\$save\mods.txt" $list -NoNewline
    Set-Content "$Stg\latestSave.ini" "$save`r`nSandbox" -NoNewline
    Set-Content "$Stg\Lua\zedqa.lock" "free" -NoNewline
    "staged: $Stg (ZeD from $ZedDir$(if ($ExtraMod) { ", $ExtraId from $ExtraMod" })$(if ($others) { ", with $($others.Count) other mods from $ModFolders" }))"

    $env:ZEDQA_NOSTEAM = "1"
    if ($NoDebug) { $env:ZEDQA_NODEBUG = "1" }
    $env:ZEDQA_ZDIR = $Stg
    $ownQa = -not $env:ZEDQA_QADIR; if ($ownQa) { $env:ZEDQA_QADIR = $Qa }   # (the list's scripts come from this folder, not from the main checkout's)
    if ($ExtraQaDir) { $env:ZEDQA_EXTRA_QADIR = $ExtraQaDir }
    if ($Menu) {
        $code = 0; $m = $(if (Test-Path -LiteralPath $Manifest) { $Manifest } else { "$env:ZEDQA_QADIR\$Manifest" })
        $rep = $(if ([IO.Path]::IsPathRooted($Report)) { $Report } else { "$Root\ZeDUI\qa\regression\$Report.md" }); Set-Content -LiteralPath $rep "# Main menu scripts from $m on $ZedDir`n"
        Set-Content "$Stg\Lua\zedqa_menu_mods.txt" ""; if ($ids.Count -gt 1) { Set-Content "$Stg\Lua\zedqa_menu_mods.txt" @($ids -ne "ZeD_UI") }
        foreach ($line in @(Get-Content -LiteralPath $m -ErrorAction Stop | Where-Object { $_.Trim() -and $_ -notmatch '^\s*#' })) {
            $f, $tag, $more = $line -split '\|' | ForEach-Object Trim
            $a = @{ ModList = "$Stg\Lua\zedqa_menu_mods.txt"; Script = $(if ([IO.Path]::IsPathRooted($f)) { $f } else { "$env:ZEDQA_QADIR\$f" }); Tag = $tag; Width = $Width; Height = $Height }
            if ("$more" -match 'timeout=(\d+)') { $a.TimeoutSec = [int]$matches[1] }
            $said = @(& "$Qa\zedqa_menu_mods_run.ps1" @a | ForEach-Object { "$_" }); $one = $LASTEXITCODE
            Add-Content -LiteralPath $rep @("## $f`: $(if ($one) { "FAIL" } else { "PASS" })", "``````", $said, "``````", ""); $said; "$f`: exit $one"
            $code = [math]::Max($code, $one)
        }
    } else {
    $runArgs = @{ Manifest = $Manifest; Mode = $Mode; Report = $Report; Rounds = $Rounds }
    if ($SaveAs) { $runArgs.ShotSave = $SaveAs }
    if ($Width -gt 0) { $runArgs.Width = $Width; $runArgs.Height = $Height }
    if ($Then) { $env:ZEDQA_LEAVE = "1" }              # (the first start leaves its settings, keys and files for the second)
    & "$Qa\zedqa_run.ps1" @runArgs
    $code = $LASTEXITCODE
    Remove-Item Env:\ZEDQA_LEAVE -ErrorAction SilentlyContinue
    if ($Then -and $code -le 1) {
        $env:ZEDQA_KEEP_ADDITIONS = "1"                  # (and the second takes the settings as they are)
        $runArgs.Manifest = $Then; $runArgs.Report = $(if ($Report -match '\.md$') { $Report -replace '\.md$', '_after.md' } else { "${Report}_after" }); $runArgs.Rounds = 1
        & "$Qa\zedqa_run.ps1" @runArgs
        $code = [math]::Max($code, $LASTEXITCODE)
    }
    }
} finally {
    Remove-Item Env:\ZEDQA_ZDIR -ErrorAction SilentlyContinue
    if ($ownQa) { Remove-Item Env:\ZEDQA_QADIR -ErrorAction SilentlyContinue }
    Remove-Item Env:\ZEDQA_EXTRA_QADIR, Env:\ZEDQA_LEAVE, Env:\ZEDQA_KEEP_ADDITIONS, Env:\ZEDQA_NODEBUG -ErrorAction SilentlyContinue
    Exit-Lock "stage_branch_run.ps1"
    "screenshots: $Stg\Screenshots | console: $Stg\console.txt"
}
exit $code
