#!/usr/bin/env bash
# Try seeds at 4K until the mode's own end assertion passes; keeps the passing take as capture/NAME.avi.
cd "$(dirname "$0")/.."
NAME=$1; SCENE=$2; MODE=$3; EXTRA=$4; shift 4
for sd in "$@"; do
  bash scripts/capture.sh $NAME bb15755 $SCENE $MODE $sd 4k "$EXTRA" > /dev/null
  r=$(tail -1 capture/$NAME-run.txt)
  echo "$NAME seed $sd: $r $(grep -o '"ev":"FAIL"[^}]*' capture/$NAME-inputs.jsonl)"
  case "$r" in exit=0*) echo "$NAME OK seed $sd"; exit 0;; esac
done
exit 1
