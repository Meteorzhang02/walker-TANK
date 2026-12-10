# A9 film prompt — walker-TANK: teaching an enemy-tank state machine (Explain → Show → Try)

Make my CSYE 7270 Assignment 9 explainer film. It is graded; every rule below maps to a rubric line. Read this whole file first, then read the installed skill instructions you will use (the Brutalist `godot-walkthrough` workflow with the `walker` modifier for Show, and `show-tell` for Explain if installed) and follow them. If a skill is missing, stop and tell me which.

## Paths

- Game repo (read only): `D:/CSYE7270/assignment2/walker-TANK`. Revision to show: `git rev-parse --short HEAD` at start; say it on screen and in the outro.
- Godot console exe: `D:/CSYE7270/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe`. Godot 4.7.2, Forward+.
- Capture from scratch copies made with `git archive` (as in the A7 and A8 films). Never change the game repo. Film records go in `D:/CSYE7270/assignment2/walker-TANK/youtube/walker-tank-a9-fsm/` (beat sheet, script, prompts, evidence/coverage, QC). The MP4 and any MP3/WAV stay out of Git.
- Read for facts: `teach/TUTORIAL.md`, `teach/DEBUGGING.md`, `CHANGE-BRIEF.md` (R1–R6), `FRICTIONAL.md`, `scripts/ai/enemy_fsm.gd`, `logs/`. Every claim in the film must come from these files or the two sources below. Add nothing else.

## Voice and identity (graded)

- Local Kokoro voice; no paid TTS, no paid media generation, no upload.
- The narrator speaks as me, Yunqi Zhang, a CSYE 7270 student, in the first person.
- Never use the instructor's name, persona, channel or credit line: no "Bear", no "in for Bear", no "@NikBearBrown", no component that hardcodes them. If a required component hardcodes them, use a neutral equivalent and note it in the build log.
- Structure required by the course: Walker opening/summary, then Explain → Show → Try, then Verdict → Your Turn → regular outro.

## Length and format

