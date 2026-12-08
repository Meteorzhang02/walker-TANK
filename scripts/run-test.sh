#!/usr/bin/env bash
# scripts/run-test.sh <test-file.gd> <fps|realtime> [timeout-seconds]
# Course A9 wrapper. Project path from GODOT_PROJECT (default "." because
# walker-TANK keeps project.godot at the repository root, not in godot/).
#   bash scripts/run-test.sh test_pins.gd 60
#   GODOT_PROJECT=teach/starter  bash scripts/run-test.sh check_e1_can_see.gd 60
#   GODOT_PROJECT=teach/solution bash scripts/run-test.sh check_e1_can_see.gd 60
set -o pipefail
project="${GODOT_PROJECT:-.}"
mkdir -p logs
GODOT="${GODOT:-/d/CSYE7270/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"
if [ "$project" = "." ]; then name="game"; else name="$(basename "$project")"; fi
if [ "$2" = "realtime" ]; then
	fps_args=(); tag="realtime"
else
	fps_args=(--fixed-fps "$2"); tag="${2}fps"
fi
log="logs/${name}_$(basename "$1" .gd)_${tag}.log"
timeout "${3:-120}" "$GODOT" --headless "${fps_args[@]}" --path "$project" --script "res://tests/$1" 2>&1 | tee "$log"
status=$?
if grep -qE "SHADER ERROR|SCRIPT ERROR|Failed loading resource" "$log"; then status=1; fi
exit $status
