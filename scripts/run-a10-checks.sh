#!/usr/bin/env bash
# A10 check batch. Every Godot run goes through with-scratch.sh (user:// in ../scratch-appdata).
# One summary line per run; exit 1 if any run exits non-zero, has a SCRIPT/SHADER/loading error,
# or the baseline differs.
cd "$(dirname "$0")/.."
fail=0
run() {  # run <test.gd> <fps>
  local t=$1 f=$2 name=${1%.gd}
  if [ ! -f "tests/$t" ]; then echo "SKIP  $t (file missing)"; return; fi
  bash scripts/with-scratch.sh bash scripts/run-test.sh "$t" "$f" 300 > /dev/null 2>&1
  local c=$?
  local log="logs/game_${name}_${f}fps.log"
  local errs; errs=$(grep -cE 'SCRIPT ERROR|SHADER ERROR|Failed loading resource' "$log" 2>/dev/null)
  local res; res=$(grep -E '^RESULT' "$log" 2>/dev/null | tail -1)
  echo "$t @ $f: exit=$c errs=${errs:-?} ${res}"
  if [ "$c" -ne 0 ] || [ "${errs:-1}" != "0" ]; then fail=1; fi
}
echo "== import";   bash scripts/import-game.sh | tail -3
echo "== new A10 tests (30/60/144)"
for t in test_menu.gd test_pause.gd test_victory_keys.gd test_keyboard_aim.gd test_accept_guard.gd test_respawn_rules.gd test_respawn_message.gd; do for f in 30 60 144; do run "$t" "$f"; done; done
echo "== save tests (60)"; run test_save_store.gd 60; run test_save_isolation.gd 60
echo "== A9 AI tests (60)"
for t in pin r1_notice r2_wall r3_attack r4_lose r5_cover r6_wall_loss r7_stop r8_determinism f2_hysteresis debug r11_unstick; do run "test_ai_$t.gd" 60; done
echo "== baseline"
b=$(bash scripts/with-scratch.sh bash scripts/run-baseline.sh 2>&1 | grep -E '^BASELINE' | tail -1)
echo "$b"; case "$b" in *"0 of "*) ;; *) fail=1 ;; esac
echo "== OVERALL: $([ $fail -eq 0 ] && echo CLEAN || echo NOT CLEAN)"
exit $fail
