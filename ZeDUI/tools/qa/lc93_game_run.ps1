#Requires -Version 7.0
<#
.SYNOPSIS
    Lua Console 93 1.0.1 in game on 42.23 (Dec 1 2026, QA; CHECK_luaconsole93.md Runs 1 and 2) and its Workshop
    gallery retaken (products/LuaConsole93/workshop/README.txt: shots 1-5 at 4K with the game's Font Size at 26 px,
    shot 6 at 1280x800 with the font size on Auto). Stages the product first. Each run on a throwaway copy of the QA
    save (Saves/Sandbox/ZeD-Shots-LuaConsole, deleted after) through zedqa_run.ps1:
      alone   ZeDQAShim + LuaConsole93 (the shim's bridge runs the check without ZeD-GUI)
      A       ZeD_UI then LuaConsole93
      B       LuaConsole93 then ZeD_UI
      gallery ZeDQAShim + LuaConsole93 + the three LC93Demo mods: gallery_lc93.lua at 4K, gallery_lc93_deck.lua at
              1280x800 (ZEDQA_FONTSIZE=6, Auto)
    The console's own files written by the runs (mod_storage/luaconsole93 and mod_storage/zed_ui) are listed, then
    removed. The new gallery pictures go to ZeDUI/workshop/luaconsole93/ (shotN_*.png).
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/lc93_game_run.ps1
#>
param([switch]$NoGallery, [switch]$GalleryOnly, [switch]$AloneOnly, [string]$BuildFrom = "")
$Z = "$env:USERPROFILE\Zomboid"; $repo = "$Z\mods\ZeD-UI"; $qa = "$repo\ZeDUI\tools\qa"; $reg = "$repo\ZeDUI\qa\regression"
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
$env:ZEDQA_NOSTEAM = "1"
$py = "$env:USERPROFILE\Documents\ComfyUI\.venv\Scripts\python.exe"
$lua = "$env:USERPROFILE\.vscode\extensions\actboy168.lua-debug-2.3.0-win32-x64\runtime\win32-x64\lua51\lua.exe"
# (-BuildFrom <a worktree>: stage the product from that checkout, e.g. a branch not yet on main)
Push-Location $(if ($BuildFrom) { $BuildFrom } else { $repo })
"== stage from $(Get-Location) $(Get-Date -Format HH:mm:ss)"
& $py -I ZeDUI/tools/products/build_luaconsole93.py --stage 2>&1 | Select-Object -Last 3
& $lua ZeDUI/tools/qa/luaconsole93_sim.lua 2>&1 | Select-Object -Last 1
& $py -I ZeDUI/tools/qa/kahlua_guard.py --path products/LuaConsole93/42/media/lua 2>&1 | Select-Object -Last 1
Pop-Location
"staged mod.info: " + ((Get-Content "$Z\mods\LuaConsole93\42\mod.info" | Select-String "modversion|name=") -join "; ")
$save = "$Z\Saves\Sandbox\ZeD-Shots-LuaConsole"
$stores = @("$Z\mod_storage\luaconsole93", "$Z\mod_storage\zed_ui")
function Snap() { $h = @{}; foreach ($d in $stores) { if (Test-Path $d) { Get-ChildItem $d -File | ForEach-Object { $h[$_.FullName] = $_.LastWriteTime } } }; $h }
function One($tag, $mods, $man, $mode, $fontEnv) {
    $before = Snap
    $t0 = Get-Date
    try {
        if (Test-Path $save) { throw "ZeD-Shots-LuaConsole is already there" }
        Copy-Item "$Z\Saves\Sandbox\ZeD-QA" $save -Recurse
        $txt = "VERSION = 1,`r`n`r`nmods`r`n{`r`n" + (($mods | ForEach-Object { "    mod = $_," }) -join "`r`n") + "`r`n}`r`n`r`nmaps`r`n{`r`n}`r`n"
        [IO.File]::WriteAllText("$save\mods.txt", $txt)
        "== $tag ($($mods -join ', ')) $(Get-Date -Format HH:mm:ss)"
        if ($fontEnv) { $env:ZEDQA_FONTSIZE = $fontEnv } else { Remove-Item Env:ZEDQA_FONTSIZE -EA SilentlyContinue }
        & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest "$qa\$man" @($mode) -ShotSave "ZeD-Shots-LuaConsole" -Report "$reg\$(Get-Date -Format yyyy-MM-dd)_lc93_$tag" 2>&1 | Select-Object -Last 2
        $l = ([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", ""
        [regex]::Matches($l, "ZEDQA lc93[ig] [^\r\n]*") | ForEach-Object { "   " + $_.Value.Substring(6) }
        [regex]::Matches($l, "\[Lua Console 93\][^\r\n]*") | Select-Object -First 6 | ForEach-Object { "   console: " + $_.Value }
        $nag = [regex]::Matches($l, "mod LuaConsole93 calls getFile(Writer|Reader)[^\r\n]*")
        "   42.23 nag lines for LuaConsole93: $($nag.Count)"; $nag | Select-Object -First 3 | ForEach-Object { "     " + $_.Value.Substring(0, [Math]::Min(160, $_.Value.Length)) }
        "   written to:"
        foreach ($d in $stores) { if (Test-Path $d) { Get-ChildItem $d -File | Where-Object { $_.LastWriteTime -gt $t0 } | ForEach-Object { "     " + $_.FullName.Replace($env:USERPROFILE, '%USERPROFILE%') } } }
    }
    finally {
        Remove-Item Env:ZEDQA_FONTSIZE -EA SilentlyContinue
        if (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) {
            if (Test-Path $save) { Remove-Item $save -Recurse -Force }
            # the run's own console files out again (new ones removed; files that were there before keep their content
            # unless the run rewrote them, which only the snippet and history files are, and those are put back by the
            # gallery script itself)
            foreach ($d in $stores) { if (Test-Path $d) { Get-ChildItem $d -File | Where-Object { -not $before.ContainsKey($_.FullName) -and ($_.Name -like "LuaConsole93_*" -or $_.Name -like "ZeD_console_*") } | Remove-Item -Force } }
        } else { "NOT put back: the game still runs" }
    }
}
$man1 = "$qa\lc93_game_zed.txt"; [IO.File]::WriteAllText($man1, "# ZeDUI/tools/qa/lc93_game_zed.txt  (Dec 1 2026, QA): ONLY through lc93_game_run.ps1.`r`nzedqa_lc93_game.lua | lc93i | timeout=180`r`n")
if (-not $GalleryOnly) {
One "alone" @("ZeDQAShim", "LuaConsole93") "lc93_game_zed.txt" @("-Mode", "fullscreen4k") $null
if (-not $AloneOnly) {
One "orderA" @("ZeD_UI", "LuaConsole93") "lc93_game_zed.txt" @("-Mode", "fullscreen4k") $null
One "orderB" @("LuaConsole93", "ZeD_UI") "lc93_game_zed.txt" @("-Mode", "fullscreen4k") $null
}
}
if (-not $NoGallery) {
    [IO.File]::WriteAllText("$qa\lc93_gallery_zed.txt", "# ZeDUI/tools/qa/lc93_gallery_zed.txt  (Dec 1 2026, QA): ONLY through lc93_game_run.ps1.`r`nzedqa_goto_westpoint.lua | gowp | timeout=120`r`ngallery_lc93.lua | lc93g | timeout=300`r`n")
    [IO.File]::WriteAllText("$qa\lc93_gallery_deck_zed.txt", "# ZeDUI/tools/qa/lc93_gallery_deck_zed.txt  (Dec 1 2026, QA): ONLY through lc93_game_run.ps1.`r`nzedqa_goto_westpoint.lua | gowp | timeout=120`r`ngallery_lc93_deck.lua | lc93g | timeout=300`r`n")
    $demo = @("ZeDQAShim", "LuaConsole93", "LC93DemoTrail", "LC93DemoStove", "LC93DemoRadio")
    One "gallery4k" $demo "lc93_gallery_zed.txt" @("-Mode", "fullscreen4k") $null
    One "gallerydeck" $demo "lc93_gallery_deck_zed.txt" @("-Mode", "windowed", "-Width", "1280", "-Height", "800") "6"
    $out = "$repo\ZeDUI\workshop\luaconsole93"
    foreach ($n in "shot1_log_filters", "shot2_error_open", "shot3_scratchpad", "shot4_suggestions", "shot5_commands", "shot6_deck") {
        $f = "$Z\Screenshots\lc93_$n.png"
        if ((Test-Path $f) -and (Get-Item $f).LastWriteTime -gt (Get-Date).AddHours(-1)) { Copy-Item $f "$out\$n.png" -Force; "   new $n.png" } else { "   MISSING a new $n" }
    }
}
Copy-Item "$Z\zed_backups\latestSave_director_20261114.ini" "$Z\latestSave.ini" -Force
"lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
"LC93 GAME DONE $(Get-Date -Format HH:mm:ss)"
