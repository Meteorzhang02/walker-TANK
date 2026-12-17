# HANDOFF — A10 run 1: persistence (best round time)

Prompt: `prompts/a10/prompt-1-save.txt`, plan approved with changes 1–6 by the human on 2026-12-16.
Contract: CHANGE-BRIEF.md section 3 (not edited). Nothing is committed.

## Files changed

| File | Change |
|---|---|
| `scripts/save_store.gd` (new, + `.uid`) | `class_name SaveStore extends RefCounted`. `path` (empty = save nothing), read-only `best_time_s` (null or float), `enum Status { MISSING, LOADED, CORRUPT, NEWER, UNREADABLE }`, `load() -> Status`, `offer(time_s) -> bool` (new best?), `save() -> Error`, `corrupt_path()`. |
| `scripts/main.gd` | `save_path` (null = default), `save_store`, `save_status`, `round_time_s` (-1.0 until won), `new_best`, `_round_ticks`; `_is_test_session()`; `_physics_process` counts ticks; the win branch of `_on_enemy_destroyed` sets `round_time_s` and calls `offer()`; the VICTORY text shows Time, Best and "NEW BEST!"; `_fmt_time()`. `_elapsed` (process-delta timer used only by the old victory text) removed. |
| `tests/test_save_store.gd` (new, + `.uid`) | 57 checks, listed below. |
| `tests/test_save_isolation.gd` (new, + `.uid`) | 5 checks, listed below. |
| `HANDOFF.md` (new) | this file. |

Not touched: `tank.gd`, `enemy.gd`, `enemy_fsm.gd`, `cover.gd`, `player.gd`, `project.godot`, `CHANGE-BRIEF.md`, `shaders/`, every earlier test, `teach/`.

## Behaviour as built

**Load** (`save_store.gd` `load()`): empty path or no file → MISSING. File exists but cannot be opened → UNREADABLE (warn, writes blocked for the session). Bytes → UTF-8 → `JSON.parse`; not JSON / not a Dictionary → CORRUPT. Then `version` **first**: missing or not an integer → CORRUPT; > 1 → NEWER (warn `"save is from a newer version; it will not be changed"`, writes blocked for the session); < 1 → CORRUPT. Then `best_time_s`: null, or an int/float that is finite and > 0; missing or anything else → CORRUPT. Extra fields are ignored. A whole-number float version (`1.0`) counts as 1. Only a fully valid candidate is assigned to the live best; a failed load never resets the live best (a fresh store starts at null).
CORRUPT: `push_warning`, the bytes already read are written once per SaveStore instance to `save.corrupt.json` in the same folder; writes stay allowed.

**Save** (`offer()` → `save()`): `offer()` ignores non-finite or ≤ 0 times; if better than the best (or none) it sets the live best and, if `path != ""` and writes are allowed, calls `save()`. `save()`: `make_dir_recursive` of the parent, write `<path>.tmp`, close, `DirAccess.rename_absolute(tmp, path)`. Any failure: `push_warning`, best kept in memory, error returned, no retry (save is only called once per won round).

**main.gd**:
- Path in `_ready()`, before anything else: `save_path` if a test set it before `add_child`, else `""` in test mode, else `user://save.json`. Test mode = `get_tree().get_script() != null` OR `OS.get_cmdline_args()` has `"--script"` or `"-s"`.
- Round time: `_round_ticks += 1` in main's `_physics_process` while `not get_tree().paused and not level_won`. **Round start is the first physics tick for now; the menu run must move it to the moment Start is pressed** (and must not count ticks while the start menu is up). On the third enemy destroyed: `round_time_s = _round_ticks / Engine.physics_ticks_per_second`; `offer()` is called only if `_round_ticks > 0` (a best must be > 0; tests that force a win before the first tick get round_time_s 0 and no offer).
- Pause: main is `PROCESS_MODE_ALWAYS`, so its `_physics_process` runs while paused; the `get_tree().paused` check is what stops the count. Not yet tested by a pause test.
- Restart (`reload_current_scene`) makes a new main, a new SaveStore and a new `load()`; the newer-version block therefore lasts as long as the newer file is there.

## Commands run and real results (all through `scripts/with-scratch.sh`, Git Bash, repo root)

Before any edit:
```
bash scripts/with-scratch.sh bash scripts/run-baseline.sh      -> BASELINE: 0 of 21 runs differ
12 AI tests @ 60                                               -> all exit 0, 0 FAIL, 0 error lines
```

After the change:
```
bash scripts/import-game.sh                                                   -> exit 0
bash scripts/with-scratch.sh bash scripts/run-test.sh test_save_store.gd 60     -> RESULT: 57 passed, 0 failed, exit 0
bash scripts/with-scratch.sh bash scripts/run-test.sh test_save_isolation.gd 60 -> RESULT: 5 passed, 0 failed, exit 0
bash scripts/with-scratch.sh bash scripts/run-baseline.sh                     -> BASELINE: 0 of 21 runs differ
for t in pin r1_notice r2_wall r3_attack r4_lose r5_cover r6_wall_loss r7_stop r8_determinism f2_hysteresis debug r11_unstick; do
  for fps in 30 60 144; do bash scripts/with-scratch.sh bash scripts/run-test.sh test_ai_$t.gd $fps 300; done; done
```
AI results, identical at 30, 60 and 144, every run exit 0, 0 FAIL, no SCRIPT/SHADER ERROR or Failed loading resource:
pin 56 · r1_notice 48 · r2_wall 9 · r3_attack 14 · r4_lose 26 · r5_cover 25 · r6_wall_loss 17 · r7_stop 51 · r8_determinism 7 · f2_hysteresis 19 · debug 15 · r11_unstick 24 (same counts as before the change).

