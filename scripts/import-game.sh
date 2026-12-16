#!/usr/bin/env bash
# Imports the game project once (registers new scripts, writes .uid files).
GODOT="${GODOT:-/d/CSYE7270/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"
timeout 300 "$GODOT" --headless --path . --import 2>&1 | tail -20
