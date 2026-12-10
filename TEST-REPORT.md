# TEST-REPORT — Assignment 9: enemy-tank FSM and its teaching projects

walker-TANK · Godot 4.7.2 stable (official) · Forward+ · Windows 11 · Intel i7-12700H, NVIDIA RTX 3060 Laptop GPU
Game source last changed: `373d2bc`. Final submitted revision: see `SUBMISSION.md`.
All runs through `scripts/run-test.sh`; physics stays at 60 ticks per second at every `--fixed-fps` (brief R2). Every result below is from my own runs unless marked.
Earlier test reports: `docs/` (by assignment).

## 1. Baseline (every earlier test, before and after)

`logs/a9-baseline.txt`, taken at `feff1be` before any A9 change: 21 runs, all exit 0, 0 failures. After every A9 change, `bash scripts/run-baseline.sh` reran all 21 and compared counts: **`BASELINE: 0 of 21 runs differ`** (last run after the R11 fix, 2026-12-10).

| Test | fps | PASS |
|---|---|---|
| test_hit_flash | 30, 60, 144 | 50 each |
| test_materials | 60 | 76 |
| check_tools_parse | 60 | 9 |
| check_a3_assets | 60 | 18 |
| test_sound_triggers | 60 | 8 |
| test_cover_hit_burst_config | 60 | 128 |
| test_cover_hit_burst_state | 30, 60, 144 | 82 each |
| test_damage_smoke_config | 60 | 76 |
| test_damage_smoke_state | 30, 60, 144 | 81 each |
| test_clip_readback | 60 | 49 |
| test_anim_states | 30, 60, 144 | 34 each |
| test_anim_edges | 60 | 27 |
| test_pins | 60 | 11 |

## 2. Technique behaviour (each observable rule)

| Test | Rule(s) | fps | Result |
|---|---|---|---|
| test_ai_pin | today's enemy behaviour; 3 assertions re-pinned (P5(d) first shot tick 2 → 6, P6(b), P7) in a separate commit | 30, 60, 144 | 56 / 56 |
| test_ai_r1_notice | R1 PATROL → CHASE within one decision tick | 30, 60, 144 | 48 / 48 |
| test_ai_r2_wall | R2 no chase through an intact wall; chase after it breaks | 30, 60, 144 | 9 / 9 |
| test_ai_r3_attack | R3 ATTACK stops; every shot with line of sight; literal 300 px; non-vacuous hidden phase | 30, 60, 144 | 14 / 14 |
| test_ai_r4_lose | R4 PATROL 2.0 s after last seen; case C via ATTACK (R3 revision) | 30, 60, 144 | 26 / 26 |
| test_ai_r5_cover | R5 TAKE_COVER at ≤ 40 %, far side, within 16 px | 30, 60, 144 | 25 / 25 |
| test_ai_r6_wall_loss | R6 next standing wall when the hiding wall breaks | 30, 60, 144 | 17 / 17 |
| test_ai_r7_stop | R7 stop on death / no target / level won | 30, 60, 144 | 51 / 51 |
| test_ai_r8_determinism | R8 same seed → same states and positions | 30, 60, 144 | 7 / 7 |
| test_ai_f2_hysteresis | F2 attack and sight boundaries | 30, 60, 144 | 19 / 19 |
| test_ai_debug | debug view toggles on `debug_ai`, changes nothing | 30, 60, 144 | 15 / 15 |
| test_ai_r11_unstick | R11 no tank blocked > 1.0 s (from my playtest) | 30, 60, 144 | 24 / 24; **before the fix: 20 passed, 4 failed** (`logs/r11_before_fix_60fps.log`) |

Forbidden-call grep over `tests/` (no test calls `decide(`, `choose_state(`, `cover_point(`, `can_see(`, `_has_line_of_sight(`): exit 1. R9 writer grep over `scripts/ai/`: exit 1.

