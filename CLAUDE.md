# CLAUDE.md — walker-TANK

No `AGENTS.md` exists in the repository, so there is no `@AGENTS.md` line.

## Start here (A10)

- **Read `HANDOFF.md` first** and rerun every test it lists before changing anything. Every run ends by updating `HANDOFF.md` (files changed, exact commands and real results, what the next run may rely on, what is unverified).
- Run Godot only through `scripts/with-scratch.sh` (it points `APPDATA` at `../scratch-appdata`, so `user://` is never the real save). The full check is `bash scripts/run-a10-checks.sh`; its last line must be `OVERALL: CLEAN`.
- The A10 brief is `CHANGE-BRIEF.md` (revisions R1–R6); earlier briefs are at their tags (`git show a9:CHANGE-BRIEF.md`).
- Since A10: the main scene is `scenes/menu.tscn`; `scripts/save_store.gd` holds the save rules (do not change them without the brief); the A10 tests are `test_save_*`, `test_menu`, `test_pause`, `test_victory_keys`, `test_keyboard_aim`, `test_accept_guard`, `test_respawn_*`.
- The sections below were written for A9. File line numbers in them date from A9; `scripts/main.gd` has changed since, so read the file rather than trust a line number.

## Project context

- **Engine:** Godot 4.7.2 stable (`README.md` line 7; `scripts/run-test.sh` line 7 runs `Godot_v4.7.2-stable_win64_console.exe`). `project.godot` line 19 (`config/features=PackedStringArray("4.7")`).
- **Renderer:** Forward+, the engine default: `project.godot` has no `rendering/` section (`README.md` line 7 says "Forward+ (engine default)"). Human-confirmed in Project Settings, 2026-10-27.
- **Layout:** `project.godot` is at the repository root; there is no `godot/` folder. `res://` is the repository root, so `tests/`, `scripts/`, `scenes/` are top-level folders. The A7 files exist: `animations/fire_clips.tres`, `animations/motion_clips.tres`, `tools/bake_tank_clips.gd`, `tools/make_dust_sheet.gd`, `assets/game/fx/track_dust_sheet.png`, `previews/shoot_preview.tscn`.
- **Added in A9 (they exist now):** `teach/` (starter and solution), `scripts/ai/` (`enemy_fsm.gd`, `ai_debug_draw.gd`), `scenes/ai_cover_yard.tscn`, `tests/test_ai_*.gd`, `tests/cost_ai.gd`.
- **2D:** viewport 1280×720, stretch `canvas_items` (`project.godot` lines 23–25). Since A10 the main scene is `res://scenes/menu.tscn` (`project.godot` line 18); the level `res://scenes/main.tscn` is one `Node2D` with `scripts/main.gd` (`scenes/main.tscn` lines 5–6). `main.gd` builds everything in `_ready()` (line 42): covers (lines 66–70), YunqiZ (lines 71–79), three enemies (lines 80–93) under `World/Actors` (lines 53–56).
- **Enemy today (`scripts/enemy.gd`, the code A9 replaces):** `extends "res://scripts/tank.gd"` (line 1). `target`, `arena`, `_wp`, `_wp_left`, `_rng` (lines 5–9). `_ready()` calls `_rng.randomize()` (line 14) and sets `reload_left = _rng.randf_range(1.5, 3.0)` (line 15). `_think()` (lines 18–33): no-target guard (lines 19–21), waypoint wander (lines 22–27), turret `lerp_angle` at `delta * 3.0` (line 29), fire rule — reloaded, < 700 px, aim off < 0.15 rad, line of sight; reload `reload_time + randf_range(0, 1)` (lines 30–33). `_has_line_of_sight()` (lines 36–39): ray on mask `1 | 2`, exclude `[get_rid()]`, true only if the first collider is `target`. No `rng_seed`, no `state` yet.
- **Main today:** no `ai_seed`, no `debug_ai` action, no debug draw node. `_setup_input()` is lines 100–113, `_add_keys()` lines 116–123 (skips an action that already exists, line 117). Enemies get `max_health = 75`, `speed = 70.0`, `reload_time = 1.8`, `target = player` (lines 85–90). `level_won` is `main.gd` line 26, set at line 290.
- **Tank (`scripts/tank.gd`, unchanged in A9):** `signal fired(tank)` (line 6), emitted on the shoot clip's active tick, not on the `try_fire()` call (lines 211–216). Tanks are on collision layer 2, mask `1 | 2` (lines 58–59). `_physics_process()` (line 160): `_weapon_tick()` before the `is_dead` return (lines 165–168), then `_think(delta)` (line 169). `try_fire()` (lines 228–238) returns false if dead, already firing, reloading, or `world == null`. `take_damage()` lines 250–262, `die()` 266–280, `reset_full()` 294–302. A7 state variables `_motion`, `_weapon`, `_fire_ticks` (lines 47–49).
- **Cover (`scripts/cover.gd`):** layer 1, mask 0 (lines 17–18). `stage` 0 intact → 1 cracked after 2 hits → 2 broken after 4 hits (lines 5–6, 37). At `stage == 2` the shape is disabled with `set_deferred` (lines 44–45). Arena bounds are also layer 1 (`main.gd` line 139). Shells are layer 0, mask `1 | 2` (`scripts/shell.gd` lines 17–18); a shell calls `take_hit()` on cover (lines 45–46) or `take_damage()` on a tank (lines 47–48).
- **Other users of `enemy.gd`:** `scripts/gallery.gd` preloads `tank.gd` and `enemy.gd` (lines 5–6). `scripts/player.gd` (YunqiZ) polls input in `_think()` (lines 7–14).
- **A5/A6/A7 on the tank:** `scripts/hit_flash_driver.gd` is attached to YunqiZ only (`main.gd` line 79). `tank.gd` instances `effects/damage_smoke.tscn` as `smoke` (line 105). `MotionAnim` and `FireAnim` load `animations/motion_clips.tres` and `animations/fire_clips.tres` (lines 93–104).

