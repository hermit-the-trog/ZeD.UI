#Requires -Version 7.0
# ZeDUI/tools/qa/perf292_batch.ps1  (Dec 6 2026, QA; punch 292, performance mode): GROUNDWORK section 8's numbers, before
# and after, at 4K and 1280x800. Each variant runs from its own fresh separate game folder (-cachedir
# $env:USERPROFILE\ZomboidStaged, the route of batch_perf_b8a.ps1), so every run starts from the same copy of the ZeD-QA
# save and the real Zomboid folder (the director's options, ModOptions, saves) is never touched:
#   before  the v1.0.22 tag (what players have; before punch 292 step 1)
#   off     main at -After (step 1 and 2), performance mode Off
#   on      the same, mode On   (the game's interface rate 30, offscreen on: what the mode sets and saves)
#   strong  the same, mode Strong (rate 20)
# Two launches a variant and size: perf292_full.txt (perf_now, suite_perf, perf_micro, pfn) and perf292_lite.txt.
# The trees are scratch worktrees OUTSIDE Zomboid\mods (the shared checkout is never switched), removed after.
# Reports: ZeDUI/qa/regression/<Stamp>_p292_<variant>_<size>_<full|lite>.md. Nothing is staged or uploaded.
param(
    [string]$Variants = "before,off,on,strong",
    [string]$Sizes = "4k,deck",
    [string]$Kinds = "full,lite",
    [string]$After = "9e97dabee",
    [string]$Stamp = (Get-Date -Format "yyyy-MM-dd"),
    [string]$Log = ""
)
$Qa = $PSScriptRoot
$Root = "$env:USERPROFILE\Zomboid\mods\ZeD-UI"
$Z = "$env:USERPROFILE\Zomboid"
$Stg = "$env:USERPROFILE\ZomboidStaged"
$Trees = @{ before = "$env:USERPROFILE\p292_before"; after = "$env:USERPROFILE\p292_after" }
$SaveCopy = "$env:USERPROFILE\p292_save"
$env:ZEDQA_NOSTEAM = "1"
function Note($s) { $l = "$(Get-Date -Format HH:mm:ss) $s"; Write-Output $l; if ($Log) { Add-Content $Log $l } }
if (Get-Process ProjectZomboid64 -ErrorAction SilentlyContinue) { Note "the game is running, stop"; exit 2 }
Set-Location $Root
git worktree add --detach $Trees.before v1.0.22 2>&1 | Out-Null
git worktree add --detach $Trees.after $After 2>&1 | Out-Null
Note "trees: before $(git -C $Trees.before rev-parse --short HEAD) (v1.0.22), after $(git -C $Trees.after rev-parse --short HEAD)"
# one copy of the save for every run, taken once, so a run can never feed the next
if (Test-Path $SaveCopy) { Remove-Item $SaveCopy -Recurse -Force }
Copy-Item "$Z\Saves\Sandbox\ZeD-QA" $SaveCopy -Recurse
Note "save: Saves\Sandbox\ZeD-QA copied once to $SaveCopy"
$Level = @{ before = 0; off = 1; on = 2; strong = 3 }
$Fps = @{ on = 30; strong = 20 }
try {
    foreach ($size in ($Sizes -split ",")) {
        foreach ($v in ($Variants -split ",")) {
            foreach ($kind in ($Kinds -split ",")) {
                $tree = if ($v -eq "before") { $Trees.before } else { $Trees.after }
                if (Test-Path $Stg) { Remove-Item $Stg -Recurse -Force }
                foreach ($d in "mods\ZeD-UI", "Lua", "Saves\Sandbox", "Screenshots") { New-Item -ItemType Directory -Force "$Stg\$d" | Out-Null }
                Copy-Item "$tree\42" "$Stg\mods\ZeD-UI\42" -Recurse
                Copy-Item "$tree\common" "$Stg\mods\ZeD-UI\common" -Recurse -ErrorAction SilentlyContinue
                foreach ($m in "ZeD-Loadouts", "Dishes", "ZeD_Picks") { Copy-Item "$Z\mods\$m" "$Stg\mods\$m" -Recurse }   # (the save's own list: ZeD_UI, ZeDLoadouts, Dishes)
                Copy-Item $SaveCopy "$Stg\Saves\Sandbox\ZeD-QA" -Recurse
                foreach ($f in "latestSave.ini", "version.txt") { if (Test-Path "$Z\$f") { Copy-Item "$Z\$f" "$Stg\$f" } }
                Set-Content "$Stg\latestSave.ini" "ZeD-QA`r`nSandbox" -NoNewline
                Copy-Item "$Z\mods\reset-mods-*.txt" "$Stg\mods\" -ErrorAction SilentlyContinue   # (without it the game clears the mod list on its first start in a folder)
                Set-Content "$Stg\mods\default.txt" "VERSION = 1,`r`n`r`nmods`r`n{`r`n    mod = ZeD_UI,`r`n}`r`n`r`nmaps`r`n{`r`n}`r`n" -NoNewline
                Set-Content "$Stg\Lua\zedqa.lock" "free" -NoNewline
                # the game's options: the director's, with the interface rate the mode sets (offscreen on in every variant, as his are)
                $opt = (Get-Content "$Z\options.ini") | ForEach-Object {
                    if ($_ -match '^uiRenderFPS=') { "uiRenderFPS=$(if ($Fps[$v]) { $Fps[$v] } else { 60 })" }
                    elseif ($_ -match '^uiRenderOffscreen=') { "uiRenderOffscreen=true" }
                    else { $_ } }
                Set-Content "$Stg\options.ini" $opt
                # ZeD's settings: the director's, with the mode (the runner adds its scale and additions and keeps the rest)
                $mo = @((Get-Content "$Z\Lua\ModOptions.ini") | Where-Object { $_ -notmatch '\|ZeD_UI\|perfMode\|' })
                if ($Level[$v] -gt 0) { $mo += "combobox|ZeD_UI|perfMode|$($Level[$v])" }
                Set-Content "$Stg\Lua\ModOptions.ini" $mo
                if ($Fps[$v]) { Set-Content "$Stg\Lua\ZeD_perfmode_was.txt" "1 60 $($Fps[$v])" -NoNewline }   # (as the mode leaves it: the player's own were offscreen on, 60)
                $man = "$Qa\perf292_$kind.txt"
                $rep = "$Root\ZeDUI\qa\regression\${Stamp}_p292_${v}_${size}_$kind"
                $runArgs = @("-NoProfile", "-File", "$Qa\zedqa_run.ps1", "-Manifest", $man, "-Report", $rep)
                if ($size -eq "4k") { $runArgs += @("-Mode", "fullscreen4k") } else { $runArgs += @("-Mode", "windowed", "-Width", "1280", "-Height", "800") }
                Note "start $v $size $kind"
                $env:ZEDQA_ZDIR = $Stg
                $r = & pwsh @runArgs 2>&1
                Remove-Item Env:\ZEDQA_ZDIR -ErrorAction SilentlyContinue
                Note "end $v $size ${kind}: $(($r | Select-Object -Last 2) -join ' | ')"
                Copy-Item "$Stg\console.txt" "$env:TEMP\p292_console_${v}_${size}_$kind.txt" -Force -ErrorAction SilentlyContinue
                $wait = 0
                while ((Get-Process ProjectZomboid64 -ErrorAction SilentlyContinue) -and $wait -lt 60) { Start-Sleep 2; $wait += 2 }
                if (Get-Process ProjectZomboid64 -ErrorAction SilentlyContinue) { Note "the game is still open after the run, stop"; exit 3 }
            }
        }
    }
} finally {
    Remove-Item Env:\ZEDQA_ZDIR -ErrorAction SilentlyContinue
    Set-Location $Root
    git worktree remove --force $Trees.before 2>&1 | Out-Null
    git worktree remove --force $Trees.after 2>&1 | Out-Null
    Note "trees removed; the staged folder $Stg and the save copy $SaveCopy are left for a look (delete after)"
}
