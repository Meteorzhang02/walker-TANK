# CHANGE-BRIEF — Assignment 9: a finite state machine for the enemy tanks, and a tutorial that teaches it

CSYE 7270 · Assignment 9 · walker-TANK · Godot 4.7.2 stable · Forward+ · Windows 11
Previous brief (Assignment 7) is kept in history at tag `a7`. This file is the contract for tag `a9`.
This brief is committed before the first agent prompt of Assignment 9.

Connection to Assignment 8: my pitch was "one finished level". Enemy tanks that decide what to do, instead of wandering at random, are part of that level, so this assignment is its first piece.

---

## 1. The technique

**What it is.** A finite state machine (FSM) that decides for each enemy tank. The tank is always in exactly one state: `PATROL`, `CHASE`, `ATTACK` or `TAKE_COVER`. On a fixed decision tick it reads what it can perceive (distance to YunqiZ, line of sight, its own health, which cover is still standing) and either stays or moves to another state. Each state sets the tank's `move_dir` and `aim_angle` and may call `try_fire()`.

**Why it is worth teaching.** An FSM is the first AI structure most game programmers meet, and the one they keep using. It is small enough to read in one file, it turns "the enemy should be smart" into rules that can be tested, and it teaches three ideas that carry over to behaviour trees and utility AI: perception (what the agent can know), decision (which rule wins when several apply), and the clock the decision runs on.

**Where it does real work.** It replaces the body of `enemy.gd` `_think()` (lines 18–33). Today every enemy tank wanders between random waypoints (lines 22–27), always turns its turret toward YunqiZ even through walls (line 29), and fires when aimed, reloaded, within 700 px and in line of sight (line 31). It never reacts to the player, never uses cover, and its random number generator is randomized (line 14), so no test can repeat a run. After this change the three enemy tanks in `scenes/main.tscn` patrol, notice YunqiZ only when they can see it, close in, stop to fire, and retreat behind standing brick cover when badly hurt. The destructible cover from Assignment 2 becomes part of the AI's decision: a wall that breaks stops being a hiding place.

## 2. The learner

The learner is a programmer who has finished Assignments 1–7 of this course and has written a small Godot 2D game in GDScript, but has never touched game AI. They are comfortable with nodes, scenes, signals, `CharacterBody2D` and `_physics_process`, and they can read headless test output; given an existing script such as `enemy.gd`, they can explain what it does line by line. What they have not done is this: organise enemy behaviour into a state machine; run a 2D ray query with `PhysicsRayQueryParameters2D`, especially its exclude list; and work out why a decision should run on a fixed tick rather than once every frame. They also have no experience making AI deterministic enough that a headless test can repeat it. That is why the seeded random numbers and the 0.1 s decision clock are taught together with the technique, not added afterwards.

## 3. Learning objectives

| # | After the tutorial, the learner can … | Exercise | Check |
|---|---|---|---|
| LO1 | write `can_see(target)` so that it checks distance and casts a 2D ray, excluding the tank itself, and say what each of the four ray-query parameters asks. | E1 | `teach/*/tests/check_e1_can_see.gd` |
| LO2 | order the state transitions by priority (cover > attack > chase > patrol), and explain why a hurt tank must be able to run before it is allowed to fire. | E2 | `teach/*/tests/check_e2_choose_state.gd` |
| LO3 | pick the nearest cover that is not yet broken (ignoring walls at `stage == 2`), and get the sign of the offset vector right to find the point on the side facing away from YunqiZ. | E3 | `teach/*/tests/check_e3_cover_point.gd` |
| LO4 | explain why decisions run on a 0.1 s tick accumulated from the physics `delta` (and why it is `acc -= 0.1`, not `acc = 0`), and how that makes switch times agree at 30, 60 and 144 fps. | (shown only in the film / tryout; the challenge asks the learner to measure the difference) | not checkable headlessly — shown by the learner's tryout or the challenge write-up |

## 4. Implementation specification

All numbers below are starting values. If a playtest shows one is wrong, I change it under *Revisions*, with the reason.

### 4.1 States and transitions

Priority, checked in this order on every decision tick; the first rule that holds wins:

