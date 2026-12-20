# SOURCES — walker-TANK

## Assignment 10 — final project, from brief to export

**Starting point:** my own walker-TANK game at tag `a9` (`6542362`).

### Sources

- The course: the Assignment 10 brief and Module 15 on persistence (read the version first, never overwrite a newer file, write a temp file and rename it, keep tests away from the real save). The save rules in `CHANGE-BRIEF.md` section 3 follow them.
- Godot 4.7.2 class reference for the APIs the code uses: `FileAccess`, `DirAccess.rename_absolute`, `JSON`, `OS.get_user_data_dir`, `SceneTree.paused` and `process_mode`, `Control.grab_focus` and `accessibility_name`, `Input.parse_input_event`. The agents were told to use the 4.7.2 API and to say when unsure; `accessibility_name` was confirmed at run time by `ClassDB.class_has_property`.
- Godot's export documentation and the 4.7.2 export template manager (templates from the official releases mirror).
- Git's `gitattributes` (`text eol=lf`) for the line-ending fix found by the clean-clone rehearsal.
- No claim about how any commercial game works is made in A10's documents.

### Assets

- No new art, audio or third-party assets. The screenshots in `evidence/a10/` are captures of my own game. The A4 GDD (`design/gdd/walker-TANK_GDD.docx`) is my own document.

### Tools

- Godot 4.7.2 stable (official), Forward+, and its Windows x86_64 export templates.
- Claude Code (Anthropic), through my Northeastern access: run 1 interactive (I approved its plan), runs 2, 2b (two attempts), 3 and 3b headless with `claude -p`, a fixed tool list and stop conditions. Every prompt and transcript is in `prompts/a10/`.
- Claude chat (Anthropic), for planning, prompts, helper scripts, drafts and translation.
- Python (`zipfile`) to list the exported pack; Git and GitHub.
- Brutalist toolkit (course-provided) for the two films, `walker` modifier.

### What AI contributed

- **Claude Code:** `scripts/save_store.gd`; the save, round timer, pause menu, VICTORY buttons, accept guard and respawn changes in `scripts/main.gd`; `scenes/menu.tscn` and `scripts/menu.gd`; keyboard aim in `scripts/player.gd`; every A10 test (`test_save_store`, `test_save_isolation`, `test_menu`, `test_pause`, `test_victory_keys`, `test_keyboard_aim`, `test_accept_guard`, `test_respawn_rules`, `test_respawn_message`) and `tests/audit_respawn.gd`; `HANDOFF.md`. It also reported findings I used: the respawn timer kept counting under pause, Restart does not keep the enemy seed, the accept-guard test passed without the guard, 17 missing `.uid` files, and that my first keyboard design clashed with the arrow keys (it stopped instead of guessing).
- **Claude chat:** the first draft of `CHANGE-BRIEF.md` and revisions R1–R6 from my decisions and results; every prompt; `scripts/with-scratch.sh`, `import-game.sh`, `check-real-save.sh`, `run-a10-checks.sh`, `tests/print_user_dir.gd`; the drafts of `GDD.md` (from my A4 GDD), `TEST-REPORT.md`, `PERFORMANCE.md`, `PITCH-LEDGER.md`, `evidence/a10/export/EDITOR-VS-EXPORT.md`, the README section, this file and my FRICTIONAL entries; the English translation of my Chinese.

### What I personally did

- Chose what to save (the best round time), the export target (Windows Desktop, Forward+, no renderer switch) and to keep endless respawn instead of adding lives.
- Read run 1's plan and changed it (test mode by two signals; a newer-version case with a bad field to prove version is read first). Chose to run later agents headless with stop conditions, and checked every run myself before committing: the full check batch, the isolation test against my real save folder, the diffs.
- Played the game in a window seven times. Playing found what no test could: no keyboard aim, YunqiZ respawning while paused, the respawn message over VICTORY and over PAUSED. Chose Q / E after the agent stopped on my arrow-key design; kept 180°/s because it felt right.
- Decided not to fix spawn camping or the sprite overlap, and to keep the accept guard while saying it is unproven.
- Made the export preset in the editor; exported without templates and kept the errors; read the pack listing and excluded eight development scenes; installed only the Windows templates; exported, played the build and recorded its SHA-256.
- Ran an A9 control on the same day to separate the machine from my code in the AI cost.
- Did the clean-clone rehearsal from GitHub and fixed the `.import` line endings with `.gitattributes`.

