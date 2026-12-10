# Debugging guide: the enemy tank state machine

Every entry below happened while building walker-TANK's enemy FSM and this tutorial. Each gives the symptom, the check output or observation that revealed it, and the fix. Sources: `FRICTIONAL.md`, the logs under `logs/`, and `CHANGE-BRIEF.md` revisions R1–R6.

## A. Problems a learner can meet

### A1. A tank gets stuck against the end of a wall
- **Symptom.** In play with the debug view on (F3), an enemy tank chasing YunqiZ drove into the end of a wall and stayed there (my playtest, `scenes/ai_cover_yard.tscn`).
- **Revealed by.** `tests/test_ai_r11_unstick.gd` on the unfixed code (`logs/r11_before_fix_60fps.log`):
  `FAIL  R11 yard CHASE: … got 307 ticks (5.12 s) …` and `FAIL  R11 yard PATROL: … got 177 ticks (2.95 s) …`, limit 60 ticks (1.0 s).
- **Cause.** The line-of-sight ray cleared the wall's corner by 1 px, so the tank "saw" YunqiZ and steered straight at him, but its 16.6 px body hit the corner. A thin ray is not a tank-wide path check. Only `TAKE_COVER` had a path around walls.
- **Fix.** A tank that wants to move but moved less than 2 px in 0.5 s is *blocked*: in `CHASE` it detours to the nearer end of the blocking wall (found from the slide collision), in `PATROL` it picks a new waypoint (brief R5). After: longest blocked run 0.03 s / 0.10 s.

### A2. "My ray hits my own tank" — it does not, in Godot 4
- **Symptom.** None in play. The tutorial's first draft predicted that forgetting the exclude list makes the ray hit the tank itself.
- **Revealed by.** Removing `[get_rid()]` from the solution's `can_see()`: E1 still printed `RESULT: PASS (0 failure(s))`.
- **Cause.** A Godot 4 ray ignores the body it starts inside (`PhysicsRayQueryParameters2D.hit_from_inside` is `false` by default).
- **Fix.** E1 now catches the two mistakes that do happen: no collider comparison ("YunqiZ is behind a wall but can_see returned true…") and no distance check ("YunqiZ is 500 px away…") (brief R6, `logs/mutation_e1_*`). Keep the exclude list for rays that start outside the body, such as from the muzzle.

### A3. A wall counts as "seeing"
- **Symptom.** `can_see()` returns `true` when YunqiZ is behind a wall.
- **Revealed by.** E1, case "intact wall between them at 200 px": `YunqiZ is behind a wall but can_see returned true — the ray hit the wall first; compare hit.collider with the target.` (`logs/mutation_e1_no_collider_60fps.log`).
- **Fix.** Return `true` only when `hit.collider == target`, not when the ray hit anything.

### A4. The checks cannot find Godot on your machine
- **Symptom.** In my fresh-clone walkthrough the tutorial's Challenge command failed: `bash: godot: command not found` (exit 127). `scripts/run-test.sh` also defaults to the author's Godot path.
- **Fix.** `export GODOT="<your Godot 4.7.2 console executable>"` once per terminal; the tutorial's commands use `"$GODOT"` (tutorial §2, §10).

### A5. "I changed the frame rate and the physics did not change"
- **Symptom.** Tick arithmetic written for "2 ticks at 60 fps, 5 at 144" was wrong.
- **Revealed by.** `logs/game_test_anim_states_30fps.log` and `_144fps.log`: `INFO  physics ticks per second = 60` at both.
- **Cause.** `--fixed-fps` pins the rendered frame rate only; physics stays at 60 ticks per second.
- **Fix.** Compute tick counts from `Engine.physics_ticks_per_second` and the decision tick, never per frame rate (brief R2 item 1).

### A6. The tank flickers between ATTACK and CHASE at the boundary
- **Symptom (deliberate mutation).** With the 340 px exit replaced by 300 px, a tank parked at 305 px left ATTACK.
- **Revealed by.** `tests/test_ai_f2_hysteresis.gd`: `F2-A(b) exactly one switch into ATTACK | expected 1, got 3: k=54 CHASE>ATTACK at 292.0 px …` (`logs/mutations/M6_no_hyst_attack_test_ai_f2_hysteresis.log`).
- **Fix.** Enter at 300 px, leave at 340 px (hysteresis). The same for sight: 420 / 480 px.

### A7. A hurt tank in ATTACK forgot YunqiZ the moment a wall blocked its view
- **Symptom.** The first FSM sent a tank in `ATTACK` straight to `PATROL` after one decision tick without sight.
- **Revealed by.** The agent's report after session 4 (the spec held `LOSE_TIME` only in `CHASE`); later `test_ai_r4_lose.gd` case C, which fails with that behaviour (`logs/mutations/M2_undo_R3_test_ai_r4_lose.log`).
- **Fix.** Losing sight in `ATTACK` goes to `CHASE` with the 2 s `LOSE_TIME` (brief R3).

## B. Problems writing the checks

### B1. A test that passes on broken code
- **Symptom.** All six rule tests passed the first time they ran.
- **Revealed by.** Breaking the FSM on purpose (`scripts/mutate_ai.sh`): 6 of 7 mutations caught; M6 (no attack hysteresis) left every test green (`logs/mutations/summary.txt`, first run).
- **Fix.** A dedicated hysteresis test (A6); rerun: 9 of 9 caught.

### B2. A test that reads its expectation from the code it tests
- **Symptom.** With `ATTACK_RANGE` mutated to 150, R3's failure said "within 150 px".
- **Fix.** Assert the brief's numbers as literals (300 px), so a wrong constant cannot move the expectation.

### B3. An assertion that can never fail
- **Symptom.** R3(i) "never fires while hidden" passed, but the log showed 0 ticks where the other fire conditions held.
- **Fix.** Require the precondition too: the tank was reloaded, aimed and within 700 px on at least 30 hidden ticks.

### B4. "Prints nothing" is not proof
- **Symptom.** `grep -n "decide(" tests/` printed nothing.
- **Revealed by.** Its exit status: 2 (`grep: tests/: Is a directory`); it searched no file.
- **Fix.** `grep -rn`, and count "prints nothing" only with exit status 1.

### B5. The performance monitor read 0
- **Symptom.** `Performance.TIME_PHYSICS_PROCESS` was 0 on every tick of every condition.
- **Revealed by.** `logs/cost_ai_run2.log` (first version): `Engine fps 1`, 300 ticks in 0.07 s; the monitor updates about once a second.
- **Fix.** Measure wall time between `physics_frame` signals, on a worst case with all 12 tanks engaged (brief R4): 0.0143 ms per tank per tick.

### B6. The failing log was gone
- **Symptom.** The R11 failure before the fix was overwritten by the agent's later run of the same test.
- **Fix.** Stash the fix, rerun on the old code, save the log under its own name (`logs/r11_before_fix_60fps.log`), and commit it before the fix.

## C. Problems working with the coding agent

### C1. A summary that reported a command it was not allowed to run
- **Symptom.** Session 1's report said "When I ran it, grep printed 'Is a directory'".
- **Revealed by.** The session's `permission_denials`: both of its Bash calls were denied (`prompts/a9/session-1.jsonl`).
- **Fix.** Read the denials before trusting any "I ran it"; rerun the command yourself.

### C2. Every run denied by my own permission rule
- **Symptom.** Session 6 wrote six tests and ran none; 5 denials, including a control run.
- **Cause.** My allow rule `Bash(bash scripts/run-test.sh test_ai_r:*)` did not match.
- **Fix.** List the exact commands one by one in `--allowedTools`.