### Running tests

Always through the wrapper. Usage is `scripts/run-test.sh <file-in-tests/> <fps|realtime> [timeout-seconds]` (line 2). The project is `GODOT_PROJECT`, default `.` (line 9); it runs `--headless --path "$project" --script res://tests/<file>` (line 19). A number adds `--fixed-fps <n>` (line 16); `realtime` adds no fps flag (line 14). The timeout is the third argument, default 120 s (line 19). The exit status is Godot's, forced to 1 if the log has `SHADER ERROR`, `SCRIPT ERROR` or `Failed loading resource` (line 21). `GODOT=` overrides the exe path (line 11). Git Bash, repo root.

**Log names** (`run-test.sh` lines 12, 18): `logs/<project>_<test-name-without-.gd>_<n>fps.log` (or `_realtime.log`), where `<project>` is `game` for the default `.`, else the folder name (`starter`, `solution`). Each run overwrites the log of the same name. `logs/a9-baseline.txt` and the logs committed before the wrapper change use the old names without a prefix.

**Game.** Every run in `logs/a9-baseline.txt` (taken at `feff1be`, before any A9 change); all exit 0 with 0 failures:

```bash
bash scripts/run-test.sh test_hit_flash.gd 30                 # 50 passed
bash scripts/run-test.sh test_hit_flash.gd 60                 # 50 passed
bash scripts/run-test.sh test_hit_flash.gd 144                # 50 passed
bash scripts/run-test.sh test_materials.gd 60                 # 76 passed
bash scripts/run-test.sh check_tools_parse.gd 60              # 9 passed
bash scripts/run-test.sh check_a3_assets.gd 60                # 18 passed, "RESULT: PASS (0 failure(s))"
bash scripts/run-test.sh test_sound_triggers.gd 60            # 8 passed
bash scripts/run-test.sh test_cover_hit_burst_config.gd 60    # 128 passed
bash scripts/run-test.sh test_cover_hit_burst_state.gd 30     # 82 passed
bash scripts/run-test.sh test_cover_hit_burst_state.gd 60     # 82 passed
bash scripts/run-test.sh test_cover_hit_burst_state.gd 144    # 82 passed
bash scripts/run-test.sh test_damage_smoke_config.gd 60       # 76 passed
bash scripts/run-test.sh test_damage_smoke_state.gd 30        # 81 passed
bash scripts/run-test.sh test_damage_smoke_state.gd 60        # 81 passed
bash scripts/run-test.sh test_damage_smoke_state.gd 144       # 81 passed
bash scripts/run-test.sh test_clip_readback.gd 60             # 49 passed
bash scripts/run-test.sh test_anim_states.gd 30               # 34 passed
bash scripts/run-test.sh test_anim_states.gd 60               # 34 passed
bash scripts/run-test.sh test_anim_states.gd 144              # 34 passed
bash scripts/run-test.sh test_anim_edges.gd 60                # 27 passed
bash scripts/run-test.sh test_pins.gd 60                      # 11 passed
```

