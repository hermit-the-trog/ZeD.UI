#Requires -Version 7.0
# ZeDUI/tools/qa/night_stable_20261205.ps1  (Dec 5 2026, QA): the stress run before the [STABLE] 1.0.20 upload.
# Hermit, Dec 5 (through Build): "with that fix, can you do stress tests and get a release ready for stable?" Build froze
# the code at main c8530899c (mod.info 1.0.20): everything since stable 1.0.17 (Unstable 1.0.18 and 1.0.19: Lifestyle
# support, the DJ booth, the HUD fade, the desk stripes), punch 282 (the Deck's wagon bed) and 289 (a drag's blank
# drawer). One pass on frozen code, no fix-and-retest loops: the chain stops before a run if anything under 42/ differs
# from the frozen tree. QA's own 289 look (real pointer drags) runs by hand before this chain. Every run carries the FPS
# readout (zedqa_run.ps1).
#   1-5   the release test: 4K, the Deck (1280x800 window), 4K Large text, 4K High contrast + Large, 4K Light + Lite
#         (in Lite the Full-only checks fail by design)
#   6-7   Lifestyle: Hobbies with ZeD (lifestyle_hobbies_zed.txt, QA's real pointer: -Mouse): the art card, playlists, the
#         DJ booth (mouse and pad), the workbench, then the HUD fade; at 4K and at 1280x800
#   8-21  the main-menu scripts (mu_desk, mu_new, mu_ljh, mu_opt, mu_mods, mu_order; mmn the corkboard picture) at both
# -Pick "release test 4K","mu_desk 4K" runs only those.
param([string[]]$Pick)
$Qa = $PSScriptRoot
$Root = "$($env:USERPROFILE)\Zomboid\mods\ZeD-UI"
$Rep = "$Root\ZeDUI\qa\regression"
$Out = "$Root\ZeDUI\qa\night_stable_20261205.log"
$Lua = "$($env:USERPROFILE)\Zomboid\Lua"
$Shots = "$($env:USERPROFILE)\Zomboid\Screenshots"
$Keep = Join-Path $env:TEMP "qa_stable_1020_shots"; New-Item -ItemType Directory -Force $Keep | Out-Null
$Frozen = "c8530899c"
function Note($s) { $l = "$(Get-Date -Format HH:mm:ss) $s"; $l | Add-Content $Out; $l }
function Thawed {
    $d = (git -C $Root diff --name-only $Frozen -- 42) + (git -C $Root status --porcelain -- 42)
    return ($d | Where-Object { $_ }).Count -gt 0
}
# Which ZeD folder the game loaded (Build's worktree ZeD-UI-punch sits beside ZeD-UI with the same id)
function Loaded {
    $c = "$($env:USERPROFILE)\Zomboid\console.txt"
    if (-not (Test-Path $c)) { return "no console.txt" }
    $m = Select-String -Path $c -Pattern 'mods[/\\](ZeD-UI[^/\\]*)[/\\]42[/\\]' -AllMatches | ForEach-Object { $_.Matches } | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique
    return $(if ($m) { ($m -join ", ") } else { "no ZeD path in console.txt" })
}
# The menus write the director's files in Zomboid/Lua: keep the top-level ones (not QA's zedqa.*) and options.ini as
# bytes, put back any that changed, note any new one (as final_1019_20261204.ps1)
function Snap {
    $s = @{}
    foreach ($f in @(Get-ChildItem $Lua -File | Where-Object { $_.Name -notlike "zedqa*" }) + @(Get-Item "$($env:USERPROFILE)\Zomboid\options.ini")) { $s[$f.FullName] = [IO.File]::ReadAllBytes($f.FullName) }
    return $s
}
function PutBack($s) {
    foreach ($k in $s.Keys) {
        $now = $null
        if (Test-Path -LiteralPath $k) { $now = [IO.File]::ReadAllBytes($k) }
        $same = ($null -ne $now) -and ($now.Length -eq $s[$k].Length) -and ([Convert]::ToBase64String($now) -eq [Convert]::ToBase64String($s[$k]))
        if (-not $same) { [IO.File]::WriteAllBytes($k, $s[$k]); Note "   put back: $k" }
    }
    foreach ($f in @(Get-ChildItem $Lua -File | Where-Object { $_.Name -notlike "zedqa*" })) { if (-not $s.ContainsKey($f.FullName)) { Note "   new file (left): $($f.FullName)" } }
}
$env:ZEDQA_NOSTEAM = "1"
$P = "$Rep\2026-12-05_1020"
$runs = @(
    @{ n = "release test 4K"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\release_test.txt" -Mode fullscreen4k -Report "${P}_release_test_4k" } },
    @{ n = "release test Deck"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\release_test.txt" -Mode windowed -Width 1280 -Height 800 -Report "${P}_release_test_deck" } },
    @{ n = "release test 4K Large text"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\release_test_large.txt" -Mode fullscreen4k -Report "${P}_release_test_large_4k" } },
    @{ n = "release test 4K High contrast Large"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\release_test_hicon_large.txt" -Mode fullscreen4k -Report "${P}_release_test_hicon_large_4k" } },
    @{ n = "release test 4K Light Lite"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\release_test_light_lite.txt" -Mode fullscreen4k -Report "${P}_release_test_light_lite_4k" } },
    @{ n = "Lifestyle 4K"; dj = $true; f = { & pwsh -NoProfile -File "$Qa\lifestyle_side_run.ps1" -Man "lifestyle_hobbies_zed.txt" -Suffix "_1020" -Mouse } },
    @{ n = "Lifestyle 1280x800"; dj = $true; f = { & pwsh -NoProfile -File "$Qa\lifestyle_side_run.ps1" -Man "lifestyle_hobbies_zed.txt" -Width 1280 -Height 800 -Suffix "_1020" -Mouse } }
)
foreach ($size in @(@{ t = "4K"; a = @() }, @{ t = "1280x800"; a = @("-Width", "1280", "-Height", "800") })) {
    foreach ($m in "mu_desk", "mu_new", "mu_ljh", "mu_opt", "mu_mods", "mu_order", "mmn") {
        $script = $(if ($m -eq "mmn") { "zedqa_menunote_shot.lua" } else { "$m.lua" })
        $list = $(if ($m -eq "mu_order") { "mu_two_mods.txt" } else { "zed_only_mods.txt" })
        $runs += @{ n = "$m $($size.t)"; menu = $true; tag = $m; size = $size.t
            f = [scriptblock]::Create("& pwsh -NoProfile -File `"$Qa\zedqa_menu_mods_run.ps1`" -ModList `"$Qa\$list`" -Script `"$Qa\$script`" -Tag $m -TimeoutSec 900 $($size.a -join ' ')") }
    }
}
if ($Pick) { $Pick = @($Pick | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
if ($Pick) { $runs = @($runs | Where-Object { $_.n -in $Pick }) }
$bid = (Select-String -Path "E:\Project Zomboid\SteamApps\appmanifest_108600.acf" -Pattern '"buildid"\s+"(\d+)"').Matches[0].Groups[1].Value
Note "##### stress run for [STABLE] 1.0.20 (Steam build $bid) on $(git -C $Root rev-parse --short HEAD) (code $Frozen): $($runs.Count) runs"
foreach ($r in $runs) {
    if (Thawed) { Note "STOP: 42/ changed since ${Frozen}: nothing more runs"; break }
    if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { Note "STOP: a game is running: nothing more runs"; break }
    if ((Get-Content "$Lua\zedqa.lock" -Raw -EA SilentlyContinue) -match '^busy') { Note "STOP: the QA lock is busy: nothing more runs"; break }
    [IO.File]::WriteAllText("$($env:USERPROFILE)\Zomboid\latestSave.ini", "ZeD-QA`r`nSandbox")
    Note "##### $($r.n)"
    $snap = $(if ($r.menu) { Snap } else { $null })
    $t = Get-Date
    $o = & $r.f 2>&1
    $o | ForEach-Object { "   $_" } | Add-Content $Out
    if ($r.menu) {
        $z = @($o | ForEach-Object { "$_" } | Where-Object { $_ -match "^ZEDQA $($r.tag) " })
        $c = @{}; foreach ($k in "PASS", "FAIL", "SKIP", "NOTE", "ERR") { $c[$k] = @($z | Where-Object { $_ -match "^ZEDQA $($r.tag) $k\b" }).Count }
        $v = @($z | Where-Object { $_ -match 'VERDICT' }) | Select-Object -Last 1
        Note "   $($r.n): PASS $($c.PASS), FAIL $($c.FAIL), ERR $($c.ERR), SKIP $($c.SKIP), NOTE $($c.NOTE); $v; $(@($o | Where-Object { "$_" -match 'TIMEOUT' }).Count) timeout"
        @($z | Where-Object { $_ -match "^ZEDQA $($r.tag) (FAIL|ERR)\b" }) | Select-Object -First 12 | ForEach-Object { Note "   >> $_" }
        if (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) { PutBack $snap }
        if ($r.tag -eq "mmn" -and (Test-Path "$Shots\zqa_mmn_note.png")) { Copy-Item "$Shots\zqa_mmn_note.png" "$Keep\mmn_note_$($r.size).png" -Force; Note "   picture: $Keep\mmn_note_$($r.size).png" }
    } else {
        $o | Select-Object -Last 3 | ForEach-Object { Note "   $_" }
    }
    if ($r.dj) { Get-ChildItem $Shots -Filter "lsd*.png" | Where-Object { $_.LastWriteTime -gt $t } | Copy-Item -Destination $Keep -Force; Note "   pictures: $Keep (lsd*)" }
    Note "   ZeD loaded from: $(Loaded); took $([int]((Get-Date) - $t).TotalMinutes) min"
}
if (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) {
    Copy-Item "$($env:USERPROFILE)\Zomboid\zed_backups\latestSave_director_20261114.ini" "$($env:USERPROFILE)\Zomboid\latestSave.ini" -Force
    Note "latestSave.ini put back (the director's save)"
}
Note "##### ALL DONE"
