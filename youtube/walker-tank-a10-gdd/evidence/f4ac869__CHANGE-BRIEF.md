# CHANGE-BRIEF — Assignment 10: Final Project, From Brief to Export

walker-TANK · starts from tag `a9` · Godot 4.7.2 stable · Forward+ · Windows 11 (i7-12700H, RTX 3060 Laptop GPU)
Written 2026-12-16, before the first agent run. Earlier briefs stay at their tags (`git show a9:CHANGE-BRIEF.md`). Revisions go below the original, dated; the original is never rewritten.

Layout note: `project.godot` is at the repository root, not in `godot/`. Every command that the assignment writes as `--path godot` is run here as `--path .`.

---

## 1. The element: the enemy-tank state machine, finished

**Technique (unchanged from A9):** `scripts/ai/enemy_fsm.gd`, called from `scripts/enemy.gd` `_think()`. Four states, `PATROL`, `CHASE`, `ATTACK`, `TAKE_COVER`, from a priority table on a 0.1 s decision clock accumulated from physics `delta`; hysteresis (sight 420/480 px, attack 300/340 px); `LOSE_TIME` 2.0 s; cover on the far side of the nearest standing wall; detour round a wall's end (R11). No technique change, so no rejected-options section is needed.

**Scenes it works in at a10:** `scenes/main.tscn` (the level, three enemies) and `scenes/ai_cover_yard.tscn` (second scenario). The teaching copies in `teach/starter` and `teach/solution` stay separate projects and are not touched.

**What "finished" means here.** In A9 the FSM met YunqiZ, walls and shells. At a10 it also meets:
- the **start menu**: enemies must not think, move or fire while the menu is up;
- the **pause menu**: pausing must freeze the decision clock and `LOSE_TIME`, so an enemy does not "forget" YunqiZ during a pause;
- **restart** from the pause menu: every enemy starts again in `PATROL` with its seeded state, not the state it had when paused;
- **YunqiZ's respawn**: when YunqiZ is destroyed he respawns at the spawn point (`main.gd` line 3). The FSM still holds his last seen position and `LOSE_TIME`, which A9's scenario scenes never exercised across a respawn;
- the **end of the round** (the VICTORY screen): enemies stop deciding once the round is over.

Wall loss while in `TAKE_COVER` is already covered by A9's `tests/test_ai_r6_wall_loss.gd`, so it is not the audit target.

## 2. The test contract

Tests **read**: each enemy's read-only properties in `scripts/ai/enemy_fsm.gd` (`state` line 46, `sees` line 52, `cover_point` line 58, `has_cover` line 63), enemy and YunqiZ positions, health, and results the scene records (round over, round time, save-load status). Save tests read the save file at the path the test injected, and the loader's returned status.

Tests **never read or call**: `choose_state()`, `cover_point()`, `can_see()`, the decision-clock accumulator, or any private field (`_state`, `_acc`, `_clock`, `_last_seen_pos`, `_trail`, …). YunqiZ is moved only as a printed fixture (a position set before the run and printed in the log).

Time modes: AI and menu tests at `--fixed-fps` 30, 60 and 144 through `scripts/run-test.sh`; save tests at 60 (they count no frames). A run is clean only if it exits 0 and its log has no `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` line.

## 3. Save rules (written before any save code)

**What is saved:** the best round time, i.e. the time from the round start to the third enemy destroyed, counted in physics ticks and stored as seconds (`ticks / physics_ticks_per_second`). Only a won round can set it.