### Collaborators

- None.

### LABOR SEPARATION DISCLOSURE (A10)

- **Stage reached:** Export. Game brief (`CHANGE-BRIEF.md`) → Build (runs 1–3b) → Playtest (seven times in a window) → Inspect (every diff, the isolation check against my real save, the pack listing) → Revise (runs 2b, 3, 3b came from playtests) → Export (release build played on my own machine; not on a second machine).
- **AI did:** Claude Code wrote all of A10's GDScript, scenes and tests and `HANDOFF.md`, and built both films with the Brutalist toolkit (capture, beat sheet, narration script, local Kokoro voice, render, QC). Claude chat drafted the brief and its revisions, every prompt, the helper scripts and the documents. Details under "What AI contributed".
- **Human did:** the intent and every decision (what to save, export target, respawn instead of lives, Q / E, what not to fix, what ships); reviewing run 1's plan; the stop-condition setup for later runs; seven playtests; every gate before a commit; the export preset, exports and the pack review; the clean-clone rehearsal. Details under "What I personally did".
- **Supervisory capacities exercised:** all five, PA, PF, TO, IJ and EI. Each with its moment and commits in `FRICTIONAL.md`, "The five Supervisory Capacities (A10)":
  - **PA:** with `test_pause.gd` 33/33, I paused right after YunqiZ died and he respawned under PAUSED (`f771145`); the audit measured it, the fix followed (`4d57de2`).
  - **PF:** the save rules and a five-case load table were written before any save code (`3b4833b`); I added the version-2-with-a-bad-field test to run 1's plan (`1d29490`).
  - **TO:** persistence → menus → keyboard → respawn → export; headless runs with one batch command, the scratch wrapper and stop conditions; the stop caught my arrow-key design (`8c4b097`).
  - **IJ:** judged spawn camping acceptable and 180°/s turret speed right, which no check can decide (`4d57de2`, `490370e`).
  - **EI:** played every layer the game uses in the release build and decided which coursework scenes ship (`d605695`, `67162a9`).
- **Share of code:** all A10 GDScript and helper scripts were written by AI (Claude Code and Claude chat); code I typed by hand in A10 is about 0 %. My part is the specification, the decisions, the playtests and the checks.
- **Style guide:** GDScript follows the official Godot GDScript style guide, as the agent wrote it; not checked with a linter.

## Assignment 9 — enemy-tank state machine and teaching package

**Starting point:** my own walker-TANK game at tag `a8` (`13f70c2`).

### Sources cited about commercial games (film, Explain)

- Jeff Orkin, "Three States and a Plan: The A.I. of F.E.A.R.", Game Developers Conference 2006. GDC Vault: https://gdcvault.com/play/1013394/Three-States-and-a-Plan ; paper mirror: https://pages.cs.wisc.edu/~dyer/cs540/handouts/gdc2006_orkin_jeff_fear.pdf (the original alumni.media.mit.edu address now returns 404; the film's agent checked the quotes through the Internet Archive).
- Jamey Pittman, "The Pac-Man Dossier", https://pacman.holenet.info — the ghosts' chase / scatter / frightened modes and the chase/scatter timer.
- Nothing else in the film or tutorial claims how a commercial game works.

### Assets

- `teach/starter/` and `teach/solution/` use greybox shapes drawn in code only; no game art, no third-party assets. `teach/` is MIT-licensed (`teach/LICENSE`).
- The film uses captures of my own game and drawings made by the toolkit, labelled "drawing · no art from the game" for the F.E.A.R. and Pac-Man pictures.

### Tools

- Godot 4.7.2 stable (official), Forward+.
- Claude Code (Anthropic), through my Northeastern access, run with `claude -p` and listed tools; every prompt and result is in `prompts/a9/`.
- Claude chat (Anthropic), for planning, prompts, translation and drafts.
- Brutalist toolkit (course-provided): `godot-walkthrough` workflow with the `walker` modifier; local Kokoro voice. No paid service.

### What AI contributed

