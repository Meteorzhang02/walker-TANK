# Run 2 plan (menus) — written before any edit

Prompt: `prompts/a10/prompt-2-menus.txt`. Starting check: `bash scripts/run-a10-checks.sh` → `OVERALL: CLEAN`
(three new tests SKIP, save 57/5, 12 AI tests as run 1, `BASELINE: 0 of 21 runs differ`).

**Existing pause and keys found (main.gd at the start of run 2):**
- `pause` action = Esc **and** P (`_setup_input`, line 147). Esc does **not** quit the game; it toggles pause.
  `_unhandled_input` (line 291): `pause` toggles `_set_paused(not paused)` unless `level_won`; M = `mute_music`,
  N = `mute_sfx`; R = `restart` only after VICTORY (`paused = false`, `reload_current_scene()`).
- `_set_paused(p)` sets `paused`, `get_tree().paused`, pauses the music, shows `pause_label`
  ("PAUSED  (Esc / P to resume)", as in `design/test/play-04-paused.png`). Main and the UI CanvasLayer are
  `PROCESS_MODE_ALWAYS`; `World` (actors, FX, shells) is `PAUSABLE`, so enemies (and their FSM, ticked from
  `_physics_process` → `_think`) stop under pause.
- Earlier tests rely on: `main.paused`, `main._set_paused(bool)` (test_hit_flash), Esc key events toggling pause
  (test_cover_hit_burst_state, test_damage_smoke_state). All kept.
- Tests instance `main.tscn` with `root.add_child(main)` and do not set `current_scene` (test_save_isolation,
  test_ai_r4_lose); `reload_current_scene` / `change_scene_to_file` need it, so the new tests set
  `root.current_scene = scene` after `add_child` (what the engine does for `run/main_scene`).

**Files and nodes:**
1. `scripts/save_store.gd`: add only two static helpers, `is_test_session(tree)` and
   `resolve_path(tree, injected)` (injected path wins; else `""` in test mode, else `user://save.json`).
   `load()` / `offer()` / `save()` are not changed. This is the one place the path rule lives.
2. `scripts/main.gd`: path from `SaveStore.resolve_path(get_tree(), save_path)` (same behaviour as run 1);
   `_is_test_session()` and `SAVE_PATH` removed (no other user). Read-only `round_elapsed_s`
   (`_round_ticks / rate`) for tests. Pause menu (`PanelContainer` "PauseMenu" in the existing UI layer, which
   already runs while paused): the existing title label plus buttons Resume / Restart / Main menu;
   `_set_paused(p)` shows it and focuses Resume with `grab_focus.call_deferred()`. Restart: unpause +
   `reload_current_scene()`. Main menu: unpause + `change_scene_to_file("res://scenes/menu.tscn")`.
   VICTORY panel: buttons Play again (same as R) / Main menu, Play again focused when it opens. R and Esc/P
   keep their behaviour. Round start stays main's first physics tick: with the menu as a separate scene
   that *is* the moment Start is pressed (run-1 note resolved, comment updated).
3. `scenes/menu.tscn` + `scripts/menu.gd` (new): `Control` root, title, "Best: 74.35 s" / "Best: none yet"
   from a `SaveStore` that is only `load()`ed (never `offer`/`save`), path by `resolve_path` with an injectable
   `save_path`; buttons Start (`change_scene_to_file(main.tscn)`) and Quit (`get_tree().quit()`); Start focused.
4. `project.godot`: `run/main_scene="res://scenes/menu.tscn"` (only that line).
5. Every new button: default focus mode, `accessibility_name` set. `accessibility_name` (Control, added with
   AccessKit in 4.5) is to be confirmed in 4.7.2 by the test run itself (`ClassDB.class_has_property`); if it is
   missing I remove it and say so.
