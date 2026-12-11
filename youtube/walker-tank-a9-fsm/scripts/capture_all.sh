#!/usr/bin/env bash
# The six 4K takes used in the film, with the per-take timing that lines the action up with the narration.
# One Godot at a time, foreground. a8 is unseeded (the old game randomizes), so it retries until YunqiZ survives.
cd "$(dirname "$0")/.."
bash scripts/capture.sh stuck_before c1606ca ai_cover_yard.tscn stuck 9154 4k
bash scripts/capture.sh stuck_after bb15755 ai_cover_yard.tscn stuck 9154 4k
bash scripts/capture.sh hyst bb15755 main.tscn hyst 9108 4k "--intro=3.0"
bash scripts/seed_search.sh s2 ai_cover_yard.tscn s2 "--watch=8.0" 202 201 204 205 206 207 208 209 210 211 212
bash scripts/seed_search.sh s1 main.tscn s1 "--intro=9.5 --hold=5.6 --after=7.5" 104 106 107 108 109 110 111 112 113 114 115
for i in 1 2 3 4 5; do bash scripts/capture.sh a8 13f70c2 main.tscn a8 -1 4k; tail -1 capture/a8-run.txt | grep -q "exit=0" && break; done
