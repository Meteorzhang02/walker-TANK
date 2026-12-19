#!/usr/bin/env bash
# Repeated 720p pilots of the round (tuning only; not used in the film). Prints the end of each log.
cd "$(dirname "$0")/.."
CAP=_scratch/cap-8780c5d
for i in $(seq 1 ${1:-5}); do
  cp scripts/film_driver.gd $CAP/walkthrough/film_driver.gd
  bash scripts/capture.sh pl$i round pilot fresh "${2:-}" > /dev/null 2>&1; st=$?
  echo "pl$i exit=$st $(grep -E '"ev":"(FAIL|victory|respawned)"' capture/_pilot/pl$i-inputs.jsonl | cut -c1-160 | tr '\n' ' ')"
done
