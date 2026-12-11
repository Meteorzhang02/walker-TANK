#!/usr/bin/env bash
# Film capture runner (walker-tank-a9-fsm). Runs Godot Movie Maker on a git-archive capture copy.
# usage: capture.sh NAME REV SCENE MODE SEED [pilot|4k] ["--intro=S --hold=S --after=S --watch=S"]
#   pilot = 1280x720 window, AVI to capture/_pilot/; 4k = 3840x2160 window override, AVI to capture/
set -u
REEL="$(cd "$(dirname "$0")/.." && pwd)"
NAME=$1; REV=$2; SCENE=$3; MODE=$4; SEED=$5; Q=${6:-pilot}; EXTRA="${7:-}"
G="/d/CSYE7270/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe"
CAP="$REEL/_scratch/cap-$REV"
if [ "$Q" = "4k" ]; then OUT="$REEL/capture"; RES=(--resolution 3840x2160); else OUT="$REEL/capture/_pilot"; RES=(--resolution 1280x720); fi
mkdir -p "$OUT"
# 4K: override.cfg in the capture copy sets the window override (native 3840x2160 render, logical canvas
# 1280x720 under canvas_items stretch); pilots remove it.
if [ "$Q" = "4k" ]; then printf '[display]

window/size/window_width_override=3840
window/size/window_height_override=2160
' > "$CAP/override.cfg"; else rm -f "$CAP/override.cfg"; fi
LOGW="$(cygpath -w "$OUT/$NAME-inputs.jsonl")"
echo "start $(date '+%F %T') $NAME rev=$REV scene=$SCENE mode=$MODE seed=$SEED q=$Q extra=$EXTRA" | tee "$OUT/$NAME-run.txt"
timeout 3600 "$G" --path "$CAP" "${RES[@]}" --write-movie "$(cygpath -w "$OUT/$NAME.avi")" --fixed-fps 30 \
  --quit-after 9000 "res://scenes/$SCENE" -- --mode=$MODE --seed=$SEED "--log=$LOGW" $EXTRA >> "$OUT/$NAME-run.txt" 2>&1
st=$?
echo "exit=$st end $(date '+%F %T')" | tee -a "$OUT/$NAME-run.txt"
exit $st