**Other `ERROR:` lines** in the 59 logs of this run: only `ERROR: N resources still in use at exit` (N = 1–5, 29 lines), `at: clear (core/io/resource.cpp:822)`: the known exit-time leak report, not a failure (CLAUDE.md). `WARNING:` lines: the save warnings expected by `test_save_store` (9 corrupt, 1 bad reload, 2 newer, 2 unwritable with open error 7 = `ERR_FILE_NOT_FOUND`) and `ObjectDB instances were leaked at exit`.

**Scratch folder after all runs**: `D:/CSYE7270/assignment2/scratch-appdata/Godot/app_userdata/walker-TANK/` holds only `logs/` and `test-saves/`: no `save.json`, although `test_sound_triggers`, `test_ai_pin` (P3) and `test_ai_r7_stop` reach VICTORY. This is the test-mode rule working (brief §6 prediction 2). `cost_ai.gd` was not run in this session.

### test_save_store.gd (57 checks; folders `user://test-saves/<case>/save.json`, wiped at start)
round trip (5) · F1 two saves in a row read back 60.0, no `.tmp` left, a worse offer leaves the file unchanged (5) · missing, and load creates no file (2) · valid variants: null best, version `1.0`, extra field (3) · corrupt ×9, each: CORRUPT + null best, `save.corrupt.json` byte copy and `save.json` untouched by load, a later offer is saved (27): not_json, not_object, version_missing, version_string `"1"`, version_fraction `1.5`, version_zero, best_string, best_negative, best_zero · bad version-1 reload keeps live best 50.0 (2) · newer `{"version":2,"best_time_s":99.0}` and newer with bad field `{"version":2,"best_time_s":"abc"}`: NEWER (not CORRUPT), offer(1.0) new best in memory, file byte-identical, no `.tmp`, no `save.corrupt.json` (8) · unwritable (parent is a file): MISSING, offers kept in memory twice, no file, blocker unchanged (4) · setup (1).

### test_save_isolation.gd (5 checks)
Log shows both test-mode signals: `get_script() != null on the SceneTree = true`; `OS.get_cmdline_args() = ["--script", "res://tests/test_save_isolation.gd"]` (has `--script` true, `-s` false). **Fixture:** `main.ai_seed = 4242` before `add_child`; `save_path` not set; after 120 physics ticks each enemy is destroyed through its public `take_damage(100000)`, as a shell would. Checks: level_won; `round_time_s` 1.983333 s (= 119 ticks, within 120 ± 2); `user://save.json`, `.tmp`, `.corrupt.json` unchanged (all missing before and after in the scratch folder).
The human runs this one without the wrapper against the real folder, then `scripts/check-real-save.sh`.

## What the next run (menus) may rely on

- `main.save_store` exists after `_ready()`; `main.save_status` holds the load result; `save_store.best_time_s` is the live best (can be shown on the start menu).
- `main.round_time_s` / `main.new_best` are set once, in the win branch of `_on_enemy_destroyed`, before `_show_victory()`.
- `main._round_ticks` counts in `_physics_process` while not paused and not won. The menu run must: start counting only when Start is pressed (round start), and keep pause from counting (already true via `get_tree().paused`).
- A test that wants saving sets `main.save_path = "user://test-saves/.../save.json"` before `root.add_child(main)`; otherwise a test saves nothing.
- `DirAccess.rename_absolute` replaces an existing file on this Windows machine (F1 passed).

## Unverified / open

- **UNREADABLE** is implemented but not tested (no way found to make an existing file unopenable from a headless test; a directory named `save.json` reports `file_exists` false → MISSING).
- **Folder not writable but parent exists / rename fails while open succeeds:** only the "parent is a file" case (open fails, error 7) is tested; the rename-failure branch is not exercised.
- `JSON.stringify` default float formatting: `74.35` round-tripped as `74.35`; other values (e.g. 4461/60) not checked digit-for-digit; the reader compares with 1e-6.
- Whether Godot's JSON parser returns `1` as int or float in 4.7.2: not checked; both are accepted.
- VICTORY text ("Time / Best / NEW BEST!") is not checked by any test and not seen on screen (headless draws nothing): a human check.
- The real-folder isolation run and `check-real-save.sh`: for the human.
- `cost_ai.gd` was not rerun (it is not PASS/FAIL; it reaches main's win branch only if enemies die).
- `scenes/ai_cover_yard.tscn` also uses `main.gd`; its win also goes through `offer()` with the same path rule (not exercised in this run beyond the AI tests that use it).

## Repository state notes (not caused by this run's code)

- `git status` shows many `logs/game_*.log` as modified: the reruns overwrote committed logs of the same name (run-test.sh behaviour).
- The import created **untracked `.uid` files for A9 scripts that were never committed**: `scripts/ai/ai_debug_draw.gd.uid`, `scripts/ai/enemy_fsm.gd.uid`, `tests/cost_ai.gd.uid`, `tests/print_user_dir.gd.uid`, `tests/test_ai_*.gd.uid` (12), `tests/test_anim_edges.gd.uid`. Relevant to brief §6 prediction 3; the human decides whether to commit them.
- `logs/game_print_user_dir_60fps.log` was already untracked before this run.
- `GDD.md`, named in the prompt, does not exist in the repository.
