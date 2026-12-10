# Pedagogical report: teaching an enemy-tank state machine

walker-TANK · CSYE 7270 Assignment 9 · Yunqi Zhang
Drafted by Claude chat from my brief, logs, `FRICTIONAL.md` and observations; checked by me (see `SOURCES.md`).

> **No tryout took place.** No real learner worked an exercise. Every statement below about how well the teaching works is a **prediction**, labelled as such. What is labelled *observed* comes from my own fresh-clone walkthrough, my playtest, and experiments on the teaching projects.

## 1. Learner, objectives, and the rationale for the progression

**Learner** (`CHANGE-BRIEF.md` §2). A programmer who has finished Assignments 1–7 of this course and written a small Godot 2D game, but has never written game AI. They know nodes, scenes, signals, `CharacterBody2D`, `_physics_process` and headless test output. They have not organised behaviour into a state machine, used a 2D ray query, chosen a decision clock, or made AI deterministic enough to test.

**Objectives** (`CHANGE-BRIEF.md` §3).

| # | After the tutorial, the learner can … | Exercise and check |
|---|---|---|
| LO1 | write `can_see()`: a distance limit plus a 2D ray, true only when the first hit is the target | E1, `check_e1_can_see.gd` |
| LO2 | order transitions by priority (cover > attack > chase > patrol) and explain why a hurt tank runs before it fires; apply hysteresis | E2, `check_e2_choose_state.gd` |
| LO3 | pick the nearest standing wall and compute the point on its far side from YunqiZ | E3, `check_e3_cover_point.gd` |
| LO4 | explain the 0.1 s decision clock on physics `delta`, and why `acc -= 0.1`, not `acc = 0` | Challenge (not checked headlessly) |

**Why this order** (tutorial §4). *See*, then *decide*, then *choose a position*: each exercise uses the one before. E1 isolates perception, the one piece that touches the physics engine. E2 is pure decision logic over a perception record, so a learner can get the priority table and hysteresis right without fighting rays. E3 adds a spatial calculation on top. LO4 is last and left to a Challenge because, in this project, the decision clock is frame-rate-independent by construction (physics stays at 60 Hz under `--fixed-fps`, brief R2); its effect only shows when the physics rate itself changes, so it is explained, demonstrated at 45 Hz, and not graded by a check.

## 2. Implementation analysis

### Architecture
- `scripts/enemy.gd` keeps the old guard first, every physics tick (no target, YunqiZ dead, level won → stop, no fire), then calls `fsm.tick(delta)`.
- `scripts/ai/enemy_fsm.gd` (RefCounted, preloaded): `enum State { PATROL, CHASE, ATTACK, TAKE_COVER }`.
  - **Clock:** `tick()` adds the physics `delta` to an accumulator; `while acc >= DECISION_TICK - 1e-9: acc -= DECISION_TICK; decide()`. Steering, aiming and firing run every tick.
  - **Perception:** distance plus one ray (the existing `_has_line_of_sight()`, mask `1 | 2`, own RID excluded).
  - **Decision:** the priority table with hysteresis — sight 420 px in / 480 px out, attack 300 px in / 340 px out — and a 2.0 s `LOSE_TIME` (20 decision ticks) from `CHASE` or `ATTACK` (brief R1, R3).
  - **Cover:** walls are found through a `covers` group added in `main.gd`; the cover point is `wall + (wall - player).normalized() * 44` on the nearest wall with `stage < 2`, with a detour round the wall's end when the wall is in the way (R2).
  - **Blocked tanks (R5/R11):** a tank that wants to move but moved < 2 px in 0.5 s detours round the wall it slid against (`CHASE`) or picks a new waypoint (`PATROL`). Added after my playtest.
  - **Writes:** only its own tank's `move_dir`, `aim_angle`, `reload_left` and its own fields; only `try_fire()` (R9, verified by a writer grep, exit 1).
- **Determinism:** `rng_seed` per enemy from `main.gd`'s `ai_seed` (`-1` keeps the game random); tests pin `--fixed-fps` and move YunqiZ only by injected input.
- **Debug view:** `scripts/ai/ai_debug_draw.gd`, F3: state name, 420/300 px circles, a green/red line of sight, the cover point. It reads state and writes nothing (`test_ai_debug.gd`: identical state sequence with the view on and off).
- **Second scenario:** `scenes/ai_cover_yard.tscn` (one enemy, three walls), built through `main.gd` layout exports; `main.tscn` is unchanged.

