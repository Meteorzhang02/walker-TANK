# FACTCHECK — walker-tank-a10-gdd (film 2)

Status: checked by Claude Code on 2026-12-19 (unattended run); every row awaits Yunqi Zhang's sign-off.

Sources allowed by the film prompt and used here: GDD.md, PITCH-LEDGER.md, CHANGE-BRIEF.md (section 3, R1–R6),
TEST-REPORT.md, PERFORMANCE.md, FRICTIONAL.md (A10, "The five Supervisory Capacities (A10)"), SOURCES.md (A10
labor-separation disclosure), README.md, evidence/a10/, and film 1's captures of 8780c5d. Documents were read at
repository HEAD **f4ac869**; `git diff --name-only 8780c5d HEAD` lists only documents, prompts, film-1 records and two
17 Dec logs (no game file), so the game shown is **8780c5d**. Code facts were read with `git show 8780c5d:<path>`
(copies in `evidence/8780c5d__*`). Narration spells names for Kokoro (Yoon-chee Jahng = Yunqi Zhang, Yoon-chee Zee =
YunqiZ, "eight seven eight zero c five d" = 8780c5d); the beat sheet's `display_text` holds the written form.
Frame numbers are Movie Maker frames (30 fps) of film 1's takes (`evidence/film1__round-inputs.jsonl`).

