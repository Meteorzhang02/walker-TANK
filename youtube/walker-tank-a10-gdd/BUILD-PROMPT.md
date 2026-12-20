# A10 film 2 prompt — walker-TANK: why it is specified that way (godot-gdd + walker)

Make my CSYE 7270 Assignment 10 film 2. It is graded; every rule below maps to a rubric line. Read this whole file first, then read the installed skill you will use, `skills/make/godot-gdd/SKILL.md`, and its **walker** modifier, and follow them. If the skill or the walker modifier is missing, stop and tell me which.

## Paths

- Game repo (read only): `D:/CSYE7270/assignment2/walker-TANK`. **Game-source revision to show: `8780c5d`**, the same as film 1. Later commits add only film records and documents; say `8780c5d` on screen and in the outro.
- Godot console exe: `D:/CSYE7270/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe`. Godot 4.7.2, Forward+.
- Capture only from scratch copies made with `git archive 8780c5d`. Every Godot run you make has `APPDATA` set to `D:/CSYE7270/assignment2/film-appdata`, never my real `%APPDATA%`.
- You may reuse clips from film 1 in `D:/CSYE7270/assignment2/walker-TANK/youtube/walker-tank-a10-walkthrough/` (same revision), labelled as in film 1.
- Film records go in `D:/CSYE7270/assignment2/walker-TANK/youtube/walker-tank-a10-gdd/`. The MP4 and any MP3/WAV stay out of Git.
- Read for facts: `GDD.md`, `PITCH-LEDGER.md`, `CHANGE-BRIEF.md` (section 3 and revisions R1–R6), `TEST-REPORT.md`, `PERFORMANCE.md`, `FRICTIONAL.md` (the Assignment 10 section, especially "The five Supervisory Capacities (A10)"), `SOURCES.md` (the A10 labor-separation disclosure), `README.md`, `evidence/a10/` (export logs, pack listings, SHA-256, `EDITOR-VS-EXPORT.md`, screenshots, the audit and clean-clone records). Every claim must come from these files or from what you capture. Add nothing else.

## Voice and identity (graded)

- Local Kokoro voice, the same voice as film 1; no paid TTS, no paid media generation, no upload.
- The narrator speaks as me, Yunqi Zhang, in the first person, and discusses what I did.
- Never use the instructor's name, persona, channel or credit line ("Bear", "in for Bear", "@NikBearBrown", or a component that hardcodes them). Use a neutral equivalent and note it in the build log if needed.
- Structure: Walker opening/summary, the GDD defence, then Verdict (with the five capacities) → Your Turn → regular outro.

## Length and format

- One landscape film. No minimum runtime; aim for 6–9 minutes, hard limit 12.
- Native 4K landscape per the skill and its QC gates; watch the final export yourself. Check for leftover ffmpeg before rendering and render in the foreground. If a 4K render is killed for memory twice, render 1080p and record it.

## Labels (graded honesty)

- Gameplay captures: revision `8780c5d`, and "scripted input — not a playtest" where input was scripted. My screenshots: "my playtest screenshot, <date>".
- Documents, logs and tables shown on screen are labelled as rendered files with their path. Reconstructed views and held frames are labelled.
- Keep the four GDD labels visibly apart on screen (for example a colour or tag per label: tested, implemented, proposed, human decision pending), and never call an implemented feature tested.

## Beats

### Opening (Walker opening/summary)
1. Who I am; film 1 showed what walker-TANK does; this film defends why it is specified that way, at revision `8780c5d`.

### The GDD with game evidence (`GDD.md`)
2. The four labels and what each means; the count: 36 tested, 22 implemented, 27 proposed, 0 human decision pending, and why none is pending (every open question was decided and recorded; the things I chose not to fix are Known limitations).
3. **Tested** examples, each with its game evidence and the test file named: cover breaking after 4 hits (`test_ai_r2_wall.gd`), pause freezing the enemies (`test_pause.gd`), the best time saved (`test_save_store.gd`), keyboard aim (`test_keyboard_aim.gd`).
4. **Implemented, not tested**, said plainly: the 0.8 s reload, the cracked cover stage, the 0.3 s double-hit rule, camera shake; they are in the code and in play, but no test reads them.
5. **Proposed**: the other four levels, the scout, heavy tank and boss, pickups, lives, stars. Most of my A4 GDD is proposed; one level is built.
6. Where the build differs from my A4 design: cover makes the AI move when it breaks, not when it cracks; E now aims instead of using a pickup; the save holds the best time, not unlocked levels.

### The pitch ledger (`PITCH-LEDGER.md`)
7. My five Assignment 8 "will exist" items, what I predicted on 16 Dec, and what happened: title and win/lose screens **changed** (no lose screen, because YunqiZ respawns: a design decision); one level **delivered**; Windows export **changed** (my machine only, no second machine); one-command test runner **delivered** (proved in a fresh clone); editor-vs-export log **delivered**.

