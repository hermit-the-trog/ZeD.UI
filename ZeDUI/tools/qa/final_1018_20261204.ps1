#Requires -Version 7.0
# ZeDUI/tools/qa/final_1018_20261204.ps1  (Dec 4 2026, QA): the one final test before the 1.0.18 upload, on Build's
# frozen code (main 599f6cfc4, staged to Workshop/ZeD-GUI-Unstable as 1.0.18). No fix-retest loop: blockers go to
# Build as blockers, the rest after the upload.
#   1. release_test.txt at 4K and at 1280x800 (zedqa_run.ps1)
#   2. the main-menu scripts (mu_desk, mu_new, mu_ljh, mu_opt, mu_mods, mu_order; ZeD alone, mu_order with
#      LC93DemoStove too) and the corkboard picture (zedqa_menunote_shot.lua), at 4K and at 1280x800
#   3. the DJ deck on a pad at 1280x800 (lifestyle_dj_only.txt through lifestyle_side_run.ps1)
# -Pick "mu_desk 4K","release test 4K" runs only those.
param([string[]]$Pick)
$Qa = $PSScriptRoot
$Root = "$($env:USERPROFILE)\Zomboid\mods\ZeD-UI"
$Rep = "$Root\ZeDUI\qa\regression"
$Out = "$Root\ZeDUI\qa\final_1018_20261204.log"
$Lua = "$($env:USERPROFILE)\Zomboid\Lua"
$Shots = "$($env:USERPROFILE)\Zomboid\Screenshots"
$Keep = Join-Path $env:TEMP "qa_final_1018_shots"; New-Item -ItemType Directory -Force $Keep | Out-Null
$Frozen = "599f6cfc4"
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
# bytes, put back any that changed, note any new one
function Snap {
    $s = @{}
    foreach ($f in @(Get-ChildItem $Lua -File | Where-Object { $_.Name -notlike "zedqa*" }) + @(Get-Item "$($env:USERPROFILE)\Zomboid\options.ini")) { $s[$f.FullName] = [IO.File]::ReadAllBytes($f.FullName) }
    return $s
}
function PutBack($s) {
    foreach ($k in $s.Keys) {
        # (an assignment keeps an empty file's bytes an empty array; the first runs' $( ) gave $null and wrote 41 empty
        # files again, the same nothing, only their dates touched)
        $now = $null
        if (Test-Path -LiteralPath $k) { $now = [IO.File]::ReadAllBytes($k) }
        $same = ($null -ne $now) -and ($now.Length -eq $s[$k].Length) -and ([Convert]::ToBase64String($now) -eq [Convert]::ToBase64String($s[$k]))
        if (-not $same) { [IO.File]::WriteAllBytes($k, $s[$k]); Note "   put back: $k" }
    }
    foreach ($f in @(Get-ChildItem $Lua -File | Where-Object { $_.Name -notlike "zedqa*" })) { if (-not $s.ContainsKey($f.FullName)) { Note "   new file (left): $($f.FullName)" } }
}
$env:ZEDQA_NOSTEAM = "1"
$P = "$Rep\2026-12-04_1018"
$runs = @(
    # (Dec 4 2026: the release test would not start: punch 285's eleven ledger rows were TODO. QA wrote their checks
    # into rt_hud.lua (and the kit's hold on the fade); rt_hud alone first proves the new section)
    @{ n = "rt_hud alone 4K"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\rt_hud_only.txt" -Mode fullscreen4k -Report "${P}_rt_hud_4k" } },
    # (Dec 4 2026, after the upload: rt_hud's door section now finds a door out to 45 tiles; proved alone at both sizes)
    @{ n = "rt_hud door 4K"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\rt_hud_only.txt" -Mode fullscreen4k -Report "${P}_rt_hud_door_4k" } },
    @{ n = "rt_hud door 1280x800"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\rt_hud_only.txt" -Mode windowed -Width 1280 -Height 800 -Report "${P}_rt_hud_door_deck" } },
    @{ n = "release test 4K"; f ={ & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\release_test.txt" -Mode fullscreen4k -Report "${P}_release_test_4k" } },
    @{ n = "release test 1280x800"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\release_test.txt" -Mode windowed -Width 1280 -Height 800 -Report "${P}_release_test_deck" } },
    # (Dec 4 2026: rt_sys's "a changed setting is written to ModOptions.ini" read a stale copy in mod_storage/zed_ui,
    # left by the main-menu scripts' put-back (on 42.23 a mod's file write lands there and shadows the mod's later
    # reads, while the game reads Zomboid/Lua). With that copy moved aside, rt_sys alone proves the check)
    @{ n = "rt_sys alone 4K"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\rt_system_only.txt" -Mode fullscreen4k -Report "${P}_rt_sys_4k" } },
    # (after the upload: rt_sys right after a menu run, the case that failed, with the menu runner now putting its
    # mod_storage back; picked as a second chain after "mu_opt 4K")
    @{ n = "rt_sys after menu 4K"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\rt_system_only.txt" -Mode fullscreen4k -Report "${P}_rt_sys_after_menu_4k" } },
    @{ n = "rt_sys alone 1280x800"; f = { & pwsh -NoProfile -File "$Qa\zedqa_run.ps1" -Manifest "$Qa\rt_system_only.txt" -Mode windowed -Width 1280 -Height 800 -Report "${P}_rt_sys_deck" } }
)
foreach ($size in @(@{ t = "4K"; a = @() }, @{ t = "1280x800"; a = @("-Width", "1280", "-Height", "800") })) {
    foreach ($m in "mu_desk", "mu_new", "mu_ljh", "mu_opt", "mu_mods", "mu_order", "mmn") {
        $script = $(if ($m -eq "mmn") { "zedqa_menunote_shot.lua" } else { "$m.lua" })
        $list = $(if ($m -eq "mu_order") { "mu_two_mods.txt" } else { "zed_only_mods.txt" })
        $runs += @{ n = "$m $($size.t)"; menu = $true; tag = $m; size = $size.t
            f = [scriptblock]::Create("& pwsh -NoProfile -File `"$Qa\zedqa_menu_mods_run.ps1`" -ModList `"$Qa\$list`" -Script `"$Qa\$script`" -Tag $m -TimeoutSec 900 $($size.a -join ' ')") }
    }
}
$runs += @{ n = "DJ deck 1280x800"; dj = $true; f = { & pwsh -NoProfile -File "$Qa\lifestyle_side_run.ps1" -Man "lifestyle_dj_only.txt" -Width 1280 -Height 800 -Suffix "_1018" } }
if ($Pick) { $Pick = @($Pick | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
if ($Pick) { $runs = @($runs | Where-Object { $_.n -in $Pick }) }
$bid = (Select-String -Path "E:\Project Zomboid\SteamApps\appmanifest_108600.acf" -Pattern '"buildid"\s+"(\d+)"').Matches[0].Groups[1].Value
Note "##### final test for 1.0.18 (Steam build $bid) on $(git -C $Root rev-parse --short HEAD) (code $Frozen): $($runs.Count) runs"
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
