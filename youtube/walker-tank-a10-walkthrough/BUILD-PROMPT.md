# A10 film 1 prompt — walker-TANK: what the finished game does (godot-walkthrough + walker)

Make my CSYE 7270 Assignment 10 film 1. It is graded; every rule below maps to a rubric line. Read this whole file first, then read the installed skill you will use, `skills/make/godot-waikthrough/SKILL.md` (the godot-walkthrough workflow; the folder name has that spelling), and its **walker** modifier, and follow them. If the skill or the walker modifier is missing, stop and tell me which.

## Paths

- Game repo (read only): `D:/CSYE7270/assignment2/walker-TANK`. **Game-source revision to show: `8780c5d`** (`git rev-parse --short HEAD` should print it; if it does not, use what it prints and record that in the build log). Say it on screen and in the outro.
- Godot console exe: `D:/CSYE7270/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe`. Godot 4.7.2, Forward+.
- Capture only from scratch copies made with `git archive 8780c5d`, as in the A9 film. Never change the game repo.
- **Saves during capture:** every Godot run you make must have `APPDATA` set to `D:/CSYE7270/assignment2/film-appdata` (create it, start it empty), so the game's `user://save.json` goes there and never into my real `%APPDATA%`. This is how my own tests isolate the save (`scripts/with-scratch.sh`).
- Film records go in `D:/CSYE7270/assignment2/walker-TANK/youtube/walker-tank-a10-walkthrough/` (beat sheet, script, prompts, evidence/coverage, QC, build log). The MP4 and any MP3/WAV stay out of Git.
- Read for facts: `README.md` (the Assignment 10 section), `GDD.md`, `TEST-REPORT.md`, `PERFORMANCE.md`, `CHANGE-BRIEF.md` (revisions R1–R6), `FRICTIONAL.md` (the Assignment 10 section), `HANDOFF.md` (top), `evidence/a10/` (my screenshots in `human-check/` and `export/`). Every claim in the film must come from these files or from what you capture. Add nothing else.

## Voice and identity (graded)

- Local Kokoro voice (AI narration is allowed); no paid TTS, no paid media generation, no upload.
- The narrator speaks as me, Yunqi Zhang, a CSYE 7270 student, in the first person, and discusses what I did.
- Never use the instructor's name, persona, channel or credit line: no "Bear", no "in for Bear", no "@NikBearBrown", no component that hardcodes them. If a required component hardcodes them, use a neutral equivalent and note it in the build log.
- Structure required by the course: Walker opening/summary, the walkthrough, then Verdict → Your Turn → regular outro.

## Length and format