- **Claude Code:** the FSM (`scripts/ai/enemy_fsm.gd`), the `enemy.gd` / `main.gd` changes, the debug view, the yard scene, every test and the cost script, the teaching projects and their checks, and the film (sessions 1–13 and the film runs; each session's prompt, result and denials are in `prompts/a9/`).
- **Claude chat:** the first draft of the brief's implementation specification, revisions R1–R6 from my decisions and the agents' findings, every prompt, `scripts/run-baseline.sh`, `scripts/mutate_ai.sh`, `scripts/import-teach.sh`, the drafts of `teach/DEBUGGING.md`, `teach/REPORT.md`, `TEST-REPORT.md`, this file and the README section, and the English translation of my Chinese.

### What I personally did

- Chose the technique and the learner; decided the exercise designs and the E1 redesign (R6, from options Claude chat proposed).
- Wrote the learner, objectives, exercise plan and predicted challenges, and the tutorial's prose, in Chinese. **Disclosure:** the first draft of the brief's learner, objectives, exercise plan and predicted challenges came from another AI assistant working from Claude chat's hints; I revised it in Chinese (including the E2 hysteresis design) and Claude chat translated it. The tutorial prose I wrote in Chinese from a fact sheet Claude chat compiled; Claude chat translated it and inserted the commands, diagrams, the code comment and the log excerpt.
- **Edits adopted from Claude chat for the tutorial:** the English translation; the `export GODOT` command, the editor-opening step, the file table and the `"$GODOT"` Challenge command after my walkthrough (wording mine, translated); the terminal-output example for the Challenge.
- Ran every check myself after each agent session (baseline, AI tests, exercise checks, cost repeats, mutation script) and recorded the results.
- Played both scenarios with F3; found the stuck-tank bug (R5/R11) and rechecked it after the fix.
- Followed the tutorial from a fresh clone, found the five problems, and re-walked the Challenge.
- Caught and recorded the agents' mistakes and denials (`FRICTIONAL.md`), including a claimed command run that was denied.
- Watched the final film.

### Collaborators

None. No tryout took place.

## Assignment 6 — particle effects

**Starting point:** my own walker-TANK at tag a5 (`b4fe9d8`).

**Textures:** `effects/textures/chip_6.png` and `soft_dot_32.png`, drawn by code: `tools/make_particle_textures.gd`, written by Claude Code (session 2a) and run by me. Credits are in [effects/textures/CREDITS.md](effects/textures/CREDITS.md). No downloaded, purchased or AI-generated texture is used. The ground and cover the effects play over are my A2 assets (below).

**Generated by Godot, not by AI:** `shaders/particles_generated.gdshader`, from Effect B's ParticleProcessMaterial via *Convert to ShaderMaterial*; saved by me, not used by the game.

**Tools:**
- Godot 4.7.2 stable (`ed1daf0bf`), Forward+;
- Windows 11, Git Bash;
- Python 3.12, for helper scripts;
- Claude Code, with the version and model recorded in each `prompts/a6/session-*.jsonl`.

### What AI contributed

**Claude Code** (prompts and transcripts in `prompts/a6/`):

| Session | Produced |
|---|---|
| 1 | CLAUDE.md revision. It found the null-shell test break and my gravity error. |
| 2a | `tools/make_particle_textures.gd` |
| 2 | `effects/cover_hit_burst.tscn` and `.gd`, `tests/test_cover_hit_burst_config.gd`, `previews/cover_hit_burst_preview.*` |
| 3a–3e | the plan, `spawn_cover_burst()` in `main.gd`, line 40 of `cover.gd`, `tests/test_cover_hit_burst_state.gd` |
| 4a–4c | Effect A strip readings, the R3 proposal and change, the r1 comparison |
| 5 | `effects/damage_smoke.tscn` and `.gd` (`follow()`), `tests/test_damage_smoke_config.gd`, `previews/damage_smoke_preview.*` |
| 6a–6c | the plan, the four `tank.gd` smoke edits, `tests/test_damage_smoke_state.gd` |
| 7a–7c | Effect B strip readings, the R5 proposal and change, the r1 comparison |
| 8, 8b | `tests/cost_particles.gd` (it failed as a price; kept as a record), `previews/price_scene.*` |

**Claude (claude.ai chat):**
- proposed both effects and drafted CHANGE-BRIEF.md and its revisions R1–R5 from my decisions and grep output;
- wrote every helper command I ran, `tests/probe_particle_props.gd`, `prompts/a6/review_claude_md.py`, `tests/price_measure.gd` and the F9 vsync patch to `previews/price_scene.gd`;
- read my uploaded frames as a second reading;
- drafted TUNING.md entries around my verdicts, and TEST-REPORT.md, FRICTIONAL.md, this section and the README section;
- at my request, drafted the LANGUAGE-NOTES A6 section and the TEST-REPORT shader answer from the shader lines I printed.

### What I personally did

- **Specified:** the plan to aim for full marks; approved each Claude Code step after reading its plan or diff.
- **Ran:** every test myself, with exit codes; every capture; the editor conversion; the price runs.
- **Judged:**
  - every strip and every game check, in the words quoted in TUNING.md and TEST-REPORT.md;
  - kept `spread` 60;
  - kept A r1 and declined the chip-size lever;
  - kept B r1 against Claude Code's "prediction failed" reading, after watching it in the game.
- **Rejected:** storing captures outside the repo (used `.gdignore`).

**Collaborators and playtesters:** none besides me.

**Film:** `claude-liam-walker-tank-a6-particles.mp4` on [Google Drive](https://drive.google.com/file/d/17FPpv-BgvUWHX_sF8Ta0uIyBvPPly2C4/view?usp=drive_link) (not in Git), SHA-256 `42e9e907…70d4`.
- Made by **Claude Code in auto mode** (unattended run in `/d/CSYE7270/brutalist.art`, 179 turns; prompt `prompts/a6/film-prompt.txt`, written with Claude chat) with the course-provided **Brutalist** toolkit, `godot-gamedev` skill, walker modifier. Local Kokoro voice `am_onyx`; no paid TTS or media generation. Its tools are named in `youtube/claude-liam-walker-tank-a6-particles/BUILD-LOG.md`.
- **Pictures:**
  - my committed fixture strips;
  - its own Movie Maker captures of the two preview scenes and the price scene. These come from a `git archive` copy of `41a6b8b`, with a 4K window override, a 30 fps setting and a small autoload for scripted key events, all labelled "FIXTURE" or "scripted key events";
  - my own play recording (`/d/CSYE7270/a6-play.mp4`, made with Xbox Game Bar), labelled "MY PLAY RECORDING" in the film.
- **Decisions it recorded:** 3:30 instead of about 3:00; the price scene's "FPS 1" label (offline rendering) covered by a labelled patch.
- **My part:** I wrote the requirements with Claude chat, and watched the final film in full: "视频没有问题" (the video has no problems).

---


## Assignment 5 — hit flash shader and brick surface materials

**Starting point:** my own walker-TANK repository: the Assignment 2 2D game (YunqiZ and three enemy tanks) and the Assignment 3 3D asset room (`scenes/asset_room_3d.tscn`, `cover_wall.glb`). A5 baseline commit: `c4a1f84`. A5 work ends at `3d48047` plus these uncommitted documents.

### Textures

| Field | Value |
|---|---|
| Asset | Red Bricks 04 (`red_bricks_04`), Poly Haven |
| URL | https://polyhaven.com/a/red_bricks_04 |
| Author | Rob Tuytel |
| Licence | CC0 (no credit required; recorded for course provenance) |
| Date checked / downloaded | 2026-10-25 (commit `ed1976a`) |
| Files | `assets/textures/brick/red_bricks_04_diff_1k.png` (colour), `red_bricks_04_rough_1k.png` (roughness data), `red_bricks_04_nor_gl_1k.png` (OpenGL normal map; only in the Step 4 scratch material). 1K PNG, one map at a time |
| Credits file | [assets/textures/brick/ATTRIBUTION.md](assets/textures/brick/ATTRIBUTION.md) |

**Hint-experiment PNG:** `assets/hint/grey_3x1.png` (3×1, greys 64 / 128 / 192). Generated by `tools/make_hint_png.gd` (written by Claude Code, session 3; run by me, [docs/a5/step3-finish-a.txt](docs/a5/step3-finish-a.txt)). Not downloaded.

**Models:** no new models. `cover_wall.glb` is my A3 asset, unchanged. CoverWall2 is a second instance of it.

### Tools

| Tool | Version | Use |
|---|---|---|
| Godot Engine | 4.7.2 stable (official, `ed1daf0bf`), Forward+ | engine, headless tests, windowed captures, Advanced Import Settings, *Convert to ShaderMaterial* |
| Python + PIL (Pillow) | version not recorded (TBD) | flat-pixel search for P1/P2, reading the turret texel; helper scripts written by Claude chat |
| Git for Windows / Git Bash | version not recorded (TBD); GNU `timeout` | `scripts/run-test.sh`, helper scripts, version control |
| Claude Code | 2.1.301 (recorded in each `session-N.jsonl`); model Opus 5.5 | sessions 1–6 below |
| Windows 11 | — | OS |

### AI

**Claude Code** (agent in this repo). Every prompt and transcript is in `docs/a5/sessions/`.

| Session | Prompt / transcript | What it produced |
|---|---|---|
| 1 | [prompt-1.txt](docs/a5/sessions/prompt-1.txt), `session-1.jsonl` | `CLAUDE.md` draft (75 lines), committed unedited in `63d7ba0`; I then edited it (`6514c32`, `19c89b8`) |
| 2 | [prompt-2.txt](docs/a5/sessions/prompt-2.txt), `session-2.jsonl` | `scripts/hit_flash_driver.gd`, one line in `scripts/main.gd`, `tests/test_hit_flash.gd` (50/50 at 30/60/144); a stray probe file in `logs/` that I deleted (`be94463`) |
| 3 | [prompt-3.txt](docs/a5/sessions/prompt-3.txt), `session-3.jsonl` | the materials (`materials/cover_wall_intact.tres`, `cover_wall_damaged.tres`, `hint_srgb.tres`, `hint_raw.tres`), `CoverWall2` in `scenes/asset_room_3d.tscn`, `scenes/hint_experiment.tscn`, `tools/make_hint_png.gd`, [MATERIALS.md](MATERIALS.md) (audit), `tests/test_materials.gd` (`81b364b`) |
| 4 | [prompt-4.txt](docs/a5/sessions/prompt-4.txt), `session-4.jsonl` | a fix to the Use External check in `tests/test_materials.gd` only, for Godot 4.7.2's `use_external/enabled` / `use_external/path` keys (76/76) |
| 5 | [prompt-5.txt](docs/a5/sessions/prompt-5.txt), `session-5.jsonl` | `tools/capture_hit_flash.gd`, `tools/capture_hint.gd`, `tools/capture_materials.gd`, `tests/check_tools_parse.gd` (9/9) (`240d2be`, `4721a4d`) |
| 6 | [prompt-6.txt](docs/a5/sessions/prompt-6.txt), [session-6-excerpt.md](docs/a5/sessions/session-6-excerpt.md) | reran the seven tests; wrote the A5 sections of TEST-REPORT.md, FRICTIONAL.md, SOURCES.md and README.md (uncommitted) |

No Claude Code session created or edited a file in `shaders/` or any `.import` file.

**Claude (claude.ai chat):**

- **Brief:** drafted CHANGE-BRIEF.md from my decisions and the facts I collected with grep. It suggested the colour-line form, `flash_strength`, pure red and D = 0.5 s, which I accepted. It showed the method with the worked example P1 @ 0.5, and checked my other predictions (all 12 correct; one intermediate corrected, 0.7492 → 0.7504).
- **The three shaders:** gave `hit_flash.gdshader`, `brick_surface.gdshader` and `hint_experiment.gdshader` with line-by-line explanations. **I typed all three myself** (`0c20cc6`, `fdcc415`) and checked the uniform names against the brief.
- **Helper scripts:** wrote the bash/python scripts I ran for setup, import settings, captures, PIL checks and commits. Their printed output is in `docs/a5/*.txt`; the scripts themselves are not in the repo.
- **LANGUAGE-NOTES:** declined to write the answers. It pointed out that my first draft was copied from its notes, translated my own Chinese answers into English, checked the line references, and pointed out my question-4 mistake. It also compiled the Part 1 line table with me from `cat -n` output.
- **FRICTIONAL notes:** organised my raw notes ([docs/a5/frictional-notes.md](docs/a5/frictional-notes.md)); I reviewed them.

**Film:** `claude-liam-walker-tank-a5-shaders.mp4`, stored on [Google Drive](https://drive.google.com/file/d/13CpPJOGbfbvrYQpmlH9hzfpWRgdgEh8Z/view?usp=drive_link) (not in Git).

- Made by **Claude Code in auto mode** (unattended run in `brutalist.art`; prompt [docs/a5/sessions/film-prompt-unattended.txt](docs/a5/sessions/film-prompt-unattended.txt)) with the course-provided **Brutalist** toolkit, `godot-gamedev` skill.
- Tools and voice it used, as named in its BUILD-LOG: local Kokoro TTS, voice `am_onyx` ($0.00); faster-whisper `base.en` (local, cue timing); Remotion (Node 24.11); ffmpeg / ffprobe; Python 3.12.1; the toolkit's `./art` commands (`godot-gamedev --check`, `run`, `final`).
- Pictures: my existing captures in `docs/a5/captures/` and **my own play recording** (30 s; the film uses source 4.5–14.7 s), labelled in the film as a screen recording of my play. Godot was not launched and nothing new was captured for the film.
- Records: `youtube/claude-liam-walker-tank-a5-shaders/` (BUILD-LOG, FACTCHECK, beat sheet, QC files).

**Generated by Godot, not by AI:** `shaders/standard_generated.gdshader`, from a StandardMaterial3D via *Convert to ShaderMaterial* in `scenes/scratch_standard.tscn`; saved by me (`91e6751`). Not used by the game.

### What I personally did

- **Wrote:**
  - the decisions in CHANGE-BRIEF.md, and its dated Revisions (no UVs → box projection; the P1 turret finding);
  - the Windows `scripts/run-test.sh` and `.gitattributes`;
  - my raw Frictional notes;
  - the LANGUAGE-NOTES answers, in Chinese, in my own words;
  - my playtest text.
- **Typed:** all three hand-written shaders.
- **Specified:**
  - the state, the rules, D, the uniforms, the materials and the failure cases (with Claude chat's suggestions accepted as listed above);
  - every Claude Code prompt (`prompt-1` to `prompt-6`).
- **Computed by hand:** the six pixel and six hint predictions (except the worked example).
- **Checked:**
  - P1/P2 chosen with a PIL flat-area search;
  - the renderer in Project Settings;
  - the mutations 1–3 (run and reverted by me);
  - `cover_wall.glb` has no UVs (`tools/inspect_cover_wall.gd`);
  - the `.import` key names behind the failing Use External check;
  - every windowed capture (run by me);
  - the turret texel with PIL;
  - the playtest.
- **Changed:**
  - CLAUDE.md's Out of scope and Ownership;
  - the brick import settings, the hint PNG import, and Use External on `M_Brick`;
  - reverted editor re-saves of `asset_room_3d.tscn` and `brick_surface.gdshader`;
  - moved the scratch scene out of `shaders/`;
  - removed the stray probe file and the capture `.import` files.
- **Rejected:**
  - CLAUDE.md's draft limit of 3D changes to cover_wall only;
  - the agent's Use External key (asked for a one-check fix instead);
  - my own first LANGUAGE-NOTES draft (copied, rewritten);
  - the hull prediction at P1 (kept as written, with the turret recomputation added as a labelled revision).

**Collaborators:** none. Playtesters other than me: none.

---

## Assignment 3 — 3D assets

**Starting point:** my own walker-TANK repository from Assignment 2 (tag/commit submitted for A2). Assignment 3 adds a 3D asset room; the 2D game is unchanged.

**Tools and versions**

- Blender 5.2.2 LTS (blender.org), Windows 11.
- MCP for Blender, the community project named in the syllabus: Python server run with `uvx mcp-for-blender`, Blender add-on 1.8 (protocol 13). Its asset libraries (Poly Haven, Sketchfab, Poly Pizza) and generators (Hyper3D Rodin, Hunyuan3D, Tripo) were **off** throughout; `generate_3d`, `search_assets`, `import_asset` and `record_trajectory_feedback` are denied in `.claude/settings.json`.
- uv 0.13.0 (Astral), installed with its PowerShell installer.
- Claude Code 2.1.292, auto-updated to 2.1.299 during the work; model Opus 5.5, through my Northeastern access.
- Godot 4.7.2 stable (Windows build).
- Git for Windows' Git Bash, including GNU coreutils `timeout` 8.32, used for the headless time limit.
- Brutalist (course-provided; `brutalist.art` checkout at commit `22264a3`) with Remotion and local Kokoro TTS, for the film.

**Assets:** all three assets (cover_wall, ammo_crate, tank_hedgehog) were built from Blender cubes by code that Claude ran through the MCP at my direction, plus one hand edit of my own on cover_wall. No downloaded, purchased or AI-generated models, textures or materials were used.

**Colours:** flat Principled BSDF base colours chosen in the brief. The olive `#4B5320` and off-white `#E8E6DF` reuse the palette of my Assignment 2 character sheet; the brick and steel colours were proposed by Claude in the brief and accepted by me.

**What AI contributed and what I decided**

- *Brief:* Claude proposed the three assets, the tank reference size, all dimensions, colours, budgets and failure cases at my request; I accepted them. The hedgehog revision (2.4 m → 2.125 m beams) was my choice; Claude computed the evidence and recommended a different fix, which I rejected.
- *Blender code:* Claude wrote and ran all build code (`tools/blender/build_*.py`) and the exporter (`tools/blender/export_glb.py`). I read each `execute_blender_code` call before approving it (except a few that ran in auto mode before I noticed; see FRICTIONAL.md), decided the join and save questions, accepted the 0.83 m stripe, and made the hand edit on cover_wall myself.
- *Godot:* Claude wrote `scenes/asset_room_3d.tscn` and `tests/check_a3_assets.gd`. I asked for the FAIL path to be proved and did the visual checks in the Godot editor myself.
- *Documents:* Claude drafted BLENDER-NOTES.md, CHANGE-BRIEF.md, TEST-REPORT.md and the A3 part of FRICTIONAL.md from my screenshots and terminal output; I checked them against what happened and corrected them.
- *Film:* made by **Claude Code** (in auto mode, with my written limits; see FRICTIONAL.md section 8) with the course-provided **Brutalist** toolkit, `godot-gamedev` skill in `walker` mode. Claude Code wrote the beat sheet and narration script from my CHANGE-BRIEF, TEST-REPORT, FRICTIONAL and SOURCES, recorded the running `asset_room_3d.tscn` with Godot's Movie Maker from a `git archive` copy of `9baa12c` (only that copy's `project.godot` got a 4K window override), voiced it with the local Kokoro voice `am_onyx` (no paid TTS or media generation), and rendered it with Remotion. The Blender stills are my own screenshots, labelled as such in the film. I wrote the requirements, supplied the screenshots, and watched the final film. It built the film outside my repo; I copied its records (without media) into `youtube/claude-liam-walker-tank-a3-assets/`. No toolkit file was changed for this film; the only local toolkit edit is the A2 footer edit from 2026-10-07 (see FRICTIONAL).

**Collaborators:** none.

---

## What the project started from

An **empty Godot 4 project**. No code or assets were copied from walker-jumpman or from my Assignment 1 project; only the `walker-` naming convention is reused. The full asset log, with every prompt, seed and setting, is in **[ASSET-LOG.md](ASSET-LOG.md)**; rejected-output thumbnails are in `design/asset-log/rejected/`.

## Generative models (assets)

| Model | Used for | Where it ran | Terms |
|---|---|---|---|
| Stable Diffusion XL Base 1.0 (`sd_xl_base_1.0.safetensors`, Stability AI) | YunqiZ hull and turret sprites (img2img), cover (img2img), ground (text-to-image) | Local: Comfy Desktop, ComfyUI v0.38.2, NVIDIA RTX 3060 Laptop GPU (6 GB) | CreativeML Open RAIL++-M |
| Stable Audio 3 Small-SFX (`stable_audio_3_small_sfx.safetensors`, Stability AI; ComfyUI repackage `Comfy-Org/stable-audio-3`) | SFX-fire, SFX-cover-hit, SFX-player-hit, SFX-explode | Local, same machine | Stability AI Community License; T5Gemma text encoder under the Gemma Terms of Use. Training data: licensed AudioSparx and CC-licensed Freesound audio. |
| Stable Audio 3 Small-Music (`stable_audio_3_small_music.safetensors`) | SFX-victory, MUS-battle-loop | Local, same machine | As above |

No paid generation services were used. No artist names, brands, copyrighted characters or existing music were used in prompts or as references.

## AI assistant (not a generative-model asset source)

**Claude (Anthropic), in claude.ai.** What it contributed:

- **Design documents:** proposed options and drafted wording for CONCEPT, CHARACTER-SHEET, STORYBOARD and CHANGE-BRIEF from my choices; each document ends with an authorship note.
- **Code-drawn images (not generated assets):** planning sketches in `design/character/` and `design/storyboard/`, and every img2img guide image in `design/guides/` (v1, v2, v3, v3.1, cover) and the stripe masks.
- **Prompts:** drafted every image and audio prompt; I ran them and chose results.
- **Edit and check scripts in `tools/`:** cutout, stripe painting, olive color match, ground calming and tiling, audio trimming, loop cutting, analysis, and resizing to game textures.
- **Game code:** wrote all GDScript in `scripts/` and the automated test in `tests/`, and fixed the errors I reported from Godot.
- **Logs and reports:** drafted ASSET-LOG, TEST-REPORT, SOURCES and README from the real files, metadata and my reports.
- **Film:** built by **Claude Code** with the course-provided **Brutalist** toolkit (`godot-gamedev` skill, `walker` mode): gameplay capture, narration script, local Kokoro `am_onyx` voice (no paid TTS), Remotion render. Its records are in `youtube/claude-liam-walker-tank-gamedev/`. One shared toolkit template was edited locally (footer 3 px) with my approval; see FRICTIONAL.

## What I did

- I picked the game (tank battle), how it plays, the look, the four pillars, the tank's name and its dozer blade and storage box, and how big the slice should be.
- I installed ComfyUI and ran every image and sound generation myself on my laptop.
- I looked at every result and decided what to keep or throw away, for example: turret denoise 0.60 instead of 0.55 or 0.75, a round barrel, re-running turrets to get a cupola and then stopping, keeping the cannon and explosion sounds, and editing the ground instead of making a new one.
- I set up the Godot project, reported the errors, played the game with sound on and with sound off, took all the screenshots, and ran the automated test.
- I read and checked these documents.

## Tools

| Tool | Version | Use | License |
|---|---|---|---|
| Godot Engine | 4.7.2 stable (official) | Game engine | MIT |
| Comfy Desktop / ComfyUI | ComfyUI v0.38.2 | Running the generative models locally | GPL-3.0 |
| FFmpeg | system build in Claude's sandbox | Decoding FLAC, writing WAV and OGG | LGPL/GPL |
| Python with NumPy, SciPy, Pillow; Chromium (Playwright) | in Claude's sandbox | Edit scripts; rendering the SVG guides to PNG | BSD / MIT-style |
| Git, GitHub | — | Version control | — |

**Code-made effects (not generated assets):** muzzle flash, shell trails, impact, debris, explosion, smoke and fire are Godot `CPUParticles2D` in `scripts/main.gd` and `scripts/tank.gd`; the hit flash, recoil and track wobble are code. Enemy tanks reuse the YunqiZ sprites with a grey tint in code.

**Fonts and UI:** Godot's default theme and font.

## Collaborators

None.

## Assignment 7 — animation

- **Dust sheet:** `assets/game/fx/track_dust_sheet.png`, generated by `tools/make_dust_sheet.gd` (written by Claude in claude.ai chat, run by me). My own work; no third-party art. Credits: `assets/game/fx/ATTRIBUTION.md`.
- **Claude Code** (`claude -p`, prompts and transcripts in `prompts/a7/`): CLAUDE.md draft (session-1b), pins (2), node setup (3), wiring plan and implementation (5a, 5b), edge tests (6e), preview scene (7a).
- **Claude in claude.ai chat:** the bake tool, the sheet generator, the read-back test, the mutation, fix, re-pin, strip and measurement scripts in `prompts/a7/`; the brief's structure, wording and answers to its seven questions from my notes (provenance stated in CHANGE-BRIEF.md); strip measurements; these document drafts.
- **Me:** every design decision (clips, phase table, interrupts, tuning changes), every test run and capture, every human check, the review of CLAUDE.md and of each diff.
- **Film:** `claude-liam-walker-tank-a7-animation.mp4`, made by Claude Code in auto mode with the course-provided Brutalist toolkit, `godot-gamedev` skill, walker modifier, from revision `4f88f1b`; local narration; no paid media generation. Records: `youtube/claude-liam-walker-tank-a7-animation/`. I watched the whole final film: "视频没有问题" (the video has no problems).