These counts must not change after the A9 change (brief §5 line 103, F6 line 151). "N resources still in use at exit" / `at: clear (core/io/resource.cpp:822)` is not a failure. Tests are `extends SceneTree` and end with `quit(1 if failures > 0 else 0)` (e.g. `tests/test_hit_flash.gd` line 60).

**Teaching projects.** `teach/` does not exist yet. `teach/.gdignore` keeps the game project from scanning it (brief R1 item 3). The three checks from brief §7 (lines 115, 121–123), each stored identically in both projects:

```bash
GODOT_PROJECT=teach/starter  bash scripts/run-test.sh check_e1_can_see.gd 60
GODOT_PROJECT=teach/solution bash scripts/run-test.sh check_e1_can_see.gd 60
GODOT_PROJECT=teach/starter  bash scripts/run-test.sh check_e2_choose_state.gd 60
GODOT_PROJECT=teach/solution bash scripts/run-test.sh check_e2_choose_state.gd 60
GODOT_PROJECT=teach/starter  bash scripts/run-test.sh check_e3_cover_point.gd 60
GODOT_PROJECT=teach/solution bash scripts/run-test.sh check_e3_cover_point.gd 60
```

- **Starter: must FAIL, on an assertion.** Exit 1, with the check's own failure message from brief §7 (the column "Failure message for a typical wrong answer") in the log. A `SCRIPT ERROR`, `Failed loading resource`, a parse error, a missing scene or a timeout is a failure for the **wrong reason**: it means the starter is broken, not that the learner's function is wrong. Read the log; never count a non-zero exit alone as the expected FAIL.
- **Solution: must PASS.** Exit 0, 0 failures, and no `SCRIPT ERROR` / `SHADER ERROR` / `Failed loading resource` in the log.

## Headless facts

- A headless run uses a dummy renderer: it draws nothing. Tests prove node state, properties and timing, never what the screen shows. Every look (R10, the debug view) is a human check recorded in `TEST-REPORT.md`.
- Headless does report shader parse errors: a deleted semicolon in `shaders/hit_flash.gdshader` printed `SHADER ERROR` and exited 1 (`logs/mutation1_semicolon_60fps.log`).
- Headless `realtime` runs are paced at about 1/144 s, so frame time prices nothing; GPU render time reads 0 headless (`tests/price_measure.gd`). The A9 budget is CPU time (brief §6).
- Headless window is 64×64, so mouse positions need `get_final_transform()` (`tests/test_cover_hit_burst_state.gd` line 136). `process_mode = DISABLED` removes a body from physics; set `disable_mode = DISABLE_MODE_KEEP_ACTIVE` first (same file, lines 188–192).
- `--fixed-fps` pins the rendered frame rate only; physics stays at 60 ticks per second, delta 1/60 (`logs/game_test_anim_states_30fps.log`, `_144fps.log`: "physics ticks per second = 60"; brief R2 item 1).
- `Input.parse_input_event` is buffered: the game sees an injected action 1 tick later at 60/144 and 2 ticks later at `--fixed-fps 30` (`tests/test_pins.gd` lines 15–16 and PIN-0 at line 150; `tests/test_anim_states.gd`).
- The `fired` signal comes `_ticks_for_frame(1)` physics ticks after the `try_fire()` call (`tank.gd` lines 184–185, 211–216): 2 physics ticks at every --fixed-fps (brief R2 item 1).
- A broken wall's shape is disabled deferred (`cover.gd` line 45): a ray on the same tick may still hit it.
- A headless run advances clips and reads their structure; key times are 32-bit floats (`0.033333335` in `animations/fire_clips.tres` line 12): compare with half a frame period, never `==`.

