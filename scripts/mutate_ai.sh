#!/usr/bin/env bash
# scripts/mutate_ai.sh: break the FSM on purpose, one mutation at a time, run the test
# that should catch it at 60 fps, save the log, and restore the file with git checkout.
# A mutation that leaves its test green is a hole in the tests.
cd "$(dirname "$0")/.."
mkdir -p logs/mutations
out=logs/mutations/summary.txt; : > "$out"
mutate() {  # id file old new test
  local id=$1 f=$2 old=$3 new=$4 t=$5
  python - "$f" "$old" "$new" << 'PY' || { echo "$id: could not apply (text not found once)" | tee -a "$out"; return; }
import sys; p, old, new = sys.argv[1:4]; s = open(p, encoding="utf-8").read()
assert s.count(old) == 1, s.count(old); open(p, "w", encoding="utf-8", newline="\n").write(s.replace(old, new))
PY
  bash scripts/run-test.sh "$t" 60 > /dev/null 2>&1; code=$?
  log="logs/game_$(basename "$t" .gd)_60fps.log"; cp "$log" "logs/mutations/${id}_$(basename "$t" .gd).log"
  if [ $code -ne 0 ]; then v="CAUGHT"; else v="MISSED"; fi
  echo "$id $v  $t: exit=$code $(grep -E '^RESULT' "$log" | tail -1) | first FAIL: $(grep -m1 '^FAIL' "$log" | cut -c1-90)" | tee -a "$out"
  git checkout -- "$f"
}
mutate M1_sight_200      scripts/ai/enemy_fsm.gd "const SIGHT_RANGE := 420.0" "const SIGHT_RANGE := 200.0" test_ai_r1_notice.gd
mutate M2_undo_R3        scripts/ai/enemy_fsm.gd "elif _sees or (engaged and" "elif _sees or (_state == State.CHASE and" test_ai_r4_lose.gd
mutate M3_lose_1s        scripts/ai/enemy_fsm.gd "const LOSE_DECISIONS := 20" "const LOSE_DECISIONS := 10" test_ai_r4_lose.gd
mutate M4_seed_ignored   scripts/enemy.gd        "if rng_seed == -1:" "if true:" test_ai_r8_determinism.gd
mutate M5_attack_300     scripts/ai/enemy_fsm.gd "const ATTACK_RANGE := 300.0" "const ATTACK_RANGE := 150.0" test_ai_r3_attack.gd
mutate M6_no_hyst_attack scripts/ai/enemy_fsm.gd "ATTACK_RANGE_EXIT if _state == State.ATTACK else ATTACK_RANGE" "ATTACK_RANGE" test_ai_f2_hysteresis.gd
mutate M7_no_hyst_sight  scripts/ai/enemy_fsm.gd "SIGHT_RANGE_EXIT if engaged else SIGHT_RANGE" "SIGHT_RANGE" test_ai_r4_lose.gd
mutate M8_cover_sign     scripts/ai/enemy_fsm.gd "_cover_point = cp + (cp - tp).normalized() * COVER_OFFSET" "_cover_point = cp + (tp - cp).normalized() * COVER_OFFSET" test_ai_r5_cover.gd
mutate M9_no_stage_filter scripts/ai/enemy_fsm.gd "if not is_instance_valid(c) or c.stage >= 2:" "if not is_instance_valid(c):" test_ai_r6_wall_loss.gd
echo "---- restored? (should print nothing)"; git status --short scripts/
