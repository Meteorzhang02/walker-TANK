# TEST-REPORT — Assignment 10: final project, from brief to export

walker-TANK · Godot 4.7.2 stable (official) · Forward+ · Windows 11 · Intel i7-12700H, NVIDIA RTX 3060 Laptop GPU
Final submitted revision: see `SUBMISSION.md`. Every result below is from my own runs unless marked "agent".
Earlier test reports: `docs/a9/TEST-REPORT.md` (A9) and `docs/` (by assignment).

## 1. How to rerun everything

```bash
git clone https://github.com/Meteorzhang02/walker-TANK.git && cd walker-TANK
export GODOT=/path/to/Godot_v4.7.2-stable_win64_console.exe   # the scripts default to my path
bash scripts/import-game.sh          # import once; git status --short must stay empty
bash scripts/run-a10-checks.sh       # every check below; last line must be "OVERALL: CLEAN"
bash scripts/import-teach.sh         # then the exercise checks in section 6
```

`run-a10-checks.sh` runs each Godot process through `scripts/with-scratch.sh`, which sets `APPDATA` to
`../scratch-appdata` so `user://` never points at the real save folder (on Windows `user://` lives under
`%APPDATA%`; `HOME` does nothing). A run counts as clean only if it exits 0 and its log has no `SCRIPT ERROR`,
`SHADER ERROR` or `Failed loading resource` line. The exit-time "resources still in use" / "ObjectDB instances
leaked" lines are a known Godot report, not a failure (CLAUDE.md).

## 2. Baseline (every earlier test)

`bash scripts/run-baseline.sh` reruns the 21 earlier runs (A5–A9) and compares their counts with
`logs/a9-baseline.txt`: **`BASELINE: 0 of 21 runs differ`** after every A10 change (last on 18 Dec, in my
working copy and in the fresh clone). The 12 A9 AI tests keep their counts at 60 fps (and at 30 and 144 in run 1):
pin 56, r1 48, r2 9, r3 14, r4 26, r5 25, r6 17, r7 51, r8 7, f2 19, debug 15, r11 24.

## 3. A10 tests

| Test | What it checks | fps | PASS | Failed first? |
|---|---|---|---|---|
| `test_save_store.gd` | SaveStore: round trip, two saves in a row, missing, 7 corrupt files, a bad version-1 file keeps the live best, newer version (also with a bad field: must be NEWER, byte-identical), unwritable | 60 | 57 | written with the store |
| `test_save_isolation.gd` | a test-mode session that sets no path writes nothing; plays to VICTORY; both test-mode signals logged | 60 | 5 | — |
| `test_menu.gd` | focus on Start, Up/Down, accessibility names, best shown / "none yet", Start loads main, menu never writes | 30, 60, 144 | 17 each | — |
| `test_pause.gd` | focus on Resume; 300 paused ticks: enemies frozen, no shells; LOSE_TIME does not run; Restart and Main menu unpaused | 30, 60, 144 | 33 each | — |
| `test_victory_keys.gd` | focus on Play again; Enter reloads unpaused | 30, 60, 144 | 13 each | — |
| `test_keyboard_aim.gd` | Q / E: +180.000° / −180.000° in 1 s; last input wins; shell 0.000° off the turret | 30, 60, 144 | 11 each | — |
| `test_accept_guard.gd` | a held Enter does not press Play again / Resume; a fresh press does; "57.72 s" format | 30, 60, 144 | 14 each | **no**: it passed 14/14 before the guard existed (see 9) |
| `test_respawn_rules.gd` | no respawn while paused; 2.0 s of game time after death; none after VICTORY; normal respawn unchanged | 30, 60, 144 | 28 each | **yes**: 23 passed, 5 failed on the unchanged code (`evidence/a10/audit/before/`) |
| `test_respawn_message.gd` | respawn message hidden while paused, back on Resume, never after VICTORY | 30, 60, 144 | 14 each | **yes**: 12 passed, 2 failed (visible on 60 of 60 paused ticks) |

`tests/audit_respawn.gd` measures only and asserts nothing (section 5).

## 4. Persistence and test isolation

- **APPDATA backstop verified on Windows:** without it `OS.get_user_data_dir()` is
  `C:/Users/HP/AppData/Roaming/Godot/app_userdata/walker-TANK`; with `with-scratch.sh` it is
  `D:/CSYE7270/assignment2/scratch-appdata/Godot/app_userdata/walker-TANK` (`evidence/a10/appdata-backstop.txt`).
- **Primary rule (in code):** a test-mode session (a script on the SceneTree, or `--script` on the command line)
  saves nothing unless the test sets a path. Earlier tests that reach VICTORY (`test_sound_triggers`,
  `test_ai_pin`, `test_ai_r7_stop`) left no `save.json` in the scratch folder.
- **Against the real folder:** `test_save_isolation.gd` run without the wrapper, then
  `scripts/check-real-save.sh <snapshot>`: **REAL SAVE FOLDER UNCHANGED** after runs 1, 2, 2b and 3. The script
  ignores `logs/`, `shader_cache/` and `vulkan/`, which Godot rewrites on every run; snapshots in
  `evidence/a10/real-userdir-*.txt`.