- One landscape film, 7–10 minutes (hard limit 15). Explain short (~1.5 min), Show longest (~4–5 min), Try the rest (~2 min), close ~1 min.
- Native 4K landscape per the skill, its QC gates, then watch the final export yourself (the skill's check). Before rendering, check for leftover ffmpeg processes (an orphan once held 8 GB) and run the final render in the foreground. If a 4K render is killed for memory twice, render 1080p, and record that in the build log.

## Labels (graded honesty)

- Every gameplay capture is labelled with its revision and "scripted input" if input was scripted.
- Held frames, reconstructed editor views and rendered terminal logs are labelled as such. Never present a reconstruction as a screenshot, and never show a headless log as if it were the visible game.
- Drawn Explain pictures are labelled as drawings.

## Beats

### Opening (Walker opening/summary)
1. Who I am; this film teaches one game-AI technique, a finite state machine for the enemy tanks in walker-TANK, and shows a learner how to build it.

### Explain (show-tell drawings OK)
2. The concept: an enemy tank is always in exactly one of four states — PATROL, CHASE, ATTACK, TAKE_COVER — chosen from a priority table on a fixed decision tick. Perception → decision → clock.
3. Why games use FSMs, with sources on screen:
   - F.E.A.R. (Monolith, 2005): Jeff Orkin, "Three States and a Plan: The A.I. of F.E.A.R.", GDC 2006 — its characters' FSM has only three states (Goto, Animate, UseSmartObject) and A* plans actions and paths. Source: https://alumni.media.mit.edu/~jorkin/gdc2006_orkin_jeff_fear.pdf
   - Pac-Man (Namco, 1980): the ghosts are always in one of three modes (chase, scatter, frightened), and chase/scatter switch on a fixed timer. Source: Jamey Pittman, "The Pac-Man Dossier", https://pacman.holenet.info
   Say nothing else about how any commercial game works.
4. My learner (from CHANGE-BRIEF §2) and the four learning objectives (§3, LO1–LO4).

### Show (real captured play — the longest segment)
5. Before: the old enemy wandered at random and aimed through walls (capture from tag `a8`, labelled `a8`).
6. Scenario 1, `scenes/main.tscn`, debug view on (F3): a tank notices YunqiZ (PATROL → CHASE), closes in, stops in ATTACK and fires; YunqiZ hides behind a wall and the line turns red; 2 s later the tank returns to PATROL.
7. Scenario 2, `scenes/ai_cover_yard.tscn`, F3 on: the tank is hit twice, enters TAKE_COVER, drives to the far side of the nearest wall (the cross); the wall is shot to rubble and it picks the next wall.
8. The bug my own playtest found (R5/R11): before the fix, a chasing tank stuck against a wall end (capture from commit `c1606ca`, labelled); after the fix, it detours round the end (capture from HEAD). Show the R11 test failing before (`logs/r11_before_fix_60fps.log`, labelled as a log) and passing after.
9. Key lines of `scripts/ai/enemy_fsm.gd`, each followed by the behaviour it produces: the priority table in `_decide()`; the hysteresis lines (300/340, 420/480) then a tank parked at 305 px staying in ATTACK; the decision clock loop (`acc -= DECISION_TICK`); the cover point line `cp + (cp - tp).normalized() * COVER_OFFSET`; the blocked check and detour.
10. Measured cost: 0.0143 ms per enemy per physics tick at 12 enemies, worst case, i7-12700H (three runs: 0.0143 / 0.0145 / 0.0143), budget 0.05 ms (`logs/cost_ai_run*.log`).

### Try
11. Open `teach/starter`. Run E1's check: it fails with "can_see returned false for YunqiZ in the open at 200 px — check the distance test and return true when the first thing the ray hits is YunqiZ." (real terminal capture, or the real log rendered and labelled).
12. Write the fix in `teach/starter/scripts/enemy_teach.gd` (distance check, ray, compare `hit.collider` with the target), rerun: `RESULT: PASS`.
13. The Challenge the viewer can attempt from the repository: `teach/solution/scenes/challenge_clock.tscn` runs physics at 45 Hz; compare `acc -= 0.1` with `acc = 0` and explain the difference (tutorial §10). Show the command and the terminal line "17 decisions, mean interval 0.1000 s".

### Close (Verdict → Your Turn → outro)
14. What the checks prove and what they don't: 12 AI tests, the 21 earlier runs unchanged, 9 of 9 deliberate mutations caught, every exercise check failing on the starter and passing on the solution. They prove the code meets the checks; they do not prove a learner understood, and no headless run shows whether the AI looks right — that was my playtest with F3.
15. The tryout: there was none. Every claim about how well the teaching works is a prediction. What I did observe: my E1 prediction (a ray hitting its own tank) was wrong in Godot 4.7.2, and my fresh-clone walkthrough found four gaps in the tutorial, which I fixed.
16. One next step: a real learner tryout, then the title and win/lose screens from my Assignment 8 pitch.
17. Contributions: I wrote the brief, the learning objectives and exercise plan, the tutorial prose (in Chinese, translated by Claude chat), found the stuck-tank bug in play, and checked every result; Claude Code wrote the FSM, the tests, the teaching projects and this film; Claude chat drafted prompts, revisions, the debugging guide and translations.
18. The revision shown, on screen.

## Finish

Report: the MP4 path, length, resolution, SHA-256, every gate result, every label used, anything you could not do and why. Do not commit or push anything to the game repo.

## Unattended run

I am not watching this run and cannot answer questions. Never stop to ask: take the most reasonable reading of this file, do it, and record every such decision, and its reason, in the film's BUILD-LOG. If a render is killed, check memory and leftover ffmpeg, and retry as the Length and format section says. Never edit, delete, commit or push anything in D:/CSYE7270/assignment2/walker-TANK except creating youtube/walker-tank-a9-fsm/; capture only from git archive copies. If something is impossible, do everything else, and say exactly what is missing in the final report.
