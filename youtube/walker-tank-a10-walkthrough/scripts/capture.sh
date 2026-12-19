#!/usr/bin/env bash
# Film capture runner (walker-tank-a10-walkthrough). Godot Movie Maker on the git-archive capture copy of 8780c5d,
# started at the game's own main scene (scenes/menu.tscn). APPDATA is always D:/CSYE7270/assignment2/film-appdata,
# so user://save.json goes there, never into the real %APPDATA%.
# usage: capture.sh NAME MODE [pilot|4k] [fresh|keep] ["--menu=S --hold=S --after=S --expect=Best:_46.32_s"]
#   fresh = empty film-appdata first (the round take: the menu must say "Best: none yet"); keep = reuse it (relaunch)
set -u
REEL="$(cd "$(dirname "$0")/.." && pwd)"
NAME=$1; MODE=$2; Q=${3:-pilot}; APP=${4:-keep}; EXTRA="${5:-}"
G="/d/CSYE7270/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe"
CAP="$REEL/_scratch/cap-8780c5d"
FA="/d/CSYE7270/assignment2/film-appdata"
if [ "$Q" = "4k" ]; then OUT="$REEL/capture"; RES=(--resolution 3840x2160); else OUT="$REEL/capture/_pilot"; RES=(--resolution 1280x720); fi
mkdir -p "$OUT"
if [ "$Q" = "4k" ]; then printf '[display]\n\nwindow/size/window_width_override=3840\nwindow/size/window_height_override=2160\n' > "$CAP/override.cfg"; else rm -f "$CAP/override.cfg"; fi
if [ "$APP" = "fresh" ]; then rm -rf "$FA"; mkdir -p "$FA"; fi
LOGW="$(cygpath -w "$OUT/$NAME-inputs.jsonl")"
{ echo "start $(date '+%F %T') $NAME mode=$MODE q=$Q appdata=$APP extra=$EXTRA"; echo "film-appdata before:"; find "$FA" -type f | sed 's/^/  /'; } | tee "$OUT/$NAME-run.txt"
APPDATA="D:/CSYE7270/assignment2/film-appdata" timeout 3600 "$G" --path "$CAP" "${RES[@]}" --write-movie "$(cygpath -w "$OUT/$NAME.avi")" \
  --fixed-fps 30 --quit-after 13500 -- --mode=$MODE "--log=$LOGW" $EXTRA >> "$OUT/$NAME-run.txt" 2>&1
st=$?
{ echo "exit=$st end $(date '+%F %T')"; echo "film-appdata after:"; find "$FA" -type f -newer "$OUT/$NAME-run.txt" -o -type f -name 'save*' | sed 's/^/  /'; f="$FA/Godot/app_userdata/walker-TANK/save.json"; [ -f "$f" ] && { echo "save.json: $(cat "$f")"; }; } | tee -a "$OUT/$NAME-run.txt"
exit $st