**Path:** `user://save.json`. On Windows `user://` is `%APPDATA%\Godot\app_userdata\<project name>\` (to verify in the first run: print `OS.get_user_data_dir()` and record the real path in TEST-REPORT.md). The path is **injectable** (`SaveStore.path`); the game sets it at start-up, tests set their own.

**Format and version:** UTF-8 JSON, one object:

```json
{ "version": 1, "best_time_s": 74.35 }
```

`version` is an integer and is read **before any other field**. `best_time_s` is a finite number greater than 0, or `null` for "no best yet".

**Load rules, in this order:**

| Case | What happens | Live state | Writes this session |
|---|---|---|---|
| File missing | No warning; first run | defaults (`best = null`) | yes |
| Not valid JSON, not an object, or `version` missing / not an integer | `push_warning`, game plays | defaults | yes, after copying the bad file once to `save.corrupt.json` |
| `version` > 1 (newer) | `push_warning("save is from a newer version; it will not be changed")` | defaults | **none**, whatever happens in play |
| `version` = 1 but a field is wrong (wrong type, NaN, ≤ 0) | treated as corrupt (row 2) | defaults | as row 2 |
| `version` = 1 and every field valid | loaded | from the file | yes |

The **whole file is validated before any live state changes**: the loader builds a candidate value, and only a fully valid candidate replaces the live one.

**Write rules:**
1. Write only when a won round beats the best (or there is none), and only if this session may write (not newer-version, not test mode without a path).
2. Write the whole object to `save.json.tmp`, close it, then rename it over `save.json`.
3. If any step fails (folder not writable, rename fails): `push_warning`, keep the new best in memory for this session, keep playing, do not retry every frame.

**Test isolation (primary rule, in code):** a test-mode session saves nothing unless the test sets `SaveStore.path`. A test asserts that the real save folder is byte-for-byte unchanged after the suite.

**Backstop (Windows):** `HOME` does nothing on Windows; every save-touching run uses `APPDATA="$(cd ..; pwd -W)/scratch-appdata"`. Before relying on it I print `OS.get_user_data_dir()` with and without the override and record both in TEST-REPORT.md (F2).

## 4. Export target and renderer

**Target:** Windows Desktop (x86_64), as promised in the A8 pitch.
**Renderer:** Forward+, unchanged. Windows Desktop supports Forward+, so **no renderer switch** is needed, and the A5 shaders, A6 particles (CPUParticles2D burst, GPUParticles2D smoke with turbulence) and A7 animation are not put at risk. Decals, compute shaders, particle trails and particle SDF collision are therefore not at risk either. I will still run the full baseline once on the final build.

**Preset:** one preset named `Windows Desktop`, excluding `tests/*`, `logs/*`, `prompts/*`, `captures/*`, `audit/*`; committed `export_presets.cfg`; `.godot/export_credentials.cfg` never committed.

**State I expect to claim:** **export-ready on my own machine only.** I install the 4.7.2 templates (about 1.3 GB; D: has 67 GB free), export, launch the `.exe`, play one full round, and record its SHA-256. It is not tested on a second machine, and the claim says so. Before installing the templates I run `--export-release` once and keep the missing-template error as evidence of the source-ready step. If the templates cannot be installed or the build does not run, I claim **source-ready, not export-ready** instead.

## 5. The pitch ledger (from `pitch/PROJECT-BRIEF.md` at tag a8)

The list below is copied from `git show a8:pitch/PROJECT-BRIEF.md`.

| A8 "will exist" item | Prediction | Why |
|---|---|---|
| Title screen and win/lose screens | change | the start menu is the title screen (new in a10); the VICTORY screen already exists (`main.gd` line 375); there is no lose screen because the game has no lose state: YunqiZ respawns. I keep respawn as a design decision instead of adding lives. |
| One level playable from start to end | deliver | `main.tscn`, three enemies, win and lose |
| Windows desktop export, run on a second machine | change | exported and played on my own machine; no second machine before Dec 20 |
| One-command test runner and a TEST-REPORT a stranger can rerun | deliver | `scripts/run-baseline.sh` exists; a10 adds the AI, save and menu tests to it |
| A log of what changed between the editor and the exported build | deliver | notes from playing the exported build against the editor run, in TEST-REPORT.md |

## 6. Predictions, in writing

1. **A gap the A9 tests do not cover (the audit will probe it):** YunqiZ's respawn. When YunqiZ is destroyed while an enemy is in `ATTACK` or `CHASE`, I predict the enemy drives to his death position for up to `LOSE_TIME` and then patrols, and that an enemy whose patrol passes within 420 px of the spawn point sees him at once after respawn, so he can be shot before he can move ("spawn camping"). No A9 test destroys YunqiZ. Audit script: `audit/audit_respawn.gd`, measuring for each enemy the state sequence after the death, the ticks until the first `ATTACK` on the respawned YunqiZ, and the minimum enemy distance to the spawn point over 600 ticks, at 30, 60 and 144 fps. A second candidate, checked by the pause test (F3): `LOSE_TIME` keeps counting during pause.
2. **Where existing tests' runs will be saved once persistence exists:** any earlier test that plays `main.tscn` to a win would call the save. By a grep for round-end words these are `tests/cost_ai.gd`, `tests/test_ai_pin.gd`, `tests/test_ai_r7_stop.gd` and `tests/test_sound_triggers.gd`; each would on the win write to my real `%APPDATA%\Godot\app_userdata\...\save.json`. The test-mode rule must stop it; the `APPDATA` backstop catches it if the rule fails.
3. **Files a fresh-clone import creates that are not committed:** only `.godot/` (ignored) in the root and in `teach/starter` and `teach/solution`. If any `.uid` file for an a10 script is missing from the commit, it appears in `git status --short`; I expect none after I commit them.
4. **Without templates:** `--export-pack` succeeds (no templates needed) and writes a `.pck`; `--export-release` fails with a missing-template error naming the `4.7.2.stable` folder and writes no `.exe`. I expect its exit code to be non-zero.
5. **Pack contents:** `tests/` ships unless excluded; `teach/` does not ship, because a folder with its own `project.godot` is skipped by the editor's file system (to be confirmed in the pack listing); folders with `.gdignore` (`captures/`) do not ship.

## 7. Predicted failure cases and how I will check them

| # | Failure | Check |
|---|---|---|
| F1 | Renaming `save.json.tmp` over an existing `save.json` fails on Windows | a round-trip test that saves twice in a row and reads back the second value |
| F2 | The `APPDATA` override does not move `user://` | print `OS.get_user_data_dir()` with and without it; paste both |
| F3 | Enemies think or fire while the start menu or pause menu is up | a menu test: open pause for 300 ticks, assert every enemy's state and position unchanged and no shell spawned |
| F4 | A newer-version file is overwritten after a winning round | a test: write `version: 2`, win a round with a better time, assert the file is byte-identical |
| F5 | Focus is not on Start when the menu opens, so the keyboard does nothing | a test reads `get_viewport().gui_get_focus_owner()` one frame after start; and my own keyboard-only run |
| F6 | The pack ships `tests/` or misses an imported asset | read the pack listing; play the exported build if built |

## 8. Order of agent runs

1. Persistence (`SaveStore`, save tests, test-mode rule).
2. Start and pause menus, with the FSM paused behind them.
3. Audit of the respawn gap (I write the case; the agent scripts it).
4. Export preset and pack listing.
No renderer switch run is needed (section 4).

Each run ends by writing `HANDOFF.md`; each next run starts by reading it and rerunning every test it lists. I read the diff, rerun the tests myself, then commit between runs.

---

## Revisions

### R1 — 2026-12-16, after run 1 (persistence)

- **Prediction 3 was wrong.** A fresh import created `.uid` files for 17 scripts from A6–A9 that were never committed (`enemy_fsm`, `ai_debug_draw`, the 12 `test_ai_*` tests, `cost_ai`, `test_anim_edges`, `print_user_dir`). They are committed with run 1; the clean-clone check must show `git status --short` empty.
- **F1 did not happen:** `DirAccess.rename_absolute` replaces an existing `save.json` on Windows (two saves in a row read back the second value).
- **F2 did not happen:** `APPDATA` moves `user://` on Windows (`evidence/a10/appdata-backstop.txt`).
- **Test mode** is detected by either signal, a script on the SceneTree or `--script`/`-s` in the command line; both fired in `test_save_isolation.gd`. Added after reading the agent's plan, which relied on the command line alone.
- **Added a test** that a file with `version: 2` and an invalid `best_time_s` returns NEWER, not CORRUPT, and stays byte-identical: the only case that proves version is read first.
- **Prediction 2 held:** `test_sound_triggers`, `test_ai_pin` and `test_ai_r7_stop` reach VICTORY; in test mode their path is empty and no `save.json` appears.

### R2 — 2026-12-16, after run 2 (menus)

- **Section 1 was wrong about Restart.** I wrote that every enemy starts again "with its seeded state". In the game, enemies get a new random seed on every load, so Restart gives a fresh random round. Kept as is: carrying the seed across a reload was not in the design and does not change what the player sees.
- **F3 did not happen:** in `test_pause.gd` an enemy that lost YunqiZ just before a 5 s pause was still chasing after Resume and patrolled 115 unpaused ticks after losing him (expected 120 ± 10), so `LOSE_TIME` does not count during pause; enemy states and positions are unchanged over 300 paused ticks and no shell spawns.
- **F5 did not happen:** focus is on Start, Resume and Play again one frame after each screen opens (`test_menu`, `test_pause`, `test_victory_keys`), at 30, 60 and 144 fps.
- **New lead for the respawn audit (run 3):** by reading the code, the agent found that YunqiZ's 2 s respawn timer uses `create_timer`, which keeps counting while paused, so he may respawn during a pause. Not yet run.
- Esc already paused the game (it never quit), so the key behaviour is unchanged; the pause menu sits under the existing PAUSED label.

### R3 — 2026-12-17, after run 3 (respawn audit)

- **Prediction 1 was half wrong.** While YunqiZ is dead, enemies do not move at all (their FSM is frozen, 0.00 px); I did not predict that. After respawn they keep ATTACK briefly, drive to his death position, then patrol about 1.9 s later: that part held. Spawn camping happens only when he dies at or near the spawn: in normal play he died there in 4 of 5 seeds, and the killer was in range and in ATTACK on his first tick back; his 1.0 s invulnerability is the only protection.
- **Bug A confirmed and fixed:** before, he respawned on paused tick 118-120 (1 tick of game time); after, never under pause, and exactly 2.000 s of unpaused time after death (a physics-tick countdown in main.gd replaces create_timer).
- **Bug B was smaller than I wrote in FRICTIONAL:** he never respawned after VICTORY (45 of 45 runs); only the message stayed, 300 of 300 ticks, because nothing hid it. Fixed: the win cancels a pending respawn and hides the message; 0 of 300 ticks after.
- **Overlap is visual only:** collision bodies never sink in by more than 1.1 px (1 tick); the hull sprite is about 88.5 px wide against a 33.2 px collision circle, so tanks are drawn over each other on 13-69% of ticks.
- **Decision (mine): spawn camping and the sprite overlap are not fixed;** both go to Known limitations. Fixing either means changing the FSM, enemy.gd or tank.gd's collision radius, which the 12 A9 AI tests depend on, three days before the deadline; camping needs a death at the spawn and he has 1.0 s of invulnerability; neither playtest felt camped.
- Before-fix evidence: evidence/a10/audit/before/ (audit at 30/60/144, regression test at 60 with 5 FAIL).

### R4 — 2026-12-17, export without templates

- **Prediction 4 held:** with no templates installed, `--export-pack` exited 0 and wrote a pack; `--export-release` exited 1 with "Cannot export project with preset "Windows Desktop" due to configuration errors", naming the missing `windows_debug_x86_64.exe` and `windows_release_x86_64.exe` under `export_templates/4.7.2.stable/`, and wrote no .exe (`evidence/a10/export/04-export-release-no-templates.log`).
- **Prediction 5 held, and was incomplete:** tests/, logs/, prompts/, evidence/ shipped 0 files (excluded); teach/ (own project.godot) and design/ (.gdignore) shipped 0. But reading the first listing (`03a-pack-listing-first.txt`, 147 files) showed development scenes I had not thought about: the four A6 previews (`price_scene`, `shoot_preview`, two effect previews) and `gallery`, `hint_experiment`, `scratch_standard`, `asset_room_3d`. None is opened by the game (only menu.tscn and main.tscn are) and the game code does not reference them, so they are now excluded with tools/ and docs/. Final listing (`03b-pack-listing-final.txt`): 121 files, 5 scenes (menu, main, ai_cover_yard, two effects).
- The pack is exported as a ZIP rather than a .pck, so its contents can be listed with Python's zipfile.

### R5 — 2026-12-17, export with templates

- Installed only the Windows x86_64 templates (the 4.7.2 manager lets me pick one platform). `--export-release` exited 0 with no ERROR or WARNING: `walker-TANK.exe` (109 MB) and `walker-TANK.pck` (7.3 MB), SHA-256 in `evidence/a10/export/07-build-sha256.txt`, source 67162a9.
- I played the exported build: no `(DEBUG)` in the title, shaders, particles, animation, sound, FSM and menus all worked; it wrote a new best (46.32 s) to the same save.json as the editor run.
- **State claimed: export-ready on my own machine only.** The A8 pitch item "run on a second machine" is changed, not delivered. The pitch item "a log of what changed between the editor and the exported build" is delivered: `evidence/a10/export/EDITOR-VS-EXPORT.md`.
- Later isolation checks compare with `evidence/a10/real-userdir-after-export.txt`.

### R6 — 2026-12-18, clean-clone rehearsal

- **Prediction 3, final:** after R1 committed the missing .uid files, a fresh clone still showed 31 `.import` files as modified after import. `git diff` was empty: with `core.autocrlf=true` Git checked them out CRLF and Godot rewrote them LF. Fixed with `.gitattributes` (`*.import text eol=lf`); a new clone then had 0 files in `git status` after the import, after the teach imports and after every check.
- In the clone, `run-a10-checks.sh` was CLEAN with the same counts as my working copy; teach/solution e1–e3 PASS, teach/starter e1–e3 FAIL on assertions with 0 script errors. Evidence: `evidence/a10/clean-clone/`. To repeat at tag a10 before submitting.
