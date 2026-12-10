# ZeDUI/tools/qa/zedqa_308_common.ps1 (Dec 9 2026, QA): dot-sourced by the punch 308 runners.
# A load started from the menu (Play, Continue, New game) ends on the game's "click to start" screen, where the
# bridge never runs, so the menu runner's quit cannot close it and leaves default.txt and ModOptions.ini as it set
# them. These keep copies of those files, read console.txt while the game holds it open, and close only a game
# started after this run began, once its load is done.
$script:Z308 = "$env:USERPROFILE\Zomboid"
$script:Keep308 = @{}
function Save-308Settings {
    foreach ($f in @("$Z308\mods\default.txt", "$Z308\Lua\ModOptions.ini", "$Z308\Lua\zedqa.autoload")) {
        $script:Keep308[$f] = $(if (Test-Path -LiteralPath $f) { [IO.File]::ReadAllBytes($f) } else { $null })
    }
}
function Restore-308Settings {
    if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "   settings NOT put back: the game still runs"; return }
    foreach ($f in $script:Keep308.Keys) {
        $b = $script:Keep308[$f]
        if ($null -eq $b) { Remove-Item -LiteralPath $f -EA SilentlyContinue } else { [IO.File]::WriteAllBytes($f, $b) }
    }
    "   default.txt, ModOptions.ini and autoload put back (the run's own copies)"
}
# console.txt, read even while the game holds it open
function Read-308Console {
    $fs = [IO.File]::Open("$Z308\console.txt", [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite -bor [IO.FileShare]::Delete)
    try { $sr = New-Object IO.StreamReader($fs); return ($sr.ReadToEnd() -replace "`0", "") } finally { $fs.Close() }
}
# the game this run started (it began after $since): waits up to $waitSec for the load to finish, then closes it
function Stop-308Game([datetime]$since, [int]$waitSec = 150) {
    $p = Get-Process ProjectZomboid64 -EA SilentlyContinue | Where-Object { $_.StartTime -gt $since }
    if (-not $p) {
        if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "   a game runs that this run did not start: left alone" }
        return
    }
    $t = Get-Date
    while (((Get-Date) - $t).TotalSeconds -lt $waitSec -and -not ((Read-308Console) -match "game loading took")) { Start-Sleep -Seconds 3 }
    $done = (Read-308Console) -match "game loading took"
    "   the load " + $(if ($done) { "finished" } else { "did not finish in $waitSec s" }) + "; closing the game this run started (PID $($p.Id))"
    $p | Stop-Process -Force
    for ($i = 0; $i -lt 30 -and (Get-Process ProjectZomboid64 -EA SilentlyContinue); $i++) { Start-Sleep -Seconds 2 }
    Start-Sleep -Seconds 3   # (the listing can outlive the process by a moment)
    "   the game " + $(if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "is STILL running after 60 s" } else { "closed" })
}
