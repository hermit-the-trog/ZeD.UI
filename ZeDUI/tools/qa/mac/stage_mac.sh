#!/bin/bash
# ZeDUI/tools/qa/mac/stage_mac.sh  (Dec 7 2026, QA on the Mac laptop)
# Builds a separate game folder for one run (the route of perf292_batch.ps1), so the real ~/Zomboid is never touched.
#   stage_mac.sh <dest> <git tag or commit> <perf level 0|1|2|3> [save folder to copy in]
# level: 0 = no mode line (before the mode existed / Off by default), 1 = Off, 2 = Lighter (rate 30), 3 = Lightest (rate 20)
# Options: the player's own options.ini with fullscreen at the laptop screen's native size, English, a 120 fps cap (the
# PC's), the interface rate the mode sets, offscreen on. ZeD settings: the player's own ModOptions.ini with the UI scale
# on Auto and the mode line set. Mods: ZeD (from git), ZeD-Loadouts and Dishes (the QA save's list, from the Workshop
# copies on this Mac).
set -e
DEST="$1"; REF="$2"; LEVEL="$3"; SAVE="$4"
REPO="$(cd "$(dirname "$0")/../../../.." && pwd)"
Z="$HOME/Zomboid"
W="$HOME/Library/Application Support/Steam/steamapps/workshop/content/108600"
W_PX="${ZEDQA_W:-3456}"; H_PX="${ZEDQA_H:-2234}"
case "$LEVEL" in 2) RATE=30 ;; 3) RATE=20 ;; *) RATE=60 ;; esac
case "$DEST" in "$HOME"/ZomboidStaged*) ;; *) echo "refusing: dest must be under ~/ZomboidStaged*"; exit 2 ;; esac
rm -rf "$DEST"
mkdir -p "$DEST/mods/ZeD-UI/common" "$DEST/Lua" "$DEST/Saves/Sandbox" "$DEST/Screenshots"
git -C "$REPO" archive -o "$DEST/zed.tar" "$REF" 42
tar -x -f "$DEST/zed.tar" -C "$DEST/mods/ZeD-UI" && rm "$DEST/zed.tar"
cp -R "$W/3848812318/mods/ZeD-Loadouts" "$DEST/mods/ZeD-Loadouts"
cp -R "$W/3841270009/mods/Dishes" "$DEST/mods/Dishes"
cp "$Z/mods/reset-mods-42_00.txt" "$DEST/mods/"
printf 'VERSION = 1,\n\nmods\n{\n    mod = ZeD_UI,\n    mod = ZeDLoadouts,\n    mod = Dishes,\n}\n\nmaps\n{\n}\n' > "$DEST/mods/default.txt"
sed -e "s/^fullScreen=.*/fullScreen=true/" -e "s/^borderless=.*/borderless=false/" \
    -e "s/^width=.*/width=$W_PX/" -e "s/^height=.*/height=$H_PX/" \
    -e "s/^language=.*/language=EN/" -e "s/^frameRate=.*/frameRate=120/" \
    -e "s/^uiRenderFPS=.*/uiRenderFPS=$RATE/" -e "s/^uiRenderOffscreen=.*/uiRenderOffscreen=true/" \
    "$Z/options.ini" > "$DEST/options.ini"
for f in keysB42.ini ZeD_setup_seen.txt; do [ -f "$Z/Lua/$f" ] && cp "$Z/Lua/$f" "$DEST/Lua/$f"; done
grep -v -E '\|ZeD_UI\|(perfMode|uiScale)\|' "$Z/Lua/ModOptions.ini" > "$DEST/Lua/ModOptions.ini" || true
[ "$LEVEL" -gt 0 ] && echo "combobox|ZeD_UI|perfMode|$LEVEL" >> "$DEST/Lua/ModOptions.ini"
[ "$LEVEL" -ge 2 ] && printf '1 60 %s' "$RATE" > "$DEST/Lua/ZeD_perfmode_was.txt"
printf 'free' > "$DEST/Lua/zedqa.lock"
printf 'ZeD-QA\nSandbox' > "$DEST/latestSave.ini"
if [ -n "$SAVE" ]; then cp -R "$SAVE" "$DEST/Saves/Sandbox/ZeD-QA"; fi
echo "staged $DEST: ZeD $(grep '^modversion' "$DEST/mods/ZeD-UI/42/mod.info") ($REF), level $LEVEL, rate $RATE, ${W_PX}x${H_PX}"