### The technique as it now works
8. The A9 finite state machine (PATROL, CHASE, ATTACK, TAKE_COVER on a 0.1 s decision clock) inside the finished game: the start menu, pause freezing it (LOSE_TIME does not run while paused), and the respawn fixes. Show it in play (film-1 clips are fine).
9. The respawn audit: the numbers before and after (respawned on paused tick 118–120 → never under pause, back after exactly 2.0 s of game time; the message over VICTORY 300 of 300 ticks → 0), and that each regression test failed before its fix. Spawn camping and the sprite overlap were measured and **not fixed**, by my decision.

### The save rules (`CHANGE-BRIEF.md` section 3)
10. What is saved and where; the load table (missing, corrupt, newer, bad field, valid); version read first; whole-file validation before any change; temp file, then rename; failures warn and the game keeps playing.
11. Test isolation: `with-scratch.sh` moves `user://` (verified on Windows: the two paths in `evidence/a10/appdata-backstop.txt`); the isolation test run against my real folder; `check-real-save.sh`: REAL SAVE FOLDER UNCHANGED.

### The export state and its evidence
12. Without templates: `--export-pack` exit 0, `--export-release` exit 1 naming the missing templates (the editor screenshot and the log). The first pack listing shipped 8 development scenes; I excluded them (147 → 121 files, 5 scenes).
13. With the Windows templates: release export exit 0, SHA-256 of the .exe and .pck (`07-build-sha256.txt`); I played the build (no "(DEBUG)", every layer worked, it wrote a new best, 46.32 s); `EDITOR-VS-EXPORT.md`. **Claim: export-ready on my machine only.**
14. Price, one line: the AI costs 0.0161–0.0165 ms per enemy per tick (budget 0.05 ms); an A9 control run on the same day showed most of the change since A9 was the machine.

### Close (Verdict → Your Turn → outro)
15. **Verdict, the five Supervisory Capacities**, one moment each, with its commit on screen (from `FRICTIONAL.md`):
    - **PA, Plausibility Auditing:** `test_pause.gd` passed 33/33, yet YunqiZ respawned while paused when I played (`bf5d186` → `f771145` → `4d57de2`).
    - **PF, Problem Formulation:** the save rules and load table written before any save code; the version-2-with-a-bad-field test I added to run 1's plan (`3b4833b`, `1d29490`).
    - **TO, Tool Orchestration:** persistence → menus → keyboard → respawn → export; headless runs with one batch command, the scratch wrapper and stop conditions; the stop that caught my own arrow-key design (`3ad7d7a`, `8c4b097`).
    - **IJ, Interpretive Judgment:** spawn camping judged acceptable, 180°/s turret speed judged right, no lose screen; no check could decide these (`4d57de2`, `490370e`, `2824fd7`).
    - **EI, Executive Integration:** one round in the release build ran through every layer the game uses (A2 sprites and sound, A5 hit flash, A6 particles, A7 animation, A9 AI, A10 menus and save); reading the pack listing, I decided which coursework scenes ship, so the A3 asset room and the A5 brick materials, which live only in 3D development scenes, do not (`d605695`, `67162a9`). Say plainly that the A5 brick materials are not in the 2D game: I first wrote that they were, and corrected it after film 1's fact check.
   Then what the evidence does not show: that the game is fun, that the export runs on another machine, or that a screen reader can use it.
16. **Your Turn:** open `GDD.md` and pick one "implemented" row; write the test that would make it "tested".
17. **Contributions:** stage reached, Export; Claude Code wrote the code, tests and both films; Claude chat drafted the brief revisions, prompts and documents; I made the decisions, played, checked and accepted every result (the disclosure in `SOURCES.md`).
18. The revision shown, `8780c5d`, on screen; regular outro.

## Finish

Report: the MP4 path, filename, length, resolution, SHA-256, every gate result, every label used, anything you could not do and why. Do not commit or push anything to the game repo.

## Unattended run

I am not watching this run and cannot answer questions. Never stop to ask: take the most reasonable reading of this file, do it, and record every such decision, and its reason, in the film's BUILD-LOG. If a render is killed, check memory and leftover ffmpeg, and retry as the Length and format section says. Never edit, delete, commit or push anything in `D:/CSYE7270/assignment2/walker-TANK` except creating `youtube/walker-tank-a10-gdd/`; capture only from git archive copies with `APPDATA` pointing at `film-appdata`. Do not edit the toolkit; if a toolkit change seems necessary, do everything else and describe it in the final report. If something is impossible, do everything else, and say exactly what is missing in the final report.