| Priority | Condition (on a decision tick) | State |
|---|---|---|
| 0 | `target == null`, `target.is_dead`, `world == null` or `world.level_won` | no state change; `move_dir = 0`, no fire (today's line 19–21, kept) |
| 1 | `health <= 0.4 * max_health` and at least one cover with `stage < 2` exists | `TAKE_COVER` |
| 2 | can see YunqiZ and distance ≤ `ATTACK_RANGE` (300 px) | `ATTACK` |
| 3 | can see YunqiZ and distance ≤ `SIGHT_RANGE` (420 px), or in `CHASE` and YunqiZ was seen less than `LOSE_TIME` (2.0 s) ago | `CHASE` |
| 4 | otherwise | `PATROL` |

Hysteresis: a tank already in `CHASE` or `ATTACK` keeps "in range" until distance > `SIGHT_RANGE_EXIT` (480 px) or > `ATTACK_RANGE_EXIT` (340 px), so a player parked on the boundary does not flip the state every tick.

"Can see" = distance ≤ the range **and** a ray from the tank to YunqiZ on collision mask `1 | 2`, excluding the tank's own RID, hits YunqiZ first (the existing `_has_line_of_sight()`, lines 36–39, kept).

What each state does, every physics tick:

- `PATROL`: today's waypoint wander (lines 22–27) with the seeded RNG. Turret aims along the movement direction.
- `CHASE`: drive toward YunqiZ's last seen position. Turret aims at YunqiZ while seen.
- `ATTACK`: `move_dir = 0`; turret turns toward YunqiZ at today's rate (line 29).
- `TAKE_COVER`: drive to the cover point; on arrival (within 16 px) stop. Turret aims at YunqiZ while seen.
- Firing, in `CHASE`, `ATTACK` and `TAKE_COVER`: today's rule unchanged (line 31–33: reloaded, within 700 px, aimed within 0.15 rad, line of sight; reload `reload_time + rand(0, 1)`). `PATROL` never fires.

Cover point: among covers with `stage < 2`, the one nearest the tank; the point is `cover.global_position + (cover.global_position - player.global_position).normalized() * 44` (the far side of the wall from YunqiZ). Re-picked on every decision tick, so it follows the player and drops a wall the moment it breaks.

### 4.2 The clock

Perception and transitions run on a **decision tick of 0.1 s**, accumulated from the physics `delta` in `_think()` (`acc += delta; while acc >= 0.1: acc -= 0.1; decide()`). Steering, aiming and firing run every physics tick, as today. So decisions happen at the same game times at 30, 60 and 144 fps, and an injected input is seen 1 tick later at 60/144 and 2 ticks later at 30 (CLAUDE.md, headless facts).

### 4.3 Determinism

- `enemy.gd` gets `var rng_seed := -1`. In `_ready()`, `-1` keeps `_rng.randomize()` (the game stays random for a player); any other value calls `_rng.seed = rng_seed`.
- `main.gd` gets `var ai_seed := -1`. When it is not `-1`, enemy *i* gets `rng_seed = ai_seed + i` before it enters the tree. Tests set `ai_seed` before adding `main.tscn`.
- Tests pin the frame rate with `--fixed-fps` and place YunqiZ at fixed positions before the first tick; after that YunqiZ moves only through `Input.parse_input_event`.

### 4.4 Observable rules

| Rule | Statement | Evidence |
|---|---|---|
| R1 | A patrolling tank switches to `CHASE` within one decision tick (0.1 s, plus the input delay) of YunqiZ entering 420 px with line of sight. | Headless, at 30/60/144 fps: drive YunqiZ in with input; record the tick of entry and the tick of the switch. |
| R2 | A tank does **not** chase YunqiZ within 420 px when an intact wall blocks the ray. | Headless: YunqiZ parked behind a `stage 0` wall for 3 s; state stays `PATROL`. Then break the wall with 4 shells; `CHASE` follows within one decision tick. |
| R3 | Within 300 px with line of sight the tank is in `ATTACK`, stops (`move_dir == 0`), and every shell it fires leaves while it can see YunqiZ. | Headless: count shells from the tank's `fired` signal; at each, line of sight was true. |
| R4 | In `CHASE`, after 2.0 s without line of sight the tank returns to `PATROL`. | Headless: break line of sight with a wall; switch at 2.0 s ± one decision tick. |
| R5 | At ≤ 40 % health the tank enters `TAKE_COVER` within one decision tick, and within 6 s stops within 16 px of the far side of the nearest standing wall: `(tank − cover) · (player − cover) < 0`. | Headless: damage the tank with `take_damage()` (game API, as a shell would); measure position and the dot product. |
| R6 | When the wall it hides behind breaks, it picks the next standing wall within one decision tick; with none standing it goes to `ATTACK`/`CHASE`/`PATROL` by the table. | Headless: break walls one by one with shells. |
| R7 | With YunqiZ dead, `target == null` or the level won, the tank stops and does not fire. | Headless: existing behaviour; `test_pins.gd` relies on `target = null`. |
| R8 | Same `ai_seed`, same fps → the same state sequence and the same positions (to 0.01 px) after 600 ticks. | Headless: two runs in one process, compared. |
| R9 | The AI writes only its own tank's `move_dir`, `aim_angle`, state and timers, and calls only `try_fire()`. It never writes YunqiZ, cover, `world` or health. | Code read by me + `git diff` limited to the files in 4.5. |
| R10 | The tank "looks like it is thinking": no jitter at state boundaries, retreats look deliberate, cover choice looks sensible. | **Human**, in play, with the debug view on, in both scenarios. |

### 4.5 Files

Added: `scripts/ai/enemy_fsm.gd` (states and decision; `enemy.gd` `_think()` calls it), `scripts/ai/ai_debug_draw.gd` (presentation only), `scenes/ai_cover_yard.tscn` (second scenario), `tests/test_ai_*.gd`, `tests/cost_ai.gd`, `teach/`.
Changed: `scripts/enemy.gd` (`_think()` body, `rng_seed`, a `state` read by the debug view), `scripts/main.gd` (`ai_seed`; the `debug_ai` action in `_setup_input()`; adds the debug draw node), `scripts/run-test.sh` (adds `GODOT_PROJECT`), `CLAUDE.md`.

### 4.6 Debug visualization

Input action `debug_ai`, key **F3**, added in `main.gd` `_setup_input()` with the existing `_add_keys()`. Off at start. When on, for each enemy: the state name above it, the 420 px sight circle (and 300 px attack circle), the line-of-sight ray (green = sees YunqiZ, red = blocked), and the chosen cover point as a cross. `ai_debug_draw.gd` reads enemy state; it never writes it.

### 4.7 Scenarios

- S1 `scenes/main.tscn` — the real level: three enemies, all cover.
- S2 `scenes/ai_cover_yard.tscn` — one enemy, YunqiZ, three walls in a row: made to show `TAKE_COVER` and wall loss clearly. It instances the same `player.gd`, `enemy.gd`, `cover.gd`.

## 5. Boundaries

Unchanged: YunqiZ movement, input bindings that exist, collision layers and shapes, `tank.gd` (movement, `try_fire()`, health, `take_damage()`, `die()`, `reset_full()`, the A7 state machine and clips), `cover.gd`, `player.gd`, the game-state authority from Assignment 7 (presentation reads, never writes), the A5 shaders and hit flash, the A6 effects, HUD, audio, pause, the victory screen, `project.godot`, and every earlier test and its expected counts.
The one intended gameplay change: enemy tank behaviour (section 4). Enemy fire timing will differ from today because enemies now fire only when not patrolling; any earlier test that depended on an enemy firing at random would show it, and I expect none (see *Predicted failure cases*, F6).
Pin first: before `enemy.gd` changes, a pin test records today's enemy behaviour that must survive: `target = null` → no movement, no fire; the fire rule's four conditions. The change and the re-pin are separate commits.

## 6. Budget

Target 60 physics ticks per second. Design maximum: 3 enemies per level; I measure at **12** (4×) so the number has margin.
Budget: **≤ 0.05 ms of CPU per enemy per physics tick** at 12 enemies (≤ 0.6 ms total, 3.6 % of a 16.7 ms frame), with the debug view off.
Method (Assignment 6): `tests/cost_ai.gd`, empty-scene baseline, 60 warm-up ticks, 300 timed ticks, three repeats in three fresh processes, `--fixed-fps 60`, headless, machine and CPU named in TEST-REPORT.md.

## 7. Exercise plan

Every check is stored twice, with identical content: `teach/starter/tests/check_e1_can_see.gd` and `teach/solution/tests/check_e1_can_see.gd` (the same for E2 and E3). Run against the starter project it must FAIL; run against the solution project it must PASS. So each failure message is written for the starter run: it is what the learner sees while their function is still wrong.

Paths below are inside each teaching project (`teach/starter/` and `teach/solution/`).

| Exercise | Starter provides | Learner writes | Check asserts | Failure message for a typical wrong answer |
|---|---|---|---|---|
| E1 | `scenes/e1_can_see.tscn`: one enemy tank, YunqiZ and one intact wall; plus `scripts/enemy_teach.gd` containing `func can_see(target) -> bool: return false` and a commented-out skeleton of the ray query. | The body of `can_see()`: check distance against the given range first, then `intersect_ray` on mask `1 \| 2` with the tank's own RID in the exclude list, returning true only if the first hit is YunqiZ. | Open ground at 200 px → true; YunqiZ behind a `stage 0` wall at 200 px → false; open ground at 500 px → false. | "can_see returned false at 200 px in the open — the ray is most likely hitting the tank itself; check whether the exclude list contains `get_rid()`." |
| E2 | `scripts/e2_choose_state.gd`, with the `Perception` dictionary already filled in (distance, can_see, health ratio, cover_available) and `func choose_state(p) -> State: return State.PATROL`. `State` is the same enum as in the game's `enemy_fsm.gd`; each teaching project carries its own copy, because both open standalone. | Return a `State` by priority: health ≤ `0.4 * max_health` and a standing cover exists → `State.TAKE_COVER`; can see and within 300 px → `State.ATTACK`; can see and within 420 px, or already in `State.CHASE` and seen within the last 2 s → `State.CHASE`; everything else → `State.PATROL`. | Hurt and seeing YunqiZ at 250 px → `State.TAKE_COVER`, never `State.ATTACK`; healthy and seeing at 250 px → `State.ATTACK`. Hysteresis is tested **within one run, not by parking YunqiZ on the boundary**: YunqiZ drives in from beyond 420 px, then in the same run stops at 425 px, then at 430 px; the recorded sequence must contain exactly one switch, `PATROL → CHASE` (CHASE was entered inside 420 px and is left only beyond 480 px, so the tank stays in it). The wrong version, which recomputes the raw distance every tick, flips `CHASE → PATROL → CHASE`, so the switch count is > 1. | "Expected TAKE_COVER, got " + `State.keys()[got]` + " — TAKE_COVER has to come before ATTACK in the priority order." |
| E3 | `scripts/e3_cover_point.gd`, with a list of covers (`global_position`, `stage`) and `func cover_point(tank, player, covers) -> Vector2: return Vector2.ZERO`. | Pick the nearest cover with `stage < 2`, then return `cover.global_position + (cover.global_position - player.global_position).normalized() * 44`. | The returned point satisfies `(point - cover) · (player - cover) < 0`; if the nearest wall is at `stage == 2`, the next standing wall is returned, never the broken one. | "The cover point is on the player's side of the wall — the offset vector is reversed; it should be `cover - player`, not `player - cover`." |
| Challenge (beyond the exercises) | A copy of the E1 scene with the decision tick exposed as a parameter. | Replace the 0.1 s accumulated tick with a per-frame decision, measure R1's switch tick at 30 and 144 fps, and write a short explanation of the difference. | not checked | — |

Teaching-project checks run the real scene loop and look only at the tank's state or position; they never call the learner's function directly:

```bash
grep -nE "choose_state\(|cover_point\(|can_see\(|decide\(" teach/*/tests/*.gd
```

This command must print nothing. The game-side tests are covered separately by `grep -n "decide(" tests/` (see §9, F7).

## 8. Predicted learner challenges

1. **The ray hits the tank itself.** The distance check is right, but the exclude list is forgotten, so the first thing `intersect_ray` hits is the tank itself and `can_see` is false even in the open. This is the same fault as F1 and the most common first trap; E1's failure message names it directly.
2. **Priority order reversed.** The learner puts "can see and within 300 px → ATTACK" before the health rule, so a tank at 20 % health keeps firing instead of running. In play it still looks believable (the tank does react), which is why E2's check uses the "hurt and can see" case, not a healthy one.
3. **Cover offset sign reversed.** Writing `player - cover` instead of `cover - player` puts the "far side" point between the wall and YunqiZ, so the tank is effectively crouching in the open. E3's dot-product assertion catches it, but in play it just looks like "the tank walks up to the wall and stops".
4. **The decision clock drifts with frame rate.** Writing `acc = 0` after each decision instead of `acc -= 0.1` throws away the leftover time, so decisions come late — by a different amount at 30, 60 and 144 fps. At one frame rate nothing looks wrong; only running R1 at all three exposes it.
5. **Not understanding a headless failure.** A check fails and shows only a state name and a tick number, and the learner cannot tell whether the problem is the transition logic or input timing (an injected input is seen 1 tick late at 60/144 fps and 2 ticks late at 30). The tutorial should walk through one real failure log before the exercises.

## 9. Predicted failure cases in the implementation

| # | Failure | Check that catches it |
|---|---|---|
| F1 | The line-of-sight ray hits the tank's own body, a shell, or misses YunqiZ's layer, so tanks never chase. | R1 test (never switches) and R2 (wall broken → must switch). |
| F2 | State flips every decision tick when YunqiZ sits on the 420 px boundary. | Boundary test: YunqiZ parked at 420 ± 2 px for 3 s → at most 1 transition. |
| F3 | Cover point on the near side of the wall (sign error), so the tank "hides" in the open. | R5 dot-product assertion. |
| F4 | Decisions tied to rendered frames or reset with `acc = 0`, so switch times differ between 30, 60 and 144 fps. | R1 run at 30/60/144 with the same tolerance. |
| F5 | A broken wall (`stage == 2`) is still chosen as cover. | R6 test. |
| F6 | An earlier test assumed enemies fire freely and now fails or changes count. | Baseline before/after, every earlier test, counts compared with `logs/a7-baseline.txt`. |
| F7 | The agent's test calls `decide()` directly, so the clock and input path are not tested. | I read every test; `grep -nE "choose_state\(|cover_point\(|can_see\(|decide\(" teach/*/tests/*.gd` and `grep -n "decide(" tests/` must both show no call. |

## 10. Short answers

1. **Built into Godot?** No. Godot 4 has no state machine for game AI; `AnimationTree`'s state machine drives animation, not decisions. I write the FSM in GDScript. The line-of-sight ray uses Godot's `PhysicsDirectSpaceState2D.intersect_ray()`, and the tutorial shows what that query asks (origin, target, mask, exclude) and why the exclude list matters.
2. **Clock and cost.** Decisions on a 0.1 s timer accumulated from physics `delta` (one raycast per enemy per decision); steering and aiming every physics tick. At 3 enemies that is 30 raycasts per second; the budget is checked at 12 enemies (section 6). A per-frame decision would cost 6× more raycasts at 60 fps and change behaviour with frame rate.
3. **Deterministic enough to test.** Seeded `RandomNumberGenerator` per enemy (`ai_seed + i`), `--fixed-fps`, fixed start positions, YunqiZ moved only by injected input, decisions on game time not wall time.
4. **Headless versus learner.** A headless check can verify that the learner's code produces the right state, position and shell timing (LO1–LO3). Only a real learner can show whether they understand *why* the priority order and the fixed decision tick matter (LO4), and whether the failure messages lead them to the mistake.

---

## Revisions

(dated revisions are added below during this assignment)

### R1 — 2026-12-08, after reviewing the agent's CLAUDE.md draft (session 1)

The agent's "Unconfirmed" list found real gaps. I checked each against the code.

1. **F7 grep.** `grep -n "decide(" tests/` has no `-r`, so it searches no file (exit 2, "Is a directory"; I ran it). Corrected to `grep -rn "decide(" tests/`. "Prints nothing" counts only with exit status 1. The `teach/*/tests/*.gd` grep counts only once `teach/` exists.
2. **Cover list.** `main.gd` lines 66–70 keep covers in local variables. `main.gd` now also calls `add_to_group("covers")` on each cover it creates, and `scenes/ai_cover_yard.tscn` does the same for its walls. `enemy_fsm.gd` reads `get_tree().get_nodes_in_group("covers")`. `cover.gd` stays unchanged. This is added to §4.5's `main.gd` changes.
3. **Nested projects.** `teach/` gets an empty `teach/.gdignore`, so the game project does not scan `teach/starter/` or `teach/solution/`; each still opens on its own.
4. **R2 timing.** A broken wall's shape is disabled deferred (`cover.gd` line 45), so "within one decision tick" is counted from the physics tick after the fourth hit.
5. **R3 moment.** Line of sight is checked on the press tick: the `fired` tick minus `_ticks_for_frame(1)` (1 at 30 fps, 2 at 60, 5 at 144). The test records line of sight every tick.
6. **"Seen" while chasing.** In `CHASE` or `ATTACK`, YunqiZ counts as seen while the ray reaches him and the distance is ≤ 480 px (the exit range). `LOSE_TIME` (2.0 s) runs from the last tick he was seen. So `CHASE` ends 2 s after YunqiZ goes beyond 480 px or behind a wall; inside 480 px with line of sight the tank never leaves `CHASE`.
7. **E2 hysteresis check (my exercise design).** Because of item 6, a version without hysteresis is held in `CHASE` by `LOSE_TIME`, so the 425/430 px test cannot tell it from a correct one. The check moves to the attack boundary, which has no such hold: YunqiZ drives in to 290 px (`ATTACK`), then parks at 305 px and at 320 px for 1 s each. Correct: one switch into `ATTACK` and no switch after it (exit is beyond 340 px). Without hysteresis: `ATTACK → CHASE` at 305 px, so the check fails with "Left ATTACK at 305 px — once in ATTACK, the tank should stay until YunqiZ is beyond 340 px (ATTACK_RANGE_EXIT)."

### R2 — 2026-12-08, after reviewing the agent's plan (session 2)

I checked the agent's main finding myself: `logs/game_test_anim_states_30fps.log` and `_144fps.log` both print "physics ticks per second = 60".

1. **Physics rate.** `--fixed-fps` pins the rendered frame rate; physics stays at 60 ticks per second, delta 1/60, at 30, 60 and 144. R1 item 5 was wrong: `_ticks_for_frame(1)` is 2 at all three. Running R1/R4 at 30, 60 and 144 therefore checks that decisions do not depend on the rendered frame rate.
2. **The frame-rate mistake, restated (§4.2, F4, §8 item 4, Challenge).** The mistake a test can catch is deciding in `_process` or counting rendered frames: at 30 and 144 fps its switch times differ, while a decision clock on physics `delta` gives the same times by construction. `acc = 0` versus `acc -= 0.1` only differs when the physics delta does not divide 0.1, so the Challenge sets the teaching project's physics to 45 ticks per second (delta 0.0222 s): `acc = 0` then decides every 5 ticks (0.111 s), `acc -= 0.1` averages 0.1 s. The decision loop uses `while acc >= DECISION_TICK - 1e-9`.
3. **Test-setup writes (R2, R4, R7).** To hold a patrolling tank still, a test may set `e0.arena = Rect2(e0.global_position, Vector2.ZERO)`, labelled as setup, and checks the line-of-sight precondition every tick. "Level won" in R7 is reached as in `test_sound_triggers.gd` lines 84–87 (`main.remaining = 1; main._on_enemy_destroyed(null)`).
4. **Second scenario.** `main.gd` gets `@export var cover_layout: Array[Vector2]` and `@export var enemy_layout: Array[Vector2]`; empty means today's constants, so `main.tscn` is unchanged. `scenes/ai_cover_yard.tscn` is a `Node2D` with `main.gd`, one enemy and three walls in a row. Added to §4.5.
5. **Path to cover.** If a ray from the tank to the cover point hits the chosen wall, the tank first steers to the nearer end of that wall, 56 px past the end along its long axis, then to the cover point.
6. **Unspecified behaviours.** `PATROL`: the turret turns toward the movement direction at today's rate and keeps its angle while stopped. `CHASE`: on reaching the last seen position it stops and holds aim there until `LOSE_TIME` runs out. `TAKE_COVER`: while YunqiZ is not seen, the turret aims at the last seen position.
7. **Guard.** Priority 0 runs on every physics tick and first, as today (`test_damage_smoke_state.gd` depends on it), not only on decision ticks.
8. **Writers (R9).** The kept fire rule writes `reload_left` (`enemy.gd` line 33) as `try_fire()` does; R9's list adds `reload_left`. Tests may read `e.state` and `e.fsm.cover_point`, read-only, the same values the debug view reads.
9. **F1.** "A shell" is removed: shells are `Area2D` on layer 0 and the ray does not collide with areas by default. **F6** compares with `logs/a9-baseline.txt`, not `a7`.
10. **R8 fallback.** If two `main` instances in one process are not identical, R8 runs as two fresh processes with the same seed and compares their printed state sequences and positions.
11. **§10.2.** The kept fire rule also casts a ray on every tick the tank is reloaded, aimed and within 700 px; `tests/cost_ai.gd` measures it all.

### R3 — 2026-12-08, after the first FSM run (session 4)

1. **ATTACK that loses sight.** §4.1 gives the `LOSE_TIME` hold only "in `CHASE`", so a tank in `ATTACK` whose ray is blocked for one decision tick dropped straight to `PATROL` (session 4 report, item 2). In `ATTACK`, when YunqiZ stops being seen, the tank now goes to `CHASE` toward his last seen position, with `LOSE_TIME` running from the last tick he was seen; R4 then applies.
2. **Measured pin changes, as predicted in §5:** the first enemy shot moved from physics tick 2 to tick 6 (the first decision tick), the turret no longer tracks YunqiZ through a wall in `PATROL`, and a tank does not fire at 650 px (beyond the 480 px seen range). These three pin assertions are re-pinned; no other pin or earlier test changed.

### R4 — 2026-12-09, after the first cost run (session 9)

1. **Method.** `Performance.TIME_PHYSICS_PROCESS` read 0 on every tick: the monitors update about once per second, and an unpaced headless run did 300 ticks in 0.07 s ("Engine fps 1" in `logs/cost_ai_run2.log`). The cost is therefore the wall time between consecutive `physics_frame` signals (`Time.get_ticks_usec()`), unpaced, which is the whole tick's CPU time.
2. **Worst case.** The first run measured a mixed case: 9 of 12 enemies in `PATROL` (no ray) and YunqiZ dead after 208 ticks, so the AI ran on only 208 of 300. The budget is checked on the worst case: all 12 enemies in the open within 420 px of YunqiZ so each is in `CHASE` or `ATTACK` and casting rays, YunqiZ kept alive by a labelled setup write. The mixed case is reported beside it. 3000 measured ticks per condition instead of 300, because 300 ticks take under 0.1 s and the per-enemy difference is near the noise.

### R5 — 2026-12-10, from my own playtest (human observation)

1. **Observation.** In play with the debug view on (F3), in `scenes/ai_cover_yard.tscn`, an enemy tank got stuck going around a wall and ended pressed against the wall's end. Only `TAKE_COVER` has a path around a wall (R2 item 5); `CHASE` and `PATROL` steer straight at their target, so a wall in between holds the tank against it. No test covered this.
2. **Rule R11 (blocked).** A tank is *blocked* when its `move_dir` is non-zero and it moved less than 2 px over the last 0.5 s. A blocked tank in `CHASE` uses the same detour as R2 item 5 (to the nearer end of the blocking wall, 56 px past it, then on); a blocked tank in `PATROL` picks a new waypoint. R11: in either scenario, no tank stays blocked for more than 1.0 s.
3. **Order.** A test of R11 is written first and must fail on the current code, recording the failure; only then is `enemy_fsm.gd` changed.

### R6 — 2026-12-10, E1 redesigned after session 12

1. **My prediction was wrong.** §8 item 1 and F1 predicted that a learner who forgets the exclude list gets a ray that hits the tank itself. In Godot 4.7.2 a ray ignores the body it starts inside (`hit_from_inside` is false by default); I removed `[get_rid()]` from the solution and E1 still passed. Found before any learner tried it.
2. **E1 now targets two mistakes that do happen** (my choice, from options Claude chat proposed): (a) returning `not hit.is_empty()` without comparing `hit.collider` with the target, so a wall counts as seeing: caught by "YunqiZ behind a wall at 200 px → false", message "YunqiZ is behind a wall but can_see returned true — the ray hit the wall first; compare hit.collider with the target."; (b) no distance check: caught by "open ground at 500 px → false", message "YunqiZ is 500 px away, beyond the 420 px sight range, but can_see returned true — check the distance first." The open-ground 200 px message no longer mentions exclude: "can_see returned false for YunqiZ in the open at 200 px — check the distance test and return true when the first thing the ray hits is YunqiZ."
3. The tutorial explains `hit_from_inside` and when an exclude list is still needed (a ray that starts outside the body, such as from the muzzle).