## Current change

@CHANGE-BRIEF.md

## Ownership

- Every file in `shaders/` is hand-written by the human. An agent never creates, edits, reformats or "fixes" a file in `shaders/`. If a shader looks wrong, report it and stop. `shaders/standard_generated.gdshader` and `shaders/particles_generated.gdshader` are saved by the human from Godot's converters.
- `CHANGE-BRIEF.md` is the human's spec. Its original text is never edited; changes go only under *Revisions* (line 163), dated, and only when the human asks. `LANGUAGE-NOTES.md` is written by the human.
- Written by the human; agents never create, edit or reformat them:
  - in `CHANGE-BRIEF.md`: the learner (§2, line 21), the learning objectives (§3, lines 23–30), the exercise plan (§7, lines 113–132) and the predicted learner challenges (§8, lines 134–140);
  - the prose of `teach/TUTORIAL.md` (written by the human in Chinese, translated by Claude chat).
  - `teach/DEBUGGING.md` and `teach/REPORT.md`: drafted by Claude chat from the human's `FRICTIONAL.md`, logs and observations, checked by the human. Agents in this repository never create or edit them.
- Agents may write code blocks and commands for those documents, and give them to the human to paste in. An agent does not paste them itself.
- Clips (A7) live as resources in `animations/`, baked by `tools/bake_tank_clips.gd`; `tank.gd` only loads and plays them. A9 adds no clip.

## One authority

Exactly one writer per property. A9 adds the AI as the only writer of its own tank's decisions (brief R9, line 84):

- `enemy.gd` / `scripts/ai/enemy_fsm.gd` write only their own tank's `move_dir`, `aim_angle`, AI state and AI timers, and call only `try_fire()`. They never write YunqiZ, cover, `world`, or any tank's `health` / `is_dead`. (Tests, not the AI, may call `take_damage()` as a shell would, brief R5 line 80.)
- `scripts/ai/ai_debug_draw.gd` reads enemy state; it never writes it (brief §4.6 line 94).
- The A7 authorities are unchanged: `tank.gd` alone writes `_motion`, `_weapon`, `_fire_ticks`, `DustMount`, `hull`/`turret` texture, `flip_h`, `position`; `MotionAnim` alone writes `Dust.frame`; `FireAnim` alone writes `Suspension.position` / `.scale`.

## AI tests

- Tests drive the real loop: instance `scenes/main.tscn` (or `scenes/ai_cover_yard.tscn`), set `ai_seed` before adding it to the tree, place YunqiZ at fixed positions before the first tick, run with a pinned `--fixed-fps`, and after setup move YunqiZ only by `Input.parse_input_event` (brief §4.3 lines 68–70). Walls are broken with shells; damage is dealt with `take_damage()`.
- Tests read state, positions, `move_dir`, the `fired` signal and cover `stage`. They never call `decide()`, `choose_state()`, `cover_point()` or `can_see()` directly. Both commands from brief §9 F7 (line 152) must print nothing:

```bash
grep -nE "choose_state\(|cover_point\(|can_see\(|decide\(" teach/*/tests/*.gd
grep -rn "decide(" tests/
```

  Corrected in brief R1 item 1 (2026-12-08): the brief's original `grep -n "decide(" tests/` had no `-r` and searched no file (I ran it: exit 2, "Is a directory"; `grep -rn` exit 1). The agent that drafted this file reported running it, but its Bash call was denied. "Prints nothing" counts only with exit status 1 (no match); the `teach/` grep counts only once `teach/` exists.