6. Tests (new): `tests/test_menu.gd`, `tests/test_pause.gd`, `tests/test_victory_keys.gd` as in the prompt;
   UI driven only by `InputEventAction` (`ui_accept`, `ui_down`, `ui_up`, `pause`); enemies read through
   `e.state` / `e.fsm.sees` and positions. Setup writes as A9 (ai_seed, YunqiZ/e0 positions, `target = null` on
   e1/e2 in the LOSE_TIME case, `take_damage` for the win), each labelled SETUP/FIXTURE and printed.

**Must not change:** enemy_fsm.gd, enemy.gd, tank.gd, cover.gd, player.gd, save_store.gd load/save rules,
every earlier test and its count, Esc/P/M/N/R behaviour, HUD, collision, shaders, CHANGE-BRIEF.md.

# HANDOFF — A10 run 2: start menu, pause menu, VICTORY keys

Implemented as planned above; no deviation, no stop condition hit. Nothing is committed.

## Files changed

| File | Change |
|---|---|
| `project.godot` | only `run/main_scene` → `res://scenes/menu.tscn`. |
| `scenes/menu.tscn` (new) | one `Control` "Menu" (full rect) with `scripts/menu.gd`. No `uid=` in the header (as `main.tscn`); the import did not add one. |
| `scripts/menu.gd` (new, + `.uid`) | builds the menu in `_ready()`: title, `best_label` ("Best: 74.35 s" / "Best: none yet", `"%.2f s"`), `start_btn`, `quit_btn`, a key hint. Injectable `save_path` (null = rule); `SaveStore.load()` only, never `offer()`/`save()`. Start: unpause + `change_scene_to_file(main.tscn)`. Quit: `get_tree().quit()`. `start_btn.grab_focus.call_deferred()`. |
| `scripts/save_store.gd` | added `DEFAULT_PATH`, `static resolve_path(tree, injected)`, `static is_test_session(tree)` (the run-1 rule moved here unchanged). `load()`, `offer()`, `save()`, `_corrupt()` untouched. |
| `scripts/main.gd` | path via `SaveStore.resolve_path` (`SAVE_PATH` and `_is_test_session()` removed; no other users, grepped). Read-only `round_elapsed_s`. Pause menu "PauseMenu" (Resume / Restart / Main menu) at (540, 400) under the existing PAUSED label, shown by `_set_paused(p)`, Resume focused. `_restart()` (pause Restart, VICTORY Play again, and R after VICTORY) and `_to_main_menu()`, both unpause first. VICTORY panel: Play again / Main menu, Play again focused; panel moved up from y 190 to 150 for the buttons; last text line "Press R to play again" → "Enter: choose   R: play again". `_menu_button()` helper. |
| `tests/test_menu.gd`, `tests/test_pause.gd`, `tests/test_victory_keys.gd` (new, + `.uid`) | 17, 33, 13 checks, below. |
| `HANDOFF.md` | this section and the plan. |

Not touched: `enemy_fsm.gd`, `enemy.gd`, `tank.gd`, `cover.gd`, `player.gd`, `shaders/`, `CHANGE-BRIEF.md`, every earlier test, `teach/`.

## Behaviour as built

- **Keys are unchanged**: Esc and P toggle pause (Esc never quit the game, so nothing to change there); M / N mute;
  R restarts only after VICTORY. New: while paused, ui_up / ui_down / ui_accept (arrows, Enter, Space — Godot's
  defaults) drive the pause menu; after VICTORY they drive Play again / Main menu. Esc/P still close the pause menu
  (the focused button does not consume them: the earlier Esc-key tests still pass).
- **Focus**: the first button of each screen is focused with `grab_focus.call_deferred()`; hidden menus lose focus
  (Godot releases focus when a control is hidden), so Space during play does not press a hidden button.
- **Round start**: unchanged code, main's first physics tick; with the menu as a separate scene that tick follows
  Start, so the run-1 note is resolved (test_menu: `round_elapsed_s` 0.0167 s right after Start).