- **Real saving (HUMAN CHECK):** I won rounds and the real `save.json` held `{"version":1,"best_time_s":57.72…}`,
  later 46.32 from the exported build, with no `.tmp` or `.corrupt.json` left behind; the best survived quitting
  and relaunching (`evidence/a10/human-check/04`, `05`).
- **Not tested:** the UNREADABLE status (no way found to make an existing file unopenable headless) and a failed
  rename (the rename over an existing file was shown to work on Windows).

## 5. Respawn audit (before and after the fixes)

`tests/audit_respawn.gd`, 5 seeds, 30 / 60 / 144 fps; before logs in `evidence/a10/audit/before/`.

| Measure | Before | After |
|---|---|---|
| Respawn while paused | on paused tick 118–120 (1 tick of game time) | never in 300 paused ticks; 2.000 s of unpaused time after death |
| Respawn after VICTORY | never (45 of 45) | never |
| Respawn message after VICTORY | visible 300 of 300 ticks | 0 of 300 |
| Respawn message while paused | visible 60 of 60 ticks (run 3b) | 0 of 60 |
| Spawn camping | killer in range and attacking on his first tick back when he died at the spawn (4 of 5 seeds) | not fixed (Known limitations) |
| Enemy overlap | bodies sink ≤ 1.1 px for 1 tick; sprites drawn over each other on 13–69 % of ticks | not fixed (visual only) |

## 6. Exercise checks (teach/, from A9)

In the fresh clone after `bash scripts/import-teach.sh` (both exit 0, 0 errors):
`GODOT_PROJECT=teach/<p> bash scripts/run-test.sh check_eN_*.gd 60`.

| Check | solution | starter |
|---|---|---|
| e1 can_see | PASS, exit 0 | FAIL (1 failure), exit 1, 0 script errors |
| e2 choose_state | PASS, exit 0 | FAIL (5 failures), exit 1, 0 script errors |
| e3 cover_point | PASS, exit 0 | FAIL (6 failures), exit 1, 0 script errors |

## 7. Export

- No templates: `--export-pack` exit 0 (a ZIP, listed with Python); `--export-release` exit 1 naming the missing
  `windows_debug_x86_64.exe` and `windows_release_x86_64.exe` (`evidence/a10/export/04-…log`).
- The first pack listing shipped 8 development scenes; excluded; final pack 121 files, 5 scenes
  (`03a-…`, `03b-pack-listing-final.txt`).
- With the Windows x86_64 templates: `--export-release` exit 0, no ERROR or WARNING; SHA-256 of the .exe and .pck
  in `07-build-sha256.txt`.
- **HUMAN CHECK:** I played the exported build: no `(DEBUG)` in the title; shaders, particles, animation, sound,
  AI, menus all worked; it wrote a new best. Differences are in `evidence/a10/export/EDITOR-VS-EXPORT.md`.
  **State: export-ready on my machine only.** Not run on a second machine.

## 8. Price

`PERFORMANCE.md`: the AI costs 0.0161–0.0165 ms per enemy per tick in the worst case (budget 0.05 ms, PASS).
An A9 control run on the same day shows most of the change since A9 is the machine; A10 adds about 5 %. The
particle test's frame column is capped at 6.9 ms, so it shows no condition past the cap and nothing about effect cost.

## 9. Human checks in a window

| Date | What I did | Result | Evidence |
|---|---|---|---|
| 16 Dec | menu, pause, win, best, quit and relaunch | passed | `evidence/a10/human-check/01`–`05` |
| 16 Dec | tried to play without the mouse | **failed: no keyboard aim** → run 2b | FRICTIONAL |
| 16 Dec | let YunqiZ die, paused at once | **he respawned while paused** → run 3 | FRICTIONAL |
| 16 Dec | keyboard-only round, Space held into VICTORY | passed; Play again not pressed; **respawn message over VICTORY** → run 3 | `06` |
| 17 Dec | the run-3 fix | no respawn while paused, back about 2 s after Resume; **message over PAUSED** → run 3b | `07` |
| 17 Dec | the run-3b fix | only PAUSED and the pause menu; message back on Resume | `08` |
| 17 Dec | the exported build | passed | `evidence/a10/export/08-exported-menu-best.png` |

The accept guard: holding Space into VICTORY did not restart the round, but with the guard in place this cannot
show the guard is needed, and its headless test passed without it. No test or playtest shows it is necessary.

## 10. Fresh clone

`evidence/a10/clean-clone/` (rehearsal on 18 Dec, from GitHub, at 9a17db3): the first clone showed 31 `.import`
files modified after import, line endings only; fixed with `.gitattributes` (`*.import text eol=lf`). A new clone
then had 0 files in `git status` after the import, after the teach imports and after every check;
`run-a10-checks.sh` CLEAN with the same counts; the teach checks as in section 6. To repeat at tag `a10`
(`SUBMISSION.md`).

## 11. Not tested

The Quit button (pressing it ends the test), the R key after VICTORY (the Play again button is tested), the 0.8 s
reload, the cracked cover stage, the 0.3 s double-hit rule, music pausing with the game, the menus in
`ai_cover_yard.tscn`, the mixed-case AI cost, 60 FPS at 1920×1080 in a window, a second machine.