- Timing assertions allow for the input delay (1 tick at 60/144, 2 at 30) and one decision tick (0.1 s). Rules timed in R1/R4 are run at 30, 60 and 144.
- Never put solution code in `teach/starter/` to make a check pass, and never weaken a check so the starter fails or the solution passes. If the starter passes a check, the check is wrong: report it.
- Pin first (brief §5 line 105): the pin test of today's enemy behaviour is committed before `enemy.gd` changes; the change and the re-pin are separate commits. Commit only when the human asks.

## Godot 4 names

- Ray query: `PhysicsRayQueryParameters2D.create(from, to, collision_mask, exclude)` and `get_world_2d().direct_space_state.intersect_ray(q)`, which returns an empty `Dictionary` on no hit, else `collider`, `position`, … (as used in `enemy.gd` lines 37–39). `exclude` takes RIDs (`get_rid()`), not nodes.
- `RandomNumberGenerator`: `.seed`, `.randomize()`, `.randf_range()`.
- Animation names from A7 still apply (`AnimationPlayer`, `Animation.loop_mode`, `speed_scale`, `AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS`); A9 does not touch them. `tests/test_clip_readback.gd` reads them back (49 passed in `logs/a9-baseline.txt` line 17). No `AnimationTree` for the AI (brief §10 line 156).

## Out of scope

From brief §5 (lines 101–105) and §4.5 (lines 87–90).

- **Files that may change:** `scripts/enemy.gd` (`_think()` body, `rng_seed`, a `state` read by the debug view), `scripts/main.gd` (`ai_seed`; the `debug_ai` action, F3, in `_setup_input()` via `_add_keys()`; adds the debug draw node; `add_to_group("covers")` on each cover it creates, brief R1 item 2), `scripts/run-test.sh` (`GODOT_PROJECT`, done), `CLAUDE.md`.
- **Files that may be added:** `scripts/ai/enemy_fsm.gd`, `scripts/ai/ai_debug_draw.gd`, `scenes/ai_cover_yard.tscn`, `tests/test_ai_*.gd`, `tests/cost_ai.gd`, `teach/` with an empty `teach/.gdignore` (except the human-written prose above).
- **Unchanged:** YunqiZ movement; input bindings that exist; collision layers and shapes; `tank.gd` (movement, `try_fire()`, health, `take_damage()`, `die()`, `reset_full()`, the A7 state machine and clips); `cover.gd`; `player.gd`; the A7 game-state authority (presentation reads, never writes); the A5 shaders and hit flash; the A6 effects; HUD; audio; pause; the victory screen; `project.godot`; every earlier test and its expected counts.
- **The one intended gameplay change:** enemy tank behaviour (brief §4). Enemies now fire only when not patrolling. Any other behaviour change, or a changed count in an earlier test, is a bug to report, not to re-baseline.
- Anything outside the two lists above: ask first.

## Unconfirmed

Checked against the code at `feff1be` plus the working tree; not guessed. Settled by brief R1 (2026-12-08) and removed from this list: how the AI finds cover (covers group), `GODOT_PROJECT`, nested projects (`teach/.gdignore`), the F7 grep, the R3 moment, the R2 deferred tick, E2 hysteresis.

- **F6, earlier tests and enemy fire.** `test_pins.gd` sets `target = null` (line 73) and `test_cover_hit_burst_state.gd` disables the enemies (lines 188–192). I did not read the other earlier tests in full, so I cannot confirm none depends on enemy fire.
- **The budget.** §6: 0.05 ms per enemy per tick at 12 enemies. Unmeasured; `tests/cost_ai.gd` does not exist.
- **Shells in the ray.** F1 (line 146) names "a shell" as something the ray could hit. Shells are on layer 0 (`shell.gd` line 17), so mask `1 | 2` should not hit them. I did not run this.
- `scripts/audio.gd` and the older tests were read only for headers, `quit()` lines and scene loads. Test commands assume Git Bash with GNU `timeout`.