| # | Beat | Claim (as shown / spoken) | Verdict | Source / derivation |
|---|---|---|---|---|
| 1 | B00 | I'm Yunqi Zhang, CSYE 7270; walker-TANK, single-player top-down tank battle game for Windows, Godot 4.7.2; the player's tank is YunqiZ | PASS | GDD.md §1 lines 24–31 |
| 2 | B00 | The prompt on screen is an illustrative reconstruction; real prompts in prompts/ | PASS | on-screen label "illustrative reconstruction · real prompts: prompts/a10/"; prompts/a10/ exists |
| 3 | B01 | Film 1 showed what the game does; this film defends why it is specified that way, at 8780c5d | PASS | film prompt beat 1; film 1 BUILD-LOG |
| 4 | B01 | One level is built; most of my A4 design is still proposed | PASS | GDD.md line 215 ("One level … most of this document is proposed"), §7.4 |
| 5 | B02 | The four labels and their meanings | PASS | GDD.md lines 9–14 (exact excerpt on screen) |
| 6 | B02 | 36 tested, 22 implemented, 27 proposed, 0 human decision pending | PASS | GDD.md line 18 |
| 7 | B02 | None pending: every open question decided and recorded; what I chose not to fix is under Known limitations | PASS | GDD.md line 16 |
| 8 | B03 | Pillar: cover is not permanent | PASS | GDD.md §2 line 41 ("Cover is not permanent … tested") |
| 9 | B03 | A wall breaks after 4 hits and stops blocking; tested by test_ai_r2_wall.gd (walls broken with 4 shells) | PASS | GDD.md line 131; cover.gd `HITS_TO_BREAK := 4` (8780c5d) |
| 10 | B03 | Capture: hits 1–4 on one wall; rubble at hit 4 | PASS | round take: `cover` events at frames 409, 434 (stage 1), 459, 484 (hits 4, stage 2); window 394–514 |
| 11 | B04 | Pause test: 300 paused ticks, enemy state and position unchanged, no shell, LOSE_TIME does not run | PASS | GDD.md line 53; TEST-REPORT §3 (test_pause.gd, 33 at 30/60/144); CHANGE-BRIEF R2 |
| 12 | B04 | Capture: YunqiZ destroyed, I pause at once, the field stays frozen until Resume | PASS | round take: `player_destroyed` 1459, `dead_paused` 1474, `resume_press` 1669; window 1440–1669 (the game is paused: SceneTree.paused) |
| 13 | B05 | Best time saved between runs; test_save_store 57 checks (round trip, missing, corrupt, newer, unwritable) | PASS | GDD.md line 113; TEST-REPORT §3 |
| 14 | B05 | Capture: a new process with the same save folder still shows the best | PASS | relaunch take: `driver_start` save_exists_at_start true, user_data_dir film-appdata; `assert_menu_best` "Best: 50.35 s" frame 150 |
| 15 | B06 | Q/E at 180°/s, last input wins, added in A10; test measures +180.000°/−180.000° in 1 s at 30/60/144 | PASS | GDD.md line 86; TEST-REPORT §3 (11 each) |
| 16 | B06 | Capture: E, then Q, turn the turret | PASS | round take: `qe_start` E frame 352, `qe_mid` 370, `qe_end` 388; window 340–400 |
| 17 | B07 | 0.8 s reload; cracked stage after 2 hits; two hits within 0.3 s count once; camera shake: in the code and in play, no test reads them | PASS | GDD.md lines 125, 132, 135, 178; TEST-REPORT §11 lists reload, cracked stage, 0.3 s rule as not tested; GDD line 178 "no test" for shake; code at 8780c5d: tank.gd l.29 `reload_time := 0.8`, cover.gd l.5 `HITS_TO_CRACK := 2`, tank.gd l.253 `invuln_left = 0.3`, main.gd l.287 `func shake` |
| 18 | B07 | Capture shows the crack at hit 2 | PASS | round take `cover` hits 2 stage 1 at frame 434; window 404–470 |
| 19 | B08 | Proposed: levels Outskirts, Rail Yard, River Bridge, Factory Ruins; scout, heavy Bulwark, boss Iron Warden; pickups, lives, stars; story of Grauwick; one level built, Brick Quarter | PASS | GDD.md §4 l.69, 74; §5 l.94–96; §6 l.100–104; §7.1 l.115; §7.3; §7.4 l.149–153; §7.5 l.160 |
| 20 | B09 | A4: AI moved when cover cracked → build: when its wall breaks | PASS | GDD.md line 203 |
| 21 | B09 | A4: E = use pickup → now E aims the turret; a pickup key would need another binding | PASS | GDD.md line 130 |
| 22 | B09 | A4 planned unlocked levels and stars → save holds the best time | PASS | GDD.md line 205 |
| 23 | B10 | Five A8 items, predictions on 16 Dec, outcomes: 1 changed (no lose screen, respawn, a design decision), 2 delivered, 3 changed (my machine only, no second machine), 4 delivered (fresh clone), 5 delivered | PASS | PITCH-LEDGER.md table; CHANGE-BRIEF §5 (16 Dec). Predictions shown: change / deliver / change / deliver / "change or drop" (ledger column "Predicted") |
| 24 | B11 | A9 FSM, four states PATROL/CHASE/ATTACK/TAKE_COVER, 0.1 s decision clock, in the finished game | PASS | GDD.md line 203; CHANGE-BRIEF §1; enemy_fsm.gd `DECISION_TICK := 0.1` |
| 25 | B11 | Capture: notices → CHASE, ATTACK, loses sight → PATROL, hurt → TAKE_COVER (F3 view) | PASS | round take enemy 1: CHASE 829, ATTACK 853, sees false 877, PATROL 934, TAKE_COVER 1111 (hp 25); F3 at 610; window 800–1200 |
| 26 | B12 | Enemies don't think on the start menu; pause freezes the machine (LOSE_TIME does not run while paused); respawn fixes | PASS | CHANGE-BRIEF §1, R2 (F3 did not happen: LOSE_TIME does not count during pause), R3; the start menu is a separate scene, so main.tscn's enemies do not exist until Start (FRICTIONAL run 2) |
| 27 | B12 | After Resume, YunqiZ comes back after two seconds of game time, not during the pause | PASS | TEST-REPORT §5 (2.000 s of unpaused time); round take `respawned` frame 1716, after_resume 1.57 s, paused 6.5 s, after death 8.58 s (8.58 − 6.5 ≈ 2.1 s incl. the 15 frames before Esc) |
| 28 | B13 | Before: respawned on paused tick 118–120; after: never under pause, back after exactly 2.0 s of game time | PASS | TEST-REPORT §5; CHANGE-BRIEF R3 |
| 29 | B13 | Message over VICTORY: 300 of 300 ticks → 0 | PASS | TEST-REPORT §5; CHANGE-BRIEF R3 |
| 30 | B13 | Each regression test failed before its fix (5 FAIL, 2 FAIL) | PASS | TEST-REPORT §3 (test_respawn_rules 23 passed 5 failed; test_respawn_message 12 passed 2 failed); evidence/a10/audit/before/ |
| 31 | B13 | Spawn camping and sprite overlap measured, not fixed by my decision (4 of 5 seeds; 13–69 % of ticks) | PASS | TEST-REPORT §5; CHANGE-BRIEF R3 "Decision (mine)"; GDD.md Known limitations l.212–213 |
| 32 | B14 | Save rules written before any save code, CHANGE-BRIEF §3 | PASS | CHANGE-BRIEF §3 heading "(written before any save code)"; brief dated 16 Dec before the first agent run (commit 3b4833b before 1d29490) |
| 33 | B14 | Saves the best round time in user://save.json | PASS | CHANGE-BRIEF l.35, 37 |
| 34 | B14 | Load table: missing → first run; corrupt → warn, defaults; newer → warn, never write; version 1 bad field → corrupt; valid → loaded | PASS | CHANGE-BRIEF l.49–55 |
| 35 | B14 | Version read first; whole file validated before any change; temp file then rename; failure warns, game keeps playing | PASS | CHANGE-BRIEF l.45, 57, 61, 62 |
| 36 | B15 | with-scratch.sh moves user://; verified on Windows: the two paths | PASS | evidence/a10/appdata-backstop.txt (rendered as text); TEST-REPORT §4 |
| 37 | B15 | Isolation test against my real folder; check-real-save.sh: REAL SAVE FOLDER UNCHANGED | PASS | TEST-REPORT §4; FRICTIONAL run 1 "My gate". The result line is shown from TEST-REPORT (no separate log exists in evidence/a10/; this film did not rerun it, because it reads the real %APPDATA%) |
| 38 | B16 | Without templates: --export-pack exit 0; --export-release exit 1 naming the missing templates; editor screenshot and log | PASS | 02-export-pack.log "export-pack exit=0"; 04-export-release-no-templates.log (ERROR line, two template paths, "export-release exit=1"); 01-preset-no-templates.png |
| 39 | B16 | First pack listing shipped 8 development scenes; excluded; 147 → 121 files, 5 scenes | PASS | 03a header "147 files", 13 `.tscn.remap` entries; 03b 5 `.tscn.remap` entries (menu, main, ai_cover_yard, two effects); CHANGE-BRIEF R4; TEST-REPORT §7 |
| 40 | B17 | With the Windows templates: release export exit 0; SHA-256 of .exe and .pck | PASS | 06-export-release.log "export-release exit=0"; 07-build-sha256.txt (rendered as text) |
| 41 | B17 | Build source 67162a9; no game file differs from 8780c5d | PASS | 07-build-sha256.txt "source revision: 67162a9"; `git diff --stat 67162a9 8780c5d -- scripts scenes effects shaders assets project.godot export_presets.cfg` printed nothing |
| 42 | B17 | I played the build: no (DEBUG), every layer worked, wrote a new best 46.32 s; editor-vs-export log | PASS | CHANGE-BRIEF R5; EDITOR-VS-EXPORT.md; 08-exported-menu-best.png ("Best: 46.32 s") |
| 43 | B17 | Claim: export-ready on my machine only | PASS | CHANGE-BRIEF R5; TEST-REPORT §7; GDD.md line 206 labels Export implemented |
| 44 | B18 | AI 0.0161–0.0165 ms per enemy per tick, budget 0.05 ms; A9 control same day: most of the change since A9 is the machine | PASS | PERFORMANCE.md table and paragraph; TEST-REPORT §8 |
| 45 | B19 | PA: test_pause.gd 33/33, yet YunqiZ respawned while paused when I played (bf5d186 → f771145 → 4d57de2) | PASS | FRICTIONAL "PA"; commits exist (git log) |
| 46 | B20 | PF: save rules and load table before any save code; version-2-with-a-bad-field test added to run 1's plan (3b4833b, 1d29490); the only case that proves version is read first | PASS | FRICTIONAL "PF" ("Every other case would pass even if version were read last"); CHANGE-BRIEF R1 |
| 47 | B21 | TO: persistence → menus → keyboard → respawn → export; headless runs, one batch command, scratch wrapper, stop conditions; the stop caught my arrow-key design (3ad7d7a, 8c4b097) | PASS | FRICTIONAL "TO"; SOURCES disclosure |
| 48 | B22 | IJ: spawn camping acceptable, 180°/s right, no lose screen; no check could decide (4d57de2, 490370e, 2824fd7) | PASS | FRICTIONAL "IJ" |
| 49 | B23 | EI: one release-build round through A2 sprites and sound, A5 hit flash, A6 particles, A7 animation, A9 AI, A10 menus and save (d605695) | PASS | FRICTIONAL "EI"; EDITOR-VS-EXPORT.md rows |
| 50 | B23 | From the pack listing I decided which coursework scenes ship; the A3 asset room and A5 brick materials (3D development scenes only) do not (67162a9) | PASS | FRICTIONAL "EI"; CHANGE-BRIEF R4 (asset_room_3d excluded); GDD.md line 175 |
| 51 | B23 | The A5 brick materials are not in the 2D game; I first wrote that they were, corrected after film 1's fact check | PASS | FRICTIONAL "Films (A10)" second bullet; GDD.md line 175; EDITOR-VS-EXPORT.md row "Brick materials (A5)" |
| 52 | B24 | Not shown: fun, the export on another machine, a screen reader | PASS | film prompt beat 15; TEST-REPORT §11 (a second machine not tested); README/GDD make no accessibility claim beyond accessibility names |
| 53 | B25 | Your Turn: open GDD.md, pick one implemented row, write the test that would make it tested | PASS | film prompt beat 16; GDD.md implemented rows (e.g. line 125, 135) |
| 54 | B26 | Stage reached Export; Claude Code wrote the code, tests and both films; Claude chat drafted brief revisions, prompts and documents; I made the decisions, played, checked and accepted every result; disclosure in SOURCES | PASS | SOURCES.md "LABOR SEPARATION DISCLOSURE (A10)"; film prompt beat 17. "Both films": film 1 BUILD-LOG and this film, both by Claude Code |
| 55 | BOUT | Title, Yunqi Zhang, revision 8780c5d | PASS | film prompt beat 18 |

