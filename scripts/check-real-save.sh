#!/usr/bin/env bash
# Compares the real user-data folder with the snapshot taken before any save code,
# ignoring logs/, shader_cache/ and vulkan/ (pipeline caches, rewritten whenever a window renders): Godot writes a new log on every start and
# caches shaders when it renders, so those change on any run (seen in
# evidence/a10/real-userdir-before.txt). Everything else must be unchanged.
real="$APPDATA/Godot/app_userdata/walker-TANK"
before="${1:-evidence/a10/real-userdir-before.txt}"   # optional: a later snapshot
now=$(mktemp)
( cd "$real" && find . -type f ! -path "./logs/*" ! -path "./shader_cache/*" ! -path "./vulkan/*" -exec sha256sum {} \; | sort -k2 ) > "$now"
grep -v -e "\./logs/" -e "\./shader_cache/" -e "\./vulkan/" "$before" > "$now.before"
echo "save-relevant files before: $(wc -l < "$now.before"), now: $(wc -l < "$now")"
if diff "$now.before" "$now"; then echo "REAL SAVE FOLDER UNCHANGED"; status=0
else echo "REAL SAVE FOLDER CHANGED (lines above)"; status=1; fi
rm -f "$now" "$now.before"
exit $status
