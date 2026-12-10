#!/usr/bin/env bash
# scripts/import-teach.sh: import both teaching projects once (headless), so their
# scripts and scenes load in the checks. Run after creating or changing teach/ files.
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/d/CSYE7270/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"
for p in teach/starter teach/solution; do
  timeout 120 "$GODOT" --headless --path "$p" --import > "logs/import_$(basename "$p").log" 2>&1
  echo "import $p: exit=$? $(grep -cE 'SCRIPT ERROR|Parse Error|Failed loading' "logs/import_$(basename "$p").log") errors"
done
