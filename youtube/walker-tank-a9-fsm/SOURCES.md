# SOURCES — walker-tank-a9-fsm

Every claim in the film comes from one of these (see FACTCHECK.md, one row per claim).

## walker-TANK repository, revision bb15755 (read through `git archive`, never modified)
- `CHANGE-BRIEF.md` — the technique (§1), the learner (§2), LO1–LO4 (§3), the priority table, hysteresis, cover point and clock (§4), budget (§6), exercises (§7), revisions R1–R6 (R5: the stuck tank; R6: E1 redesigned).
- `teach/TUTORIAL.md` — §2 setup (GODOT, import-teach.sh), §5 E1, §8 the clock, §10 the Challenge and its printed line.
- `teach/DEBUGGING.md` — A1 (stuck tank, R11 failure numbers), A2 (`hit_from_inside`), B1 (mutations 6/7 → 9/9).
- `FRICTIONAL.md`, "Assignment 9" — sessions 1–13, the mutation reruns (9 of 9), the cost runs (0.0143 / 0.0145 / 0.0143 ms, i7-12700H), my playtest (R5/R11), session 12 (E1 trap does not occur in Godot 4.7.2), the tutorial written by me in Chinese and translated by Claude chat.
- `scripts/ai/enemy_fsm.gd` — the code excerpts (exact lines, numbers shown on screen).
- `logs/r11_before_fix_60fps.log` (FAIL, 307 ticks, 5.12 s), `logs/game_test_ai_r11_unstick_60fps.log` (PASS, 2 ticks, 0.03 s), `logs/cost_ai_run1-3.log`, `logs/mutations/summary.txt`, `logs/a9-baseline.txt`.
- `CLAUDE.md` ownership and git history (commit messages) — who did what, the fresh-clone walkthrough commit `6064e96` (four tutorial gaps fixed: GODOT env var, how to open the starter, file per exercise, what success looks like).
- Tag `a8` = `13f70c2` (the old enemy: `scripts/enemy.gd` wander + turret toward YunqiZ every tick); commit `c1606ca` (before the R11 fix).

## My own runs for this film (2026-12-10, on git-archive scratch copies)
- `_qc/verify-2026-12-10.txt` — 12 AI tests × 30/60/144 fps all exit 0; `run-baseline.sh` 0 of 21 runs differ; each exercise check FAIL on the starter and PASS on the solution.
- `evidence/terminal/` — E1 on the starter (FAIL, the R6 message), my edit (`e1_fix.diff`), E1 after the edit (PASS), the Challenge (`17 decisions, mean interval 0.1000 s`).
- `capture/*.avi` + `capture/*-inputs.jsonl` — the six gameplay takes (CAPTURE.md).

## Outside sources (named on screen in B04/B05; nothing else said about commercial games)
- Jeff Orkin, "Three States and a Plan: The A.I. of F.E.A.R.", GDC 2006 — shown on screen in B04 (fix 1, 2026-12-10):
  - GDC Vault page: https://gdcvault.com/play/1013394/Three-States-and-a-Plan (HTTP 200 on 2026-12-10; page title "Three States and a Plan: The AI of F.E.A.R.", speaker Jeff Orkin, GDC 2006).
  - Mirror of the paper: https://pages.cs.wisc.edu/~dyer/cs540/handouts/gdc2006_orkin_jeff_fear.pdf (HTTP 200 on 2026-12-10, `application/pdf`, 2,434,811 bytes, SHA-256 `72965c88cbb2fd4185834e5aebd36a969960452878b75ff484daf2dc849a143b`). Read 2026-12-10. Page 1: "The FSM for characters in F.E.A.R. has only three states, and we use A* to plan sequences of actions as well as to plan paths." Page 2: "The three states in our state machine are Goto, Animate, and UseSmartObject." Author line: "Jeff Orkin, Monolith Productions / M.I.T. Media Lab".
  - "GDC 2006" is confirmed by the GDC Vault page. The year of F.E.A.R. (2005) comes from the film prompt; the paper's text does not print it.
  - No longer shown: https://alumni.media.mit.edu/~jorkin/gdc2006_orkin_jeff_fear.pdf, the URL in the first master (returned 404 on 2026-12-10, again when fix 1 was made). The first build read the Internet Archive copy (http://web.archive.org/web/20231011072949/https://alumni.media.mit.edu/~jorkin/gdc2006_orkin_jeff_fear.pdf); its quoted text matches the mirror.
- Jamey Pittman, "The Pac-Man Dossier" — https://pacman.holenet.info (read 2026-12-10). Chapter 2: "Ghosts have three mutually-exclusive modes of behavior they can be in during play: chase, scatter, and frightened." and "Ghosts alternate between scatter and chase modes during gameplay at predetermined intervals." Chapter 1: Namco, released 1980.
- No art, logo, sound or footage from either game is used; B04/B05 are my own drawings, labelled "drawing · no art from the game".