- **Restart** = `reload_current_scene()`: a new main, enemies PATROL at their spawns, round time 0. In the game
  `ai_seed` is -1, so the enemies are re-randomized, not replayed with the same seed (brief §1 says "with its seeded
  state"; a seed carried across a restart was not in the design, so not done).
- **`accessibility_name`** exists on `Control` in 4.7.2: confirmed by the test (`"accessibility_name" in Button.new()`
  is true in `4.7.2-stable (official)`), and every button sets it.

## Tests (all through `scripts/with-scratch.sh`, identical counts at 30, 60, 144)

- `test_menu.gd` (17): accessibility_name exists; A: missing file → "Best: none yet", focus on Start one frame after
  opening, no file created; B: file `{"version": 1, "best_time_s": 74.35}` → focus on Start (F5), "Best: 74.35 s",
  both buttons have accessibility names, ui_down → Quit, ui_up → Start, ui_accept → `main.tscn` current, menu freed,
  unpaused, main not won and `round_elapsed_s` ≤ 0.25 s; `save.json` / `.tmp` / `save.corrupt.json` byte-identical.
- `test_pause.gd` (33): 1 (F3): YunqiZ at (870, 140), pause after 60 ticks (e0, e2 in ATTACK), focus on Resume, three
  accessibility names, 300 paused ticks: every enemy state and position identical on every tick, no new shell, round
  time unchanged; ui_accept on Resume unpauses and hides the menu; enemies move again. 2 (LOSE_TIME): R4 case A
  fixture; pause on the first tick e0 (CHASE) no longer `sees`; 300 paused ticks, state unchanged; right after Resume
  still CHASE; engaged ≥ 1 s after Resume; PATROL after 115 unpaused ticks since the loss (want 120 ± 10, at 60).
  3: Restart via ui_down + ui_accept: new main, old gone, unpaused, 3 enemies PATROL alive at spawn (≤ 2.83 px at 60),
  `round_elapsed_s` 0, not won. 4: Main menu via ui_down ×2 + ui_accept: `menu.tscn`, unpaused, focus on Start.
- `test_victory_keys.gd` (13): win by `take_damage(100000)` after 60 ticks; focus on Play again one frame after VICTORY;
  accessibility names; ui_accept → new main, unpaused, fresh (not won, round time 0, 3 enemies alive PATROL); second
  win → ui_down → Main menu → `menu.tscn`, unpaused.

## Final `bash scripts/run-a10-checks.sh` output (full)

```
== import
[  83% ] [90m[1mloading_editor_layout[22m | 编辑器布局就绪。[39m[0m
[92m[ DONE ][39m [1mloading_editor_layout[22m
[0m
== new A10 tests (30/60/144)
test_menu.gd @ 30: exit=0 errs=0 RESULT: 17 passed, 0 failed
test_menu.gd @ 60: exit=0 errs=0 RESULT: 17 passed, 0 failed
test_menu.gd @ 144: exit=0 errs=0 RESULT: 17 passed, 0 failed
test_pause.gd @ 30: exit=0 errs=0 RESULT: 33 passed, 0 failed
test_pause.gd @ 60: exit=0 errs=0 RESULT: 33 passed, 0 failed
test_pause.gd @ 144: exit=0 errs=0 RESULT: 33 passed, 0 failed
test_victory_keys.gd @ 30: exit=0 errs=0 RESULT: 13 passed, 0 failed
test_victory_keys.gd @ 60: exit=0 errs=0 RESULT: 13 passed, 0 failed
test_victory_keys.gd @ 144: exit=0 errs=0 RESULT: 13 passed, 0 failed
== save tests (60)
test_save_store.gd @ 60: exit=0 errs=0 RESULT: 57 passed, 0 failed
test_save_isolation.gd @ 60: exit=0 errs=0 RESULT: 5 passed, 0 failed
== A9 AI tests (60)
test_ai_pin.gd @ 60: exit=0 errs=0 RESULT: 56 passed, 0 failed
test_ai_r1_notice.gd @ 60: exit=0 errs=0 RESULT: 48 passed, 0 failed
test_ai_r2_wall.gd @ 60: exit=0 errs=0 RESULT: 9 passed, 0 failed
test_ai_r3_attack.gd @ 60: exit=0 errs=0 RESULT: 14 passed, 0 failed
test_ai_r4_lose.gd @ 60: exit=0 errs=0 RESULT: 26 passed, 0 failed
test_ai_r5_cover.gd @ 60: exit=0 errs=0 RESULT: 25 passed, 0 failed
test_ai_r6_wall_loss.gd @ 60: exit=0 errs=0 RESULT: 17 passed, 0 failed
test_ai_r7_stop.gd @ 60: exit=0 errs=0 RESULT: 51 passed, 0 failed
test_ai_r8_determinism.gd @ 60: exit=0 errs=0 RESULT: 7 passed, 0 failed
test_ai_f2_hysteresis.gd @ 60: exit=0 errs=0 RESULT: 19 passed, 0 failed
test_ai_debug.gd @ 60: exit=0 errs=0 RESULT: 15 passed, 0 failed
test_ai_r11_unstick.gd @ 60: exit=0 errs=0 RESULT: 24 passed, 0 failed
== baseline
BASELINE: 0 of 21 runs differ
== OVERALL: CLEAN
```

Other commands run: `bash scripts/import-game.sh` (ok), single runs of each new test at 60 before the batch (same
counts), `git status --short --untracked-files=all`. Only the known exit lines appear in the new logs
(`ObjectDB instances were leaked at exit`, `N resources still in use at exit`).

## New untracked files to commit

`scenes/menu.tscn`, `scripts/menu.gd` + `.uid`, `tests/test_menu.gd` / `test_pause.gd` / `test_victory_keys.gd` +
their `.uid`, and the nine new `logs/game_test_{menu,pause,victory_keys}_{30,60,144}fps.log`. Many committed
`logs/game_*.log` show as modified because the batch reruns overwrite them.

## Unverified / for the human

- **By eye, in a window (headless draws nothing):** the focus highlight on Start / Resume / Play again is visible on
  the dark ground and panels; the menu title, "Best: …" and hint are readable at 1280×720; the pause menu at
  (540, 400) sits under "PAUSED (Esc / P to resume)" without overlap; the VICTORY panel (moved to y 150, now taller)
  fits on screen and shows Time, Best and "NEW BEST!" correctly; mouse clicks on all buttons still work; a full
  keyboard-only run: menu → Start → Esc → Restart → win → Play again → Main menu → Quit (F5).
- `run/main_scene` change: launching the project (F5 in the editor, or the export) now opens the menu; not run here.
- Quit is not pressed by any test (it would end the test process).
- Screen-reader output for `accessibility_name` is not checked (only that the property is set).
- In test mode every reloaded main starts with no best (path ""), so the VICTORY text shows "NEW BEST!" every round
  in tests; in the game the best comes back from `save.json` on each reload. If the session cannot write (NEWER /
  UNREADABLE / write failure), the in-memory best is lost on Restart (each main has its own SaveStore, run-1 behaviour).
- Restart re-randomizes the enemies in the game (`ai_seed` -1); "seeded state" across a restart is not implemented.
- `ai_cover_yard.tscn` also uses `main.gd`: its Main menu / Restart buttons exist but were not exercised.
- YunqiZ's respawn while the pause menu is open is not tested. From reading the code (not run): the 2 s respawn
  timer is `get_tree().create_timer(2.0)` in `_on_player_destroyed`, whose `process_always` defaults to true, so it
  keeps counting during pause and YunqiZ may respawn while paused. Not changed (outside this run's design); it
  belongs with the run-3 respawn audit.

---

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