## Labels used on screen

- GDD status chips, each a colour **and** a word: `TESTED` (green), `IMPLEMENTED · NOT TESTED` (amber),
  `PROPOSED · NOT BUILT` (blue), `HUMAN DECISION PENDING` (purple; appears only in B02, with its count 0).
- Captures: "film 1 take 'round' · REAL CAPTURE · revision 8780c5d / scripted input — not a playtest / <what happens>";
  "take continues" on B12's second window; "HELD LAST FRAME" while a window's last frame is held.
- Screenshots: "my editor screenshot, 17 Dec 2026 · no export templates" (B16); "my playtest screenshot, 17 Dec 2026 /
  the exported release build · Best: 46.32 s" (B17).
- Documents: "GDD.md · EXACT EXCERPT … Reconstructed reading view: the exact source lines, Markdown as written";
  chips "GDD.md · RENDERED FILE", "PITCH-LEDGER.md · RENDERED FILE", "TEST-REPORT.md · RENDERED FILE",
  "CHANGE-BRIEF.md §3 · RENDERED FILE", "RENDERED FILES", "PERFORMANCE.md · RENDERED FILE", "A4 DESIGN vs THE BUILD";
  every board's bottom line names its source path(s).
- Proposed: "PROPOSED DIAGRAM · not gameplay, not a map" (B08).
- Bookends: "illustrative reconstruction · real prompts: prompts/a10/" (B00).

## Implemented is never called tested

B07, B16 and B17 carry `IMPLEMENTED · NOT TESTED`. B17's narration says "I played the build", which is a human check,
not a test. The pitch ledger's own words (DELIVERED, CHANGED) use one neutral colour so they cannot be read as GDD
labels.

## Human sign-off

I watched and listened to the whole final export from start to finish (2026-12-19). The narration is clear, the labels are readable, and every first-person claim matches what I did. No problems found. — Yunqi Zhang
