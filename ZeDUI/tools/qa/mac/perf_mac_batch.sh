#!/bin/bash
# ZeDUI/tools/qa/mac/perf_mac_batch.sh  (Dec 7 2026, QA on the Mac laptop): perf292_batch.ps1's runs on macOS.
#   before    the v1.0.22 tag, no mode line
#   off       v1.0.23, Performance mode Off
#   lighter   v1.0.23, Lighter  (interface rate 30)
#   lightest  v1.0.23, Lightest (interface rate 20)
# Each in the Full style (perf292_full.txt) and the Lite style (perf292_lite.txt), every launch from a fresh staged folder
# with the same copy of the ZeD-QA save (built once by new_qa_save_mac.py in ~/ZomboidStaged_base).
#   perf_mac_batch.sh <report folder> [variants] [kinds] [stamp]
set -u
OUT="$1"; VARIANTS="${2:-before off lighter lightest}"; KINDS="${3:-full lite}"; STAMP="${4:-2026-12-07}"
HERE="$(cd "$(dirname "$0")" && pwd)"
QA="$(cd "$HERE/.." && pwd)"
SAVE="${ZEDQA_SAVE:-$HOME/ZomboidStaged_base/Saves/Sandbox/ZeD-QA}"   # (ZEDQA_SAVE: the crowded save)
MAN="${ZEDQA_MAN:-$QA/perf292_}"; NAME="${ZEDQA_NAME:-mac}"   # (the stress runs: ZEDQA_MAN=<mac>/perf_stress_ ZEDQA_NAME=mac_stress)
STG="$HOME/ZomboidStaged"
[ -d "$SAVE" ] || { echo "no base save at $SAVE"; exit 2; }
mkdir -p "$OUT"
for v in $VARIANTS; do
  case "$v" in before) REF=v1.0.22; L=0 ;; off) REF=v1.0.23; L=1 ;; lighter) REF=v1.0.23; L=2 ;; lightest) REF=v1.0.23; L=3 ;; *) echo "bad variant $v"; exit 2 ;; esac
  for k in $KINDS; do
    echo "$(date +%H:%M:%S) start $v $k"
    "$HERE/stage_mac.sh" "$STG" "$REF" "$L" "$SAVE" || exit 3
    python3 -I "$HERE/zedqa_run_mac.py" --zdir "$STG" --manifest "${MAN}$k.txt" \
      --report "$OUT/${STAMP}_${NAME}_${v}_${k}.md" --title "Mac laptop, $v, $k style (${REF})"
    echo "$(date +%H:%M:%S) end $v $k (exit $?)"
    cp -R "$STG/Screenshots" "$OUT/shots_${NAME}_${v}_${k}" 2>/dev/null
    n=0; while pgrep -f "Project Zomboid.app/Contents/MacOS/JavaAppLauncher" >/dev/null; do sleep 2; n=$((n+1)); [ $n -gt 60 ] && { echo "STOP: the game is still open after the run"; exit 4; }; done
  done
done
echo "$(date +%H:%M:%S) BATCH DONE"
