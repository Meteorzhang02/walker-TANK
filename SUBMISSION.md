# SUBMISSION — Assignment 10

Assignment: Assignment 10 - Final Project: From Brief to Export

Student: Yunqi Zhang

Project name: walker-TANK

GitHub repository URL: https://github.com/Meteorzhang02/walker-TANK

Tag a10 commit SHA: in the Canvas note (a commit cannot contain its own SHA). The tag `a10` points at it.

Game-source revision shown in both films: `8780c5d`. Every later commit changes only documents, prompts, film records and evidence; checked with `git diff --stat 8780c5d a10 -- scripts scenes tests effects assets project.godot export_presets.cfg` (empty).

Godot version, renderer, and operating system: Godot 4.7.2 stable (official), Forward+, Windows 11 (i7-12700H, RTX 3060 Laptop GPU).

Renderer changed for export (yes/no; if yes, from what): no.

Game-AI or systems element (from Assignment 9, or changed and why), in one sentence: the Assignment 9 enemy-tank finite state machine (PATROL, CHASE, ATTACK, TAKE_COVER on a 0.1 s decision clock), unchanged, now running in the finished game under the start menu, a pause that freezes it, and respawn rules fixed after playtests.

Persisted data and save rules (one line): the best round time in `user://save.json` (`{"version": 1, "best_time_s": …}`); version read first, the whole file validated before any change, a newer file never overwritten, temp file then rename, any failure warns and the game keeps playing; tests never touch the real save (verified on Windows).

State claimed (source-ready or export-ready) and its evidence: export-ready on my own machine only. Release export exit 0 with the Windows x86_64 templates, played by me (no "(DEBUG)", every layer the game uses worked, a new best saved); without templates the export failed as expected and the pack still built. Evidence: `evidence/a10/export/` (logs, pack listings, SHA-256, `EDITOR-VS-EXPORT.md`, screenshots). Not run on a second machine.

Export target; templates installed (yes/no): Windows Desktop (x86_64); yes, the Windows x86_64 templates only.

Export package filename and SHA-256 (if built): `walker-TANK-a10-windows.zip`, SHA-256 `8b36802c0fdbcfbdc428000c286193d689f09a727a841fd5130d6b891bf53869`, https://drive.google.com/file/d/1inub60zXjSI09xP5b3FDxlZFWj1sUnqO/view?usp=sharing (contains `walker-TANK.exe` `4a9eaded8955ef789ab02651ed9d2dde80328fbb342bd2a6db4db33e86305668` and `walker-TANK.pck` `c72e2b02ecde5af43267f713573f27380ac9deee0db425f7ce5ffc463a63ed19`).

Pitch ledger (delivered / changed / dropped counts): 3 delivered, 2 changed, 0 dropped (the lose screen inside item 1 was dropped; `PITCH-LEDGER.md`).

License for my contributions: MIT for the code (`LICENSE`); `teach/` is MIT (`teach/LICENSE`); generated art and audio and third-party textures keep their own terms (`SOURCES.md`, `effects/textures/CREDITS.md`).

Walkthrough film URL, filename, SHA-256: https://drive.google.com/file/d/1WclQCyBYfazZWkW41P3d-i6AYHxl3uJw/view?usp=sharing · `walker-tank-a10-walkthrough.mp4` (4:34, 3840×2160) · `a1f1764faa164e9ae49ae2e3e8bc2640f8756edd259c02c51d02d02d794b43e2`

GDD film URL, filename, SHA-256: not made. On 19 Dec my account lost Claude Code access (403 on both Northeastern organizations), and the Brutalist workflow runs through Claude Code. I emailed Professor Brown before the deadline. The prompt is ready (`prompts/a10/film-2-gdd-prompt.md`); its content (the GDD with status labels, the pitch ledger, the export evidence and the five capacities) is in `GDD.md`, `PITCH-LEDGER.md`, `evidence/a10/export/` and `FRICTIONAL.md`.

Summary of my work: I wrote the change brief and save rules before any agent run, then directed six Claude Code runs (persistence, menus, keyboard aim, respawn audit and fixes) and checked each one myself: the full check batch, the isolation test against my real save, the diffs. Seven playtests found what the tests could not (no keyboard aim, respawning while paused, messages over VICTORY and PAUSED), and each fix has a test that failed first. I made the export preset, read the pack listing and removed eight development scenes, exported and played the release build, ran an A9 control to separate the machine from my code in the AI cost, did a clean-clone rehearsal and fixed the line endings it exposed, and labelled the GDD honestly. Claude Code wrote the code, tests and film 1; Claude chat drafted prompts, helper scripts and documents (`SOURCES.md`).

Known limitations: film 2 not made (Claude Code access); spawn camping at the spawn point and enemy sprite overlap measured but not fixed; no lose state (endless respawn, by design); the accept guard is unproven; one level and one enemy type, most of the GDD proposed; untested: the UNREADABLE save case, a failed rename, Quit, the R key, the 0.8 s reload, the cracked cover stage, 60 FPS at 1920×1080, a second machine (`TEST-REPORT.md` section 11).