**Mutation checks** (`scripts/mutate_ai.sh`, `logs/mutations/`): first round 6 of 7 caught (M6, no attack hysteresis, missed); after the F2 test, **9 of 9 caught**, each on the rule's own assertion.

## 3. Price

`tests/cost_ai.gd`, method of brief R4 (wall time between physics frames, unpaced, 60 warm-up + 3000 measured ticks per condition, 12 enemies, debug view off), three fresh processes:

| | run 1 | run 2 | run 3 |
|---|---|---|---|
| (b − a)/12, worst case, ms per enemy per tick | 0.0143 | 0.0145 | 0.0143 |
| (b − c)/12, AI alone | 0.0083 | 0.0087 | 0.0084 |
| budget 0.05 ms | PASS | PASS | PASS |

The first version read `Performance.TIME_PHYSICS_PROCESS`, which stayed 0 headless (the monitor updates about once a second); kept in the log, labelled, not used.

## 4. Exercise checks (starter must FAIL on an assertion, solution must PASS)

| Check | solution | starter |
|---|---|---|
| check_e1_can_see | PASS, exit 0 | FAIL (1), exit 1: "can_see returned false for YunqiZ in the open at 200 px — check the distance test …" |
| check_e2_choose_state | PASS, exit 0 | FAIL (5), exit 1: "Expected TAKE_COVER, got PATROL — TAKE_COVER has to come before ATTACK …" |
| check_e3_cover_point | PASS, exit 0 | FAIL (6), exit 1: "The cover point is on the player's side of the wall — the offset vector is reversed …" |

0 `SCRIPT ERROR` / parse errors / missing resources in any teaching log. The three checks are byte-identical in both projects; `diff` shows only `enemy_teach.gd`, `e2_choose_state.gd` and `e3_cover_point.gd` differ. Logs: `logs/solution_check_*_60fps.log`, `logs/starter_check_*_60fps.log`.
Wrong answers put into the solution and reverted: no collider check and no distance check (E1, `logs/mutation_e1_*`), no hysteresis and ATTACK before cover (E2), reversed sign and broken walls not skipped (E3) — each fails with its teaching message.

## 5. Debug visualization (HUMAN CHECK)

Played both scenarios with F3 on (2026-12-09/10). The state name, the green/red line and the cover-point cross matched what each tank was doing. Discovery, boundaries (no flicker at 300 or 420 px), taking cover on the far side, switching walls when one broke: as expected.

## 6. In play (HUMAN CHECK)

Both scenarios, several times. Boundaries held: YunqiZ's movement, firing, collision, hit flash, smoke, HUD count and victory screen unchanged.
**Observation that drove a change:** in the yard, a chasing enemy got stuck against a wall's end (screenshot). This became rule R11 (brief R5); the test failed first on the old code, then the fix.
**After the fix (my recheck in play, 2026-12-10, yard, F3 on):** the tank followed the wall to its end, came round and kept chasing; it did not get stuck.

## 7. Fresh-clone walkthrough (HUMAN CHECK)

New clone in `D:/CSYE7270/a9-walkthrough`, tutorial followed exactly (2026-12-10). Setup and all three starter checks worked as written. **Broke:** the Challenge command (`bash: godot: command not found`, exit 127). **Unclear on reading as a learner:** which file holds each function; how to open the starter in the editor; the checks' Godot path is hard-coded to my machine; what success looks like. **Changed:** tutorial §2 (`export GODOT`, open the starter, a file table), §5–7 (file per exercise), §9 (`RESULT: PASS` means done), §10 (`"$GODOT"`, where the output appears). **Re-walked:** the Challenge in the same clone printed "PATROL -> CHASE at physics tick 77 … mean interval 0.1000 s", exit 0.

## 8. Tryout (HUMAN CHECK)

**None.** No real learner worked an exercise. Every claim about how well the teaching works is labelled as predicted in `teach/REPORT.md`.
