#!/usr/bin/env bash
# scripts/run-baseline.sh: rerun every run listed in logs/a9-baseline.txt and compare
# exit code and PASS/FAIL counts with it. Exit status = number of runs that differ.
cd "$(dirname "$0")/.."
bad=0; n=0
while IFS= read -r line <&3; do
  line=${line%$'\r'}
  [[ "$line" =~ ^([a-z0-9_]+\.gd)\ @\ ([0-9]+):\ exit=([0-9]+)\ PASS=([0-9]+)\ FAIL=([0-9]+) ]] || continue
  t=${BASH_REMATCH[1]}; f=${BASH_REMATCH[2]}; ep=${BASH_REMATCH[4]}; ef=${BASH_REMATCH[5]}
  n=$((n+1))
  bash scripts/run-test.sh "$t" "$f" > /dev/null 2>&1; code=$?
  log="logs/game_$(basename "$t" .gd)_${f}fps.log"
  p=$(grep -c '^PASS' "$log"); fl=$(grep -c '^FAIL' "$log")
  if [ "$code" = 0 ] && [ "$p" = "$ep" ] && [ "$fl" = "$ef" ]; then s=OK; else s=DIFF; bad=$((bad+1)); fi
  echo "$s  $t @ $f: exit=$code PASS=$p (baseline $ep) FAIL=$fl"
done 3< logs/a9-baseline.txt
echo "BASELINE: $bad of $n runs differ"
exit $bad
