#!/usr/bin/env bash
# The 4K takes used in the film. One Godot at a time, foreground.
# round: unseeded (the game randomizes the enemies), so it is retried until the driver's assertions all pass;
#   every attempt starts from an empty film-appdata; failed attempts keep their logs (capture/attempts/), not their AVI.
# relaunch: a new process with the same film-appdata (not emptied), expecting the menu to show the round's best.
cd "$(dirname "$0")/.."
# Timing (only how long YunqiZ waits at safe moments, so the action lands on the narration):
ARGS="--menu=5.0 --gap=1.6 --f3wait=6.0 --after=3.5 --pause=6.5 --respawnwait=3.0 --victory=6.0"
cp scripts/film_driver.gd _scratch/cap-8780c5d/walkthrough/film_driver.gd
mkdir -p capture/attempts
for i in $(seq 1 ${1:-12}); do
  bash scripts/capture.sh round round 4k fresh "$ARGS" > /dev/null 2>&1; st=$?
  cp capture/round-inputs.jsonl capture/attempts/round-$i-inputs.jsonl; cp capture/round-run.txt capture/attempts/round-$i-run.txt
  echo "attempt $i exit=$st $(date '+%T') $(grep -E '"ev":"(FAIL|victory)"' capture/round-inputs.jsonl | cut -c1-140)" | tee -a capture/capture_all.log
  [ $st -eq 0 ] && break
  rm -f capture/round.avi
done
[ $st -eq 0 ] || exit $st
BEST=$(python -c "import json;print(next('Best: %.2f s'%e['round_time_s'] for e in map(json.loads,open('capture/round-inputs.jsonl')) if e['ev']=='victory').replace(' ','_'))")
bash scripts/capture.sh relaunch relaunch 4k keep "--menu=5.0 --gap=1.6 --expect=$BEST" > /dev/null 2>&1; st=$?
echo "relaunch exit=$st $(date '+%T') expect=$BEST" | tee -a capture/capture_all.log
exit $st