- One landscape film. No minimum runtime; aim for 5–8 minutes, hard limit 12.
- Native 4K landscape per the skill, with its QC gates; then watch the final export yourself (the skill's check). Before rendering, check for leftover ffmpeg processes (an orphan once held 8 GB) and run the final render in the foreground. If a 4K render is killed for memory twice, render 1080p and record that in the build log.

## Labels (graded honesty)

- Every gameplay capture is labelled with the revision `8780c5d` and, if its input was scripted, **"scripted input — not a playtest"**.
- My own screenshots from `evidence/a10/human-check/` and `evidence/a10/export/` are labelled "my playtest screenshot, <date>" and are the only footage that may be called a playtest.
- Held frames, reconstructed views and rendered logs or files are labelled as such. Never present a reconstruction as a screenshot, and never show a headless log as if it were the visible game.

## Beats (real play from launch)

### Opening (Walker opening/summary)
1. Who I am; this is my final project, walker-TANK, a top-down tank game in Godot 4.7.2 that I built across the semester; this film shows what the finished game does, at revision `8780c5d`.

### The walkthrough
2. **Launch.** Start the game with an empty `film-appdata`: the start menu says "Best: none yet"; keyboard focus moves between Start and Quit with Up/Down; Enter starts.
3. **The core loop.** Drive YunqiZ with WASD, aim with the mouse and with Q / E (added in A10 so the game can be played with the keyboard only), fire with Space; brick cover cracks after 2 hits and breaks after 4; the enemy counter goes down.
4. **The earlier layers in context**, each shown as it happens in play and labelled briefly on screen: the A2 sprites and sound, the A5 hit-flash shader and brick materials, the A6 cover-hit burst and damage smoke, the A7 tank animation and recoil. One line of narration each; do not re-explain them.
5. **The game-AI technique doing its job (A9):** with the debug view on (F3), a tank notices YunqiZ (PATROL → CHASE), stops in ATTACK and fires; YunqiZ hides behind a wall and, after about 2 s, the tank goes back to PATROL; a damaged tank takes cover behind the far side of a wall. Say that this is the finite state machine from Assignment 9, now running in the finished game with the menus, pause and respawn around it.
6. **A failure and recovery:** YunqiZ is destroyed; "YunqiZ destroyed - respawning" appears; pause at once: only PAUSED and the pause menu show and he does not respawn while paused; Resume; he respawns about 2 s later. Say this was a bug I found by playing (he used to respawn under pause, and the message once overlapped PAUSED) and that it is fixed and tested (`TEST-REPORT.md`, sections 3 and 5). You may show my screenshot `07-pause-no-respawn-message-overlap.png` labelled as "before the fix, my playtest screenshot".
7. **Completion:** destroy the last enemy: VICTORY shows "Time: … s", "Best: … s" and NEW BEST!; Play again has keyboard focus.
8. **The persisted data surviving a restart:** choose Main menu, then Quit; start the game again as a new process with the same `film-appdata`: the menu shows "Best: … s". Show `film-appdata/Godot/app_userdata/walker-TANK/save.json` rendered and labelled as a file (`{"version":1,"best_time_s":…}`). One sentence on the rules: the version is read first, the whole file is checked before anything changes, and a newer file is never overwritten.
9. **The exported build (short):** my screenshot `evidence/a10/export/08-exported-menu-best.png`, labelled, and one sentence: the Windows release build runs on my own machine (export-ready there), not tested on a second machine. Film 2 explains the export evidence.

### Close (Verdict → Your Turn → outro)
10. **Verdict:** what this film shows (the game at `8780c5d` doing these things, with scripted input labelled) and what it does not: scripted captures are not playtests; passing my checks shows the build reproduces and its rules hold for the cases tested, not that the game is fun, that the export runs on a machine I did not use, or that a screen reader can use it. My real playtests (seven, with screenshots) are in `FRICTIONAL.md` and `TEST-REPORT.md` section 9.
11. **Your Turn:** clone the repository, run `bash scripts/run-a10-checks.sh` (last line "OVERALL: CLEAN"), then play from the start menu and try to beat my best, 46.32 s.
12. **Contributions:** I set the requirements, made the decisions, played the game and checked every result; Claude Code wrote the code, the tests and this film; Claude chat drafted the prompts and documents.
13. The revision shown, `8780c5d`, on screen; regular outro.

## Finish

Report: the MP4 path, filename, length, resolution, SHA-256, every gate result, every label used, anything you could not do and why. Do not commit or push anything to the game repo.

## Unattended run

I am not watching this run and cannot answer questions. Never stop to ask: take the most reasonable reading of this file, do it, and record every such decision, and its reason, in the film's BUILD-LOG. If a render is killed, check memory and leftover ffmpeg, and retry as the Length and format section says. Never edit, delete, commit or push anything in `D:/CSYE7270/assignment2/walker-TANK` except creating `youtube/walker-tank-a10-walkthrough/`; capture only from git archive copies, always with `APPDATA` pointing at `film-appdata`. Do not edit the toolkit; if a toolkit change seems necessary, do everything else and describe the change in the final report. If something is impossible, do everything else, and say exactly what is missing in the final report.
