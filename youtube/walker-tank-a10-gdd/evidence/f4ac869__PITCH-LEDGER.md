# Pitch ledger — A8 promises against the a10 build

The "Will exist" list is copied from `pitch/PROJECT-BRIEF.md` at tag `a8`. "Predicted" is what I wrote in
`CHANGE-BRIEF.md` section 5 on 2026-12-16, before any agent run. "Outcome" is what the a10 build has.

| # | A8 "will exist" | Predicted (16 Dec) | Outcome | Evidence |
|---|---|---|---|---|
| 1 | Title screen and win/lose screens | change | **changed.** Title screen: built (`scenes/menu.tscn`, Start, Quit, best time). Win screen: VICTORY with time, best and NEW BEST, Play again and Main menu. Lose screen: **dropped**, because the game has no lose state: YunqiZ respawns. I kept respawn as a design decision instead of adding lives. | `tests/test_menu.gd`, `tests/test_victory_keys.gd`; `evidence/a10/human-check/01`, `03`, `05` |
| 2 | One level playable from start to end | deliver | **delivered.** `scenes/main.tscn`, three enemy tanks, from the start menu to VICTORY and back, with the keyboard only or with the mouse. | my playtests (46.32 s, 57.72 s, 69.58 s); `tests/test_save_isolation.gd` plays to VICTORY; the exported build |
| 3 | Windows desktop export, run on a second machine | change | **changed.** Windows Desktop release export built and played on my own machine (export-ready there). Not run on a second machine: none was available before 20 Dec. | `evidence/a10/export/` (preset, pack listing, release log, SHA-256, `EDITOR-VS-EXPORT.md`) |
| 4 | One-command test runner and a TEST-REPORT a stranger can rerun | deliver | **delivered.** One command, `bash scripts/run-a10-checks.sh` (every A10 test at 30/60/144, the save tests, the 12 A9 AI tests, the 21-run baseline), gave OVERALL: CLEAN in a fresh clone from GitHub on 18 Dec, and the teach projects behaved as written (solution PASS, starter FAIL on assertions). The clone first showed 31 .import files changed after import (line endings only); fixed with `.gitattributes`. TEST-REPORT.md lists every command. | `evidence/a10/clean-clone/`, `TEST-REPORT.md` |
| 5 | A log of what changed between the editor and the exported build | change or drop | **delivered.** I had predicted it might be dropped if the release export failed; it did not fail. | `evidence/a10/export/EDITOR-VS-EXPORT.md` |

## Built but not promised in A8

Persistence of the best time across runs, a pause menu, keyboard-only play (Q / E aim), and three respawn fixes
found by playing (no respawn under pause, no message over VICTORY, no message over PAUSED).

## How my predictions did

Items 2, 3 and 4 went as predicted. Item 1: I predicted "change" for the right reason (the start menu is new) but
had not yet noticed there was no lose state; I found that while checking the brief against `main.gd`. Item 5:
I was more pessimistic than needed.
