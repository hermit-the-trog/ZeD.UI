#Requires -Version 7.0
<#
.SYNOPSIS
    Stages ZeD UI for a Steam Workshop upload (Oct 19 2026).

.DESCRIPTION
    Builds Zomboid/Workshop/<-ItemFolder>/ from the checkout this script is in (the mod folder or a worktree):

        Workshop/ZeD-GUI/
            preview.png                 (copied from ZeDUI/tools/release/preview.png)
            stage.json                  (what this is: branch, commit, version, how many files; the send tools read it)
            workshop.txt                (NOT written here: ZeD's upload window writes it)
            Contents/mods/ZeD-UI/
                42/...                  (the version folder, game files only)
                common/                 (shared folder; B42 layout)
            Contents/mods/ZeD_Picks/    (ZeD picks: the empty helper mod the Mods screen
                                         writes picked files into; from ZeDUI/picks_mod/,
                                         copied as it is; Oct 24 2026)

    Only the mod goes up. At the root of the mod folder that is the version
    folders (names like 42 or 42.13) and common/; everything else there
    (.git, .claude, ZeDUI/, archive/, reference/, the .md / .html / .lnk files)
    is the project. Inside those folders the rules below leave out what the
    game never reads (tools, notes, test and backup art, dev-only Lua).

    Root mod.info: not needed and not made. Read from the game's own code
    (42.21.0 projectzomboid.jar): the mod list finds a mod by common/mod.info
    or <version folder>/mod.info (ZomboidFileSystem.getAllModFoldersAux), and
    the upload check (SteamWorkshopItem.validateModFolder) reads only those
    two places. A root mod.info is the Build 41 layout; adding one would make
    Build 41 offer the mod.

    Mirror: Workshop/<item>/Contents/ is deleted and rebuilt on every run, so
    files removed from the mod do not linger. workshop.txt is kept: after the
    first upload it holds the item's Workshop id, and without it the next
    Upload would create a second item.

    Refuses to run while the repo has a merge, rebase or cherry-pick in
    progress or conflicted files, when 42/ (or 42/mod.info) is missing, when
    any .java, .class or .jar sits in 42/ or common/ (ZeD is Lua only), or when
    what goes up has changes that are in no commit (-AllowDirty stages them for
    a look of your own; the send tools do not take such a stage).

.PARAMETER Version
    Stamps modversion= in the STAGED mod.info files only (the repo's 42/mod.info
    is never touched). Letters, digits and . _ + - only.

.PARAMETER DryRun
    Lists what would be copied, with sizes, and what is left out and why.
    Writes nothing.

.PARAMETER KeepDevTools
    Also ship the dev-only Lua (the F6 test window and the -debug QA bridge).

.PARAMETER Description
    The build's page text (a .bbcode file, e.g. ZeDUI/workshop/tester_description_0.3.0-beta1.bbcode): written into
    workshop.txt's description= lines, the id, tags and visibility kept. Refused past Steam's 8,000 characters (the
    game adds 58 for the Workshop and Mod ID lines). Warned when it does not name -Version. (Punch list 70, Nov 2 2026:
    t16 went to staging with t15's page text because staging kept the old one.)

.PARAMETER ChangeNote
    The build's change note (a .txt file): written into Zomboid/Lua/ZeD_workshop.txt, where ZeD's upload window
    finds it for the ZeD-UI folder.

.PARAMETER Title
    The item's title in workshop.txt (e.g. "ZeD-GUI [BETA]"). Left as it is when not given.

.PARAMETER Preview
    The preview picture to copy beside Contents/ instead of ZeDUI/tools/release/preview.png
    (e.g. ZeDUI/workshop/gallery/thumb_512_beta.png: red is a test build, yellow the beta, green the release;
    the game takes a square PNG of 256 or 512).

.PARAMETER ItemFolder
    Which item: ZeD-GUI (the stable one) or ZeD-GUI-Unstable. Always said.

.EXAMPLE
    pwsh -File ZeDUI/tools/release/stage_workshop.ps1 -ItemFolder ZeD-GUI -Version 1.1.8 -DryRun
.EXAMPLE
    pwsh -File ZeDUI/tools/release/stage_workshop.ps1 -ItemFolder ZeD-GUI-Unstable -Version 1.2.4
#>
[CmdletBinding()]
param(
    [string]$Version,
    [switch]$DryRun,
    [switch]$KeepDevTools,
    [string]$Description,
    [string]$ChangeNote,
    [string]$Title,
    [string]$Preview,
    [switch]$AllowDirty,
    [Parameter(Mandatory)][ValidateSet('ZeD-GUI', 'ZeD-GUI-Unstable')][string]$ItemFolder
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# ---------------------------------------------------------------------------
# Paths
# ---------------------------------------------------------------------------
$ModRoot   = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../../..'))         # this checkout (a worktree sits elsewhere)
$ModFolder = 'ZeD-UI'                                                             # the mod's folder for players
$Zomboid   = Join-Path $env:USERPROFILE 'Zomboid'                                 # (as release_1_0.py finds it)
$WsRoot    = Join-Path $Zomboid 'Workshop'
$ItemName  = $ItemFolder
$Item      = Join-Path $WsRoot $ItemName
$Contents  = Join-Path $Item 'Contents'
$Stage     = Join-Path $Contents (Join-Path 'mods' $ModFolder)
$PreviewArg = $Preview
$Preview   = if ($PreviewArg) { [IO.Path]::GetFullPath((Join-Path $ModRoot $PreviewArg)) } else { Join-Path $PSScriptRoot 'preview.png' }
$PicksSrc  = Join-Path $ModRoot 'ZeDUI/picks_mod/ZeD_Picks'                       # ZeD picks (ZeD_ModPicks.lua)
$PicksStage = Join-Path $Contents 'mods/ZeD_Picks'

function Fail([string]$msg) { Write-Host "REFUSED: $msg" -ForegroundColor Red; exit 1 }
function Warn([string]$msg) { Write-Host "WARNING: $msg" -ForegroundColor Yellow }
function Mb([double]$b) { '{0:N2} MB' -f ($b / 1MB) }

# ---------------------------------------------------------------------------
# What is left out (first matching rule names the reason)
#   $rel is the path inside the mod folder with forward slashes, e.g.
#   42/media/lua/client/ZeD/QABridge.lua
# ---------------------------------------------------------------------------
$ProjectDirs = @('.git', '.claude', '.vscode', '.idea', '__pycache__', '.svn')
$LitterNames = @('Thumbs.db', 'desktop.ini', '.DS_Store')
$ToolExts = @(
    '.py', '.pyc', '.pyo', '.ps1', '.psm1', '.psd1', '.bat', '.cmd', '.sh',     # tools
    '.md', '.html', '.htm', '.lnk', '.pdf', '.docx',                            # docs
    '.psd', '.kra', '.ase', '.aseprite', '.xcf', '.svg', '.ai', '.blend',       # art sources
    '.bak', '.orig', '.tmp', '.log',                                            # scratch
    '.zip', '.7z', '.rar', '.exe', '.dll', '.so', '.dylib', '.app'              # archives / binaries (the Workshop refuses several)
)
# Lua the game would load but players should not get: the F6 inventory test
# window (its header: "safe to remove from Workshop builds") and the -debug QA
# bridge that runs Zomboid/Lua/zedqa.lua. Nothing requires either.
$DevOnlyLua = @(
    '42/media/lua/client/ZeD/TestInventory.lua',
    '42/media/lua/client/ZeD/QABridge.lua'
)
# The Workshop's own refusal list (SteamWorkshopItem.validateFileTypes), checked on the result.
$WorkshopRefused = @('.exe', '.dll', '.bat', '.app', '.dylib', '.sh', '.so', '.zip')
# ZeD is Lua only. Java anywhere in the version folders or common/, shipped or
# left out, stops the run: the Workshop page promises no Java (Oct 21 2026).
$JavaExts = @('.java', '.class', '.jar')

function Get-ExcludeReason([string]$rel, [string[]]$topFiles) {
    $segs = $rel.Split('/')
    $name = $segs[-1]
    $ext  = [IO.Path]::GetExtension($name).ToLowerInvariant()
    foreach ($s in $segs[0..($segs.Count - 2)]) { if ($ProjectDirs -contains $s) { return "project folder ($s)" } }
    if ($LitterNames -contains $name -or $name.StartsWith('~$') -or $name.EndsWith('~')) { return 'OS / editor litter' }
    if ($ToolExts -contains $ext) { return "tool, doc or source file ($ext): the game does not read it" }
    if ($segs.Count -eq 2) {
        if ($topFiles -notcontains $name) { return 'loose file beside media/: the game reads only mod.info and its poster / icon there' }
    } elseif ($segs[1] -ne 'media') {
        return "outside media/ ($($segs[0])/$($segs[1])/): the game does not read it"
    }
    if ($rel -like '*/media/textures/*' -and $name -like 'test_*') { return 'test texture (test_*)' }
    if ($rel -like '*/media/textures/*' -and ($segs | Where-Object { $_ -like 'originals*' })) { return 'backup art (an originals* folder)' }
    if (-not $KeepDevTools -and $DevOnlyLua -contains $rel) { return 'dev-only Lua (use -KeepDevTools to ship it)' }
    return $null
}

# ---------------------------------------------------------------------------
# Checks before anything happens
# ---------------------------------------------------------------------------
$v42 = Join-Path $ModRoot '42'
if (-not (Test-Path -LiteralPath $v42 -PathType Container)) { Fail "$v42 is missing" }
if (-not (Test-Path -LiteralPath (Join-Path $v42 'mod.info') -PathType Leaf)) { Fail "$v42/mod.info is missing" }
if ($Version -and $Version -notmatch '^[A-Za-z0-9._+-]+$') { Fail "-Version '$Version': use letters, digits and . _ + - only" }

if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Fail 'git not found: what goes up cannot be checked' }
foreach ($marker in 'MERGE_HEAD', 'rebase-merge', 'rebase-apply', 'CHERRY_PICK_HEAD') {
    $p = (& git -C $ModRoot rev-parse --git-path $marker 2>$null)
    if ($LASTEXITCODE -eq 0 -and $p) {
        if (-not [IO.Path]::IsPathRooted($p)) { $p = Join-Path $ModRoot $p }
        if (Test-Path -LiteralPath $p) { Fail "the repo has a merge in progress ($marker); finish or abort it first" }
    }
}
$unmerged = @(& git -C $ModRoot ls-files -u 2>$null)
if ($unmerged.Count -gt 0) { Fail 'the repo has conflicted (unmerged) files' }
$dirty = @(& git -C $ModRoot status --porcelain -- 42 common ZeDUI/picks_mod LICENSE 2>$null)
if ($LASTEXITCODE -ne 0) { Fail 'git status failed: what goes up cannot be checked' }
if ($dirty.Count -gt 0 -and -not $AllowDirty) {
    foreach ($l in ($dirty | Select-Object -First 12)) { "    $l" }
    Fail "$($dirty.Count) changes that are in no commit (another session's work, maybe): commit or set them aside first"
}
$branch = "$(& git -C $ModRoot rev-parse --abbrev-ref HEAD)".Trim(); $commit = "$(& git -C $ModRoot rev-parse --short HEAD)".Trim()

# ---------------------------------------------------------------------------
# Collect: the version folders and common/ from the root; nothing else there
# ---------------------------------------------------------------------------
$rootDirs = Get-ChildItem -LiteralPath $ModRoot -Directory -Force |
    Where-Object { $_.Name -eq 'common' -or $_.Name -match '^\d+(\.\d+)*$' } | Sort-Object Name
$skippedRoot = Get-ChildItem -LiteralPath $ModRoot -Force |
    Where-Object { $rootDirs.Name -notcontains $_.Name } | ForEach-Object { if ($_.PSIsContainer) { "$($_.Name)/" } else { $_.Name } }

$copy = [System.Collections.Generic.List[object]]::new()
$excl = [System.Collections.Generic.List[object]]::new()
$modInfos = @()
foreach ($d in $rootDirs) {
    # mod.info and the poster / icon it names may sit beside media/
    $top = @('mod.info')
    $mi = Join-Path $d.FullName 'mod.info'
    if (Test-Path -LiteralPath $mi) {
        $modInfos += "$($d.Name)/mod.info"
        foreach ($line in Get-Content -LiteralPath $mi) {
            if ($line -match '^\s*(poster|icon)\s*=\s*(.+?)\s*$') { $top += $Matches[2] }
        }
    }
    foreach ($f in Get-ChildItem -LiteralPath $d.FullName -Recurse -File -Force) {
        $rel = [IO.Path]::GetRelativePath($ModRoot, $f.FullName).Replace('\', '/')
        $why = Get-ExcludeReason $rel $top
        $row = [pscustomobject]@{ Rel = $rel; Size = $f.Length; Full = $f.FullName; Why = $why }
        if ($why) { $excl.Add($row) } else { $copy.Add($row) }
    }
}
$copy = @($copy | Sort-Object Rel)

$java = @(@($copy) + @($excl) | Where-Object { $JavaExts -contains [IO.Path]::GetExtension($_.Rel).ToLowerInvariant() })
if ($java.Count -gt 0) { Fail ("ZeD ships Lua only; Java files found in the mod: " + ($java.Rel -join ', ')) }

$bad = @($copy | Where-Object { $WorkshopRefused -contains [IO.Path]::GetExtension($_.Rel).ToLowerInvariant() -and $_.Rel -notlike '*pyramid.zip' })
if ($bad.Count -gt 0) { Fail ("the Workshop refuses these file types: " + ($bad.Rel -join ', ')) }

$emptyCommon = (Test-Path -LiteralPath (Join-Path $ModRoot 'common')) -and -not ($copy | Where-Object { $_.Rel -like 'common/*' })

# the modversion that goes up
$srcInfo = Get-Content -LiteralPath (Join-Path $v42 'mod.info') -Raw
$srcVer = if ($srcInfo -match '(?m)^modversion=(.*?)\r?$') { $Matches[1] } else { '(none)' }
$upVer = if ($Version) { $Version } else { $srcVer }

# the page text, the change note and the title (punch list 70): read and checked before anything is written
$descLines = $null; $noteText = $null
$WsTxtPath = Join-Path $Item 'workshop.txt'
$KeepFile  = Join-Path $Zomboid 'Lua/ZeD_workshop.txt'
if ($Description) {
    $dp = [IO.Path]::GetFullPath((Join-Path $ModRoot $Description))
    if (-not (Test-Path -LiteralPath $dp)) { Fail "-Description: $dp not found" }
    $dt = ([IO.File]::ReadAllText($dp, [Text.Encoding]::UTF8)) -replace "`r", ''
    $dt = $dt.TrimEnd("`n")
    $room = 8000 - 58
    if ($dt.Length -gt $room) { Fail ("-Description: {0:N0} characters; Steam takes {1:N0} once the game adds its 58" -f $dt.Length, $room) }
    if ($Version -and -not $dt.Contains($Version)) { Warn "-Description does not name $Version (the page's version line)" }
    $descLines = $dt -split "`n"
}
if ($ChangeNote) {
    $cp = [IO.Path]::GetFullPath((Join-Path $ModRoot $ChangeNote))
    if (-not (Test-Path -LiteralPath $cp)) { Fail "-ChangeNote: $cp not found" }
    $noteText = (([IO.File]::ReadAllText($cp, [Text.Encoding]::UTF8)) -replace "`r", '').TrimEnd("`n")
    if ($Version -and -not $noteText.Contains($Version)) { Warn "-ChangeNote does not name $Version" }
}

# the preview picture: the game's uploader takes a square PNG of 256 or 512, 1000 KB at most
function Test-Preview([string]$path) {
    if (-not (Test-Path -LiteralPath $path)) { return 'missing (run make_preview.py)' }
    $b = [IO.File]::ReadAllBytes($path)
    if ($b.Length -gt 1000KB) { return "too big ($($b.Length) bytes; 1000 KB at most)" }
    if ($b.Length -lt 24 -or $b[0] -ne 0x89 -or $b[1] -ne 0x50 -or $b[2] -ne 0x4E -or $b[3] -ne 0x47) { return 'not a PNG' }
    $w = ([int]$b[16] -shl 24) -bor ([int]$b[17] -shl 16) -bor ([int]$b[18] -shl 8) -bor [int]$b[19]
    $h = ([int]$b[20] -shl 24) -bor ([int]$b[21] -shl 16) -bor ([int]$b[22] -shl 8) -bor [int]$b[23]
    if ($w -ne $h -or ($w -ne 256 -and $w -ne 512)) { return "${w} x ${h} (must be 256 x 256 or 512 x 512)" }
    return $null
}
$previewProblem = Test-Preview $Preview

# ---------------------------------------------------------------------------
# Dry run: the lists, nothing written
# ---------------------------------------------------------------------------
if ($DryRun) {
    Write-Host "DRY RUN: nothing is written. Would build $Stage" -ForegroundColor Cyan
    Write-Host ''
    Write-Host "WOULD COPY ($($copy.Count) files):"
    foreach ($r in $copy) { '{0,12:N0}  {1}' -f $r.Size, $r.Rel }
}

Write-Host ''
Write-Host "LEFT OUT at the root (project, not mod): $($skippedRoot -join '  ')"
Write-Host "LEFT OUT inside the mod ($($excl.Count) files):"
foreach ($g in ($excl | Group-Object Why | Sort-Object Name)) {
    Write-Host "  $($g.Name): $($g.Count)"
    if ($DryRun -or $g.Count -le 12) {
        foreach ($r in ($g.Group | Sort-Object Rel)) { '    {0,10:N0}  {1}' -f $r.Size, $r.Rel }
    } else {
        $dirs = $g.Group | ForEach-Object { ($_.Rel -split '/')[0..(($_.Rel -split '/').Count - 2)] -join '/' } | Sort-Object -Unique
        foreach ($dd in $dirs) { "    $dd/ ($(@($g.Group | Where-Object { $_.Rel -like "$dd/*" }).Count) files)" }
    }
}

if ($dirty.Count -gt 0) { Write-Host ''; Warn "$($dirty.Count) changes that are in no commit (-AllowDirty): for a look of your own, the send tools stop at it" }

# ---------------------------------------------------------------------------
# The real run
# ---------------------------------------------------------------------------
if (-not $DryRun) {
    # the wipe stays inside Zomboid/Workshop/<item>/Contents
    $full = [IO.Path]::GetFullPath($Contents)
    if (-not $full.StartsWith([IO.Path]::GetFullPath($WsRoot) + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
        Fail "staging path $full is not inside $WsRoot"
    }
    $Stamp = Join-Path $Item 'stage.json'
    if (Test-Path -LiteralPath $Stamp) { Remove-Item -LiteralPath $Stamp }                        # (written last: a run that stops half way leaves none)
    if (Test-Path -LiteralPath $Contents) { Remove-Item -LiteralPath $Contents -Recurse -Force }
    [void][IO.Directory]::CreateDirectory($Stage)

    foreach ($r in $copy) {
        $dest = Join-Path $Stage $r.Rel
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($dest))
        [IO.File]::Copy($r.Full, $dest, $true)
    }
    foreach ($d in $rootDirs) { [void][IO.Directory]::CreateDirectory((Join-Path $Stage $d.Name)) }   # empty ones too

    # Steam does not carry empty folders; early Build 42 builds would not list a mod
    # without common/. One small note keeps the folder (42.21 itself does not need it).
    if ($emptyCommon) {
        [IO.File]::WriteAllText((Join-Path $Stage 'common/placeholder.txt'),
            "ZeD UI keeps its files in 42/. This file only keeps common/ in the Workshop upload.`r`n",
            [Text.UTF8Encoding]::new($false))
    }

    # (Dec 22 2026, c53-O1: Homepage opens the page of the item the folder is for; stable went up with Unstable's)
    $pageId = if ($ItemName -eq 'ZeD-GUI') { '3848838351' } else { '3824968485' }
    foreach ($m in $modInfos) {
        $p = Join-Path $Stage $m
        $t = [IO.File]::ReadAllText($p)
        $t = [regex]::Replace($t, '(?m)^url=.*?(\r?)$', { param($mm) "url=https://steamcommunity.com/sharedfiles/filedetails/?id=$pageId" + $mm.Groups[1].Value })
        [IO.File]::WriteAllText($p, $t, [Text.UTF8Encoding]::new($false))
    }

    if ($Version) {
        foreach ($m in $modInfos) {
            $p = Join-Path $Stage $m
            $t = [IO.File]::ReadAllText($p)
            if ($t -match '(?m)^modversion=') {
                $t = [regex]::Replace($t, '(?m)^modversion=.*?(\r?)$', { param($mm) "modversion=$Version" + $mm.Groups[1].Value })
            } else {
                $nl = if ($t -match "`r`n") { "`r`n" } else { "`n" }
                if ($t.Length -gt 0 -and -not $t.EndsWith("`n")) { $t += $nl }
                $t += "modversion=$Version$nl"
            }
            [IO.File]::WriteAllText($p, $t, [Text.UTF8Encoding]::new($false))
        }
    }

    # the licence travels with the mod: the repo's LICENSE goes in as 42/media/LICENSE.txt
    # (a loose file beside media/ would be dropped above; the game ignores unknown files under media/)
    $lic = Join-Path $ModRoot 'LICENSE'
    if (Test-Path -LiteralPath $lic) {
        $licDest = Join-Path $Stage '42/media/LICENSE.txt'
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($licDest))
        [IO.File]::Copy($lic, $licDest, $true)
    } else { Warn "LICENSE not found at the mod root; the upload goes up without it" }

    # ZeD picks, the helper mod for file picks: its two files as they are
    if (Test-Path -LiteralPath (Join-Path $PicksSrc '42/mod.info')) {
        foreach ($f in Get-ChildItem -LiteralPath $PicksSrc -Recurse -File -Force) {
            $dest = Join-Path $PicksStage ([IO.Path]::GetRelativePath($PicksSrc, $f.FullName))
            [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($dest))
            [IO.File]::Copy($f.FullName, $dest, $true)
        }
        # (its Homepage opens the page of the item the folder is for, as ZeD-UI's own: menu2-8, Dec 22 2026)
        $p = Join-Path $PicksStage '42/mod.info'
        $t = [regex]::Replace([IO.File]::ReadAllText($p), '(?m)^url=.*?(\r?)$', { param($mm) "url=https://steamcommunity.com/sharedfiles/filedetails/?id=$pageId" + $mm.Groups[1].Value })
        [IO.File]::WriteAllText($p, $t, [Text.UTF8Encoding]::new($false))
    } else { Warn "ZeD picks not found at $PicksSrc; the Mods screen's file picks will be off for players" }

    if ($previewProblem) { Warn "preview.png $previewProblem; not copied (the Workshop will not take the item without it)" }
    else { Copy-Item -LiteralPath $Preview -Destination (Join-Path $Item 'preview.png') -Force }

    # workshop.txt: the title and the page text, the id, tags and visibility kept (UTF-8, no BOM, LF as the game writes)
    if ($descLines -or $Title) {
        if (-not (Test-Path -LiteralPath $WsTxtPath)) { Fail "workshop.txt not found at $WsTxtPath (the first Upload writes it)" }
        $old = ([IO.File]::ReadAllText($WsTxtPath, [Text.Encoding]::UTF8)) -replace "`r", ''
        $out = New-Object System.Collections.Generic.List[string]
        $descDone = $false
        foreach ($l in ($old.TrimEnd("`n") -split "`n")) {
            if ($Title -and $l.StartsWith('title=')) { $out.Add("title=$Title"); continue }
            if ($descLines -and $l.StartsWith('description=')) {
                if (-not $descDone) { foreach ($d in $descLines) { $out.Add("description=$d") }; $descDone = $true }
                continue
            }
            $out.Add($l)
        }
        if ($descLines -and -not $descDone) { foreach ($d in $descLines) { $out.Add("description=$d") } }
        [IO.File]::WriteAllText($WsTxtPath, (($out -join "`n") + "`n"), (New-Object Text.UTF8Encoding $false))
    }
    # the change note, where ZeD's upload window reads it (ZeD_MainMenuWorkshop.lua keepLoad: "note <folder>", "|" lines)
    if ($null -ne $noteText) {
        $k = "ZeD-UI Workshop window: the folder picked last, and the change notes not uploaded yet`npicked=$ItemName`nnote $ItemName`n"
        foreach ($l in ($noteText -split "`n")) { $k += "|$l`n" }
        [IO.File]::WriteAllText($KeepFile, $k, (New-Object Text.UTF8Encoding $false))
    }

    # what this is, for the send tools (release_1_0.py, require_stage)
    $files = @(Get-ChildItem -LiteralPath $Contents -Recurse -File -Force).Count
    [ordered]@{ branch = $branch; commit = $commit; version = $upVer; dirty = $dirty.Count; files = $files } | ConvertTo-Json | Set-Content -LiteralPath $Stamp
}

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
$total = ($copy | Measure-Object Size -Sum).Sum
if ($null -eq $total) { $total = 0 }
$wsTxt = Join-Path $Item 'workshop.txt'
$wsId = $null
if (Test-Path -LiteralPath $wsTxt) {
    $m = Select-String -LiteralPath $wsTxt -Pattern '^id=(\d+)' | Select-Object -First 1
    if ($m) { $wsId = $m.Matches[0].Groups[1].Value }
}

Write-Host ''
Write-Host '== SUMMARY ==' -ForegroundColor Cyan
"  {0} {1}" -f ($(if ($DryRun) { 'would stage' } else { 'staged' })), $Stage
"  files:       {0}{1}" -f $copy.Count, $(if ($emptyCommon) { ' (+ common/placeholder.txt)' } else { '' })
"  total:       {0} ({1:N0} bytes)" -f (Mb $total), $total
"  modversion:  {0}{1}" -f $upVer, $(if ($Version) { " (stamped in the staged copy; the repo keeps $srcVer)" } else { ' (as in the repo)' })
"  mod.info:    {0}" -f ($modInfos -join ', ')
"  ZeD picks:   {0}" -f $(if (Test-Path -LiteralPath (Join-Path $PicksSrc '42/mod.info')) { $(if ($DryRun) { 'would stage' } else { 'staged' }) + ' mods/ZeD_Picks (the helper mod for file picks)' } else { 'MISSING (ZeDUI/picks_mod/ZeD_Picks)' })
"  dev tools:   {0}" -f $(if ($KeepDevTools) { 'shipped (-KeepDevTools)' } else { 'left out' })
"  preview.png: {0}" -f $(if ($previewProblem) { $previewProblem } else { 'square PNG (256 or 512), ok' + $(if ($DryRun) { '' } else { ' (copied into the item folder)' }) })
"  page text:   {0}" -f $(if ($descLines) { "{0} ({1:N0} + 58 of 8,000 characters){2}" -f $Description, ($descLines -join "`n").Length, $(if ($DryRun) { ' would be written' } else { ' written into workshop.txt' }) } else { 'kept as it is in workshop.txt' })
"  title:       {0}" -f $(if ($Title) { $Title } else { 'kept as it is' })
"  change note: {0}" -f $(if ($null -ne $noteText) { "{0}{1}" -f $ChangeNote, $(if ($DryRun) { ' would be written' } else { ' written into Lua/ZeD_workshop.txt' }) } else { 'kept as it is in Lua/ZeD_workshop.txt' })
"  preview:     {0}" -f $Preview
"  workshop.txt: {0}" -f $(if ($wsId) { "kept; item id $wsId (Upload updates that item)" } elseif (Test-Path -LiteralPath $wsTxt) { 'kept; no id yet (the first Upload creates the item)' } else { 'none yet (ZeD''s upload window writes it on Save)' })
'  biggest files:'
foreach ($r in ($copy | Sort-Object Size -Descending | Select-Object -First 10)) { '    {0,10}  {1}' -f (Mb $r.Size), $r.Rel }
if (-not $DryRun) {
    Write-Host ''
    Warn 'The dev copy in Zomboid/mods wins over the staged copy (same mod id), so a normal game run tests the dev mod, not the stage: test the stage from its own -cachedir (ZomboidStaged). Remove Workshop/ZeD-UI/Contents after the upload.'
}
exit 0
