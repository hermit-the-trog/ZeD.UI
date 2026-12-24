#Requires -Version 7.0
<#
.SYNOPSIS
    ZeDUI/tools/qa/fm_hold_file.ps1  (Dec 23 2026, QA): makes one sandbox preset of the test game read only while a test script needs it.
.DESCRIPTION
    A script in the game prints a line; this reads the test game's console (as key_post.ps1 does) and sets or takes off the read only mark:
      ZEDQA FILE HOLD <number> <file>     the mark is set
      ZEDQA FILE FREE <number> <file>     the mark is taken off
    It answers in <test folder>\mod_storage\zed_ui\fm_hold_file.txt, where the script can read it: "<number> held", "<number> free", or
    "<number> refused, <why>".
    What it touches: only a file that lies directly in <test folder>\Sandbox Presets, is there already, and whose name starts with QAfm and
    ends in .cfg; and its own answer file. The test folder has to be one that stage_branch_run.ps1 made (it leaves a file that says so),
    and no part of the way may be a link to another place. Everything else is refused, and the answer says why.
    It is for one start of the game: it waits for the game that runs on the test folder (by its command line), and ends with it, or after
    -Minutes. At its end, also after Ctrl C, it takes the mark off every file it set it on. (Stopped by force it can not: the mark then
    stays on that one file until the next start of stage_branch_run.ps1, which empties the test folder.)
    It starts no game, stops no program and sends nothing.
.EXAMPLE
    pwsh -File fm_hold_file.ps1 -Minutes 20
#>
param([int]$Minutes = 20, [string]$Stg = "$($env:USERPROFILE)\ZomboidBranch")
$ErrorActionPreference = 'Stop'
$Stg = [IO.Path]::GetFullPath($Stg).TrimEnd('\')
$answers = "$Stg\mod_storage\zed_ui\fm_hold_file.txt"
$marked = [Collections.Generic.List[string]]::new()

function Get-Ours { Get-CimInstance Win32_Process -Filter "Name='ProjectZomboid64.exe'" | Where-Object { $_.CommandLine -like "*-cachedir=$Stg*" } | Select-Object -First 1 }
# a folder of the test folder that is really there, and no link: the item, or $null
function Get-Real([string]$path) {
    $i = Get-Item -LiteralPath $path -Force -ErrorAction SilentlyContinue
    if ($i -and -not ($i.Attributes -band [IO.FileAttributes]::ReparsePoint)) { $i }
}
# the one file that is meant, or the reason why not
function Resolve-Held([string]$name) {
    if ($name -notmatch '^QAfm[^\\/:*?"<>|]*\.cfg$') { return 'the name is not one of the script''s' }
    if (-not (Test-Path -LiteralPath "$Stg\made_by_stage_branch_run.txt" -PathType Leaf)) { return 'this is no folder of stage_branch_run.ps1' }
    if (-not (Get-Real $Stg)) { return 'the test folder is a link' }
    $dir = Get-Real "$Stg\Sandbox Presets"
    if (-not $dir) { return 'no folder Sandbox Presets of its own there' }
    $f = Get-Real "$Stg\Sandbox Presets\$name"
    if (-not $f -or $f.PSIsContainer) { return 'no such file there' }
    if ($f.DirectoryName -ne $dir.FullName) { return 'the file lies somewhere else' }
    return $f
}
function Write-Answer([string]$text) {
    if (-not (Get-Real $Stg)) { return }
    foreach ($d in "$Stg\mod_storage", "$Stg\mod_storage\zed_ui") {
        if (-not (Test-Path -LiteralPath $d)) { [void](New-Item -ItemType Directory -Path $d) }
        if (-not (Get-Real $d)) { return }
    }
    [IO.File]::WriteAllText($answers, "$text`n")
}
function Set-Mark([string]$what, [string]$number, [string]$name) {
    $f = Resolve-Held $name
    if ($f -is [string]) { Write-Answer "$number refused, $f"; return "refused, $f" }
    try {
        $on = $what -eq 'HOLD'
        if ($on -and -not $marked.Contains($f.FullName)) { $marked.Add($f.FullName) }
        $f.IsReadOnly = $on
        $f.Refresh()
        if ($f.IsReadOnly -ne $on) { throw 'the mark did not take' }
        if (-not $on) { [void]$marked.Remove($f.FullName) }
        $word = $on ? 'held' : 'free'
        Write-Answer "$number $word"
        return $word
    } catch { Write-Answer "$number refused, $($_.Exception.Message -replace '\s+', ' ')"; return "refused, $($_.Exception.Message)" }
}

"pid $PID, for the game on $(Split-Path $Stg -Leaf), $Minutes minutes at most"
$log, $end, $at, $seen, $born = "$Stg\console.txt", (Get-Date).AddMinutes($Minutes), 0L, $false, $null
try {
    while ((Get-Date) -lt $end) {
        $p = Get-Ours
        if (-not $p) { if ($seen) { break }; Start-Sleep 2; continue }
        if (-not $seen) { $seen = $true; $at = 0L; $born = $p.CreationDate; "$(Get-Date -Format HH:mm:ss) the game is there" }
        for ($i = 0; $i -lt 40; $i++) {
            Start-Sleep -Milliseconds 100
            $f = Get-Item -LiteralPath $log -ErrorAction SilentlyContinue
            if (-not $f -or $f.LastWriteTime -lt $born) { continue }
            if ($f.Length -lt $at) { $at = 0L }
            if ($f.Length -eq $at) { continue }
            try {
                $s = [IO.File]::Open($log, 'Open', 'Read', 'ReadWrite')
                try { [void]$s.Seek($at, 'Begin'); $b = [byte[]]::new($s.Length - $at); $n = $s.Read($b, 0, $b.Length) } finally { $s.Close() }
            } catch { continue }
            # (whole lines only, counted in bytes: the rest is read the next time)
            $cut = [Array]::LastIndexOf($b, [byte]10, [Math]::Max(0, $n - 1))
            if ($n -lt 1 -or $cut -lt 0) { continue }
            $at += $cut + 1
            foreach ($m in [regex]::Matches([Text.Encoding]::UTF8.GetString($b, 0, $cut), 'ZEDQA FILE (HOLD|FREE) (\d+) ([^\r\n]+)')) {
                $name = $m.Groups[3].Value.Trim()
                "$(Get-Date -Format HH:mm:ss) $($m.Groups[1].Value) $($m.Groups[2].Value) ${name}: $(Set-Mark $m.Groups[1].Value $m.Groups[2].Value $name)"
            }
        }
    }
} finally {
    foreach ($path in @($marked)) {
        $f = Get-Item -LiteralPath $path -Force -ErrorAction SilentlyContinue
        if ($f) { $f.IsReadOnly = $false; "the mark is off $($f.Name)" }
    }
    if ((Get-Real $Stg) -and (Test-Path -LiteralPath $answers)) { Remove-Item -LiteralPath $answers -Force }
}
"ended"