### Evidence
- 12 AI test files (pin, R1–R8, F2 hysteresis, debug view, R11), all exit 0 at 30, 60 and 144 fps; the 21 earlier runs unchanged (`BASELINE: 0 of 21 runs differ`).
- 9 of 9 deliberate FSM mutations caught (`logs/mutations/summary.txt`); the first round missed one (no attack hysteresis), which led to the F2 test.

### Measured cost
Wall time between physics frames, unpaced, headless, 3000 ticks per condition, i7-12700H, Godot 4.7.2 (brief R4; `logs/cost_ai_run1-3.log`).

| | run 1 | run 2 | run 3 |
|---|---|---|---|
| per enemy, worst case (12 engaged) − empty scene | 0.0143 ms | 0.0145 ms | 0.0143 ms |
| per enemy, AI alone (same 12, `target = null` subtracted) | 0.0083 ms | 0.0087 ms | 0.0084 ms |

Budget 0.05 ms per enemy per tick: **PASS**, at about 29 % of budget. A mixed case (9 patrolling, YunqiZ dying and respawning) costs more per tick (0.216–0.256 ms vs 0.175–0.178 ms), because moving tanks and respawning cost more than standing tanks casting rays; it is still within budget ((d − a)/12 = 0.018–0.021 ms).

### Limits
- **No pathfinding.** The detour goes round one wall's end; a tank boxed in by several walls can still be slow to get out. A* or a navigation mesh would be the next technique.
- **Thin-ray perception.** Sight is a single ray to YunqiZ's centre; a tank can "see" past a corner its body cannot pass (that is exactly the bug R11 fixed for movement, not for sight).
- **Cover point geometry.** Along a wall's long axis the 44 px point can sit inside the wall's footprint; the tank stops at the nearest reachable spot.
- **Cost measured on one machine, headless.** The debug view's draw cost and GPU time are not measured.
- **Same-process determinism** (R8) holds in Godot 4.7.2 here; it is not guaranteed by the engine.
- **The checks prove the code meets the checks,** not that the AI looks right; that was my own playtest with F3.

## 3. Predicted learner challenges against what was observed

| Predicted (brief §8) | Observed | Status |
|---|---|---|
| 1. The ray hits the tank itself if the exclude list is forgotten | **Does not happen in Godot 4.7.2.** With `[get_rid()]` removed, E1 still passed: a ray ignores the body it starts inside (`hit_from_inside = false`). E1 was redesigned to catch a missing collider check and a missing distance check (R6). | *Observed* (experiment), prediction wrong |
| 2. Priority order reversed (ATTACK before TAKE_COVER) | E2 catches it: "Expected TAKE_COVER, got ATTACK …" (session 12, deliberate wrong answer). Whether a learner makes this mistake is untested. | Check *observed*; learner behaviour *predicted* |
| 3. Cover offset sign reversed | E3 catches it with the reversed-sign message (session 12). Learner behaviour untested. | Check *observed*; learner *predicted* |
| 4. `acc = 0` instead of `acc -= 0.1` | Cannot show at 60 Hz physics, because 6 × 1/60 = 0.1; moved to a 45 Hz Challenge (R2). The Challenge runs: "17 decisions, mean interval 0.1000 s". | Design changed (*observed*); learner *predicted* |
| 5. Unable to read a headless failure | The tutorial walks through a real failure log (§9). No learner has read it. | *Predicted* |

**Fresh-clone walkthrough (observed, mine).** Following the tutorial exactly from a new clone: setup and the three checks worked; the Challenge command failed (`bash: godot: command not found`). Reading as a learner, I found four gaps: no file named for each exercise, no instruction to open the starter in the editor, the checks' Godot path hard-coded to my machine, and no statement of what success looks like. All four were fixed (tutorial §2, §5–7, §9, §10), and the Challenge re-run passed in the same clone.

**What a tryout would have tested, and did not.** Whether a learner who has never seen the code can write `can_see()` from the tutorial alone; whether the failure messages lead them to the mistake; how long each exercise takes; and whether LO4's explanation lands. These remain predictions.
