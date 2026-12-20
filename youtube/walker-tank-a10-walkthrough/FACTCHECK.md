# FACTCHECK — walker-tank-a10-walkthrough

Status: checked by Claude Code on 2026-12-18 (unattended run); every row awaits Yunqi Zhang's sign-off.

Sources allowed by the film prompt and used here: README.md (A10 section, plus the A2/A5/A6/A7 sections for the
one-line layer beats), GDD.md, TEST-REPORT.md, PERFORMANCE.md, CHANGE-BRIEF.md, FRICTIONAL.md (A10), HANDOFF.md (top),
evidence/a10/ (human-check/, export/), and this film's own captures (`capture/round-inputs.jsonl`,
`capture/relaunch-inputs.jsonl`, `capture/*-run.txt`, `evidence/save.json-after-round`). Every file was read at
revision **8780c5d** through `git archive` (`_scratch/src-8780c5d/`). Repository HEAD was 47e4a75, which only adds
`prompts/a10/film-1…` and `film-2…` prompt files (`git diff --stat 8780c5d HEAD`). Narration spells names for Kokoro
(Yoon-chee Jahng = Yunqi Zhang, Yoon-chee Zee = YunqiZ, "eight seven eight zero c five d" = 8780c5d); the beat
sheet's `display_text` holds the written form. Frame numbers are Movie Maker frames of take `round` (30 fps).

| # | Beat | Claim (as shown / spoken) | Verdict | Source / derivation |
|---|---|---|---|---|
| 1 | B00 | I'm Yunqi Zhang, a CSYE 7270 student; final project walker-TANK, top-down tank game, Godot 4.7.2 | PASS | README A10 section; GDD.md; project.godot `config/features` 4.7 and the console exe 4.7.2.stable used for every capture |
| 2 | B00 | The prompt on screen is an illustrative reconstruction; real prompts under prompts/ | PASS | prompts/ in the repo; on-screen label "illustrative reconstruction · real prompts: prompts/" |
| 3 | B01 | At 8780c5d: one arena, three enemy tanks run by a state machine, breakable brick cover, start menu, pause menu, best time saved to disk, a Windows build | PASS | README A10 "What Assignment 10 added"; main.gd ENEMY_SPAWNS (3); enemy_fsm.gd; cover.gd; menu.gd; save_store.gd; evidence/a10/export/ |
| 4 | B01 | Every gameplay shot is my film driver pressing keys: scripted input, not a playtest | PASS | scripts/film_driver.gd sends only Input.parse_input_event / warp_mouse; CAPTURE.md |
| 5 | B02 | Empty save folder; "Best: none yet"; Down → Quit, Up → Start, Enter starts | PASS | capture/round-run.txt (film-appdata emptied before the run); log `assert_menu_best` "Best: none yet", focus events QuitButton → StartButton, `tap Enter`, frames 0–266 |
| 6 | B03 | WASD drives, mouse aims; Q/E turn the turret, new in A10, for play without a mouse | PASS | README A10 (keyboard aim Q/E); TEST-REPORT §3 test_keyboard_aim.gd; log key_down W/A/S/D, mouse sweep, E then Q |
| 7 | B04 | Space fires; the wall cracks after two hits and breaks after four | PASS | cover.gd (stage 1 at 2 hits, stage 2 at 4, collision off); log `cover` hits 2 stage 1, hits 4 stage 2 |
| 8 | B05 | Three hits destroy the first enemy tank; counter drops to two | PASS | enemy 75 hp, shell 25 damage (tank.gd/shell.gd); log enemy_health 50, 25, enemy_destroyed; HUD "Enemy tanks left: 2" seen in frames |
| 9 | B06 | Sprites and sound effects from A2: tanks in eight facings; a sound on every shot, hit and explosion | PASS | README A2 l.390 ("8 facings"), l.392 (fire, cover hit, YunqiZ hit, explosion, victory) |
| 10 | B07 | Red flash on hit = my A5 hit-flash shader; A5 brick materials are on 3D walls this 2D round doesn't use | PASS | README A5 section; `git grep brick_surface 8780c5d` → only materials/*.tres and the 3D asset room, not main.tscn |
| 11 | B08 | Burst on every wall hit, smoke from a damaged tank = A6 particle effects | PASS | README A6 l.153–158 |
| 12 | B09 | Dust behind a moving tank, recoil on every shot = A7 animation | PASS | README A7 l.411–412 (track_dust cycle; shoot clip on the cutout rig) |
| 13 | B10 | F3 debug view; the A9 state machine now runs in the finished game, with menus, pause and respawn around it | PASS | ai_debug_draw.gd (F3); enemy_fsm.gd unchanged in role since A9; README A10; log `tap F3` frame ≈610 |
| 14 | B11 | A patrolling tank notices YunqiZ: CHASE; in range it stops and fires: ATTACK | PASS | log enemy 1 PATROL→CHASE at 349.7 px (frame 829, SIGHT 420); `enemy_fired` at 299.7 px (frame 852) and CHASE→ATTACK at 298.5 px (frame 853, ATTACK_RANGE 300); position (522.9,299.5) → (522.1,300.4) until frame 877: stopped. The shot is logged one frame before the state change (the FSM fires in any state when aimed and in range, enemy_fsm.gd l.287), so the narration says "stops and fires: attack" without claiming an order |
| 15 | B12 | YunqiZ hides behind a wall; the tank loses sight; 1.9 s later back to PATROL | PASS | log `sees` false frame 877, PATROL frame 934: 57 frames = 1.9 s (LOSE_TIME 2.0 s counted on decision ticks) |
| 16 | B13 | Two hits; down to a third of its health it switches to TAKE_COVER and drives to the far side of a wall | PASS | log enemy_health 50, 25 (25/75 = one third; COVER_HEALTH_RATIO 0.4); TAKE_COVER at frame 1111; `cover_arrived` frame 1197, cover point (287,208); frame B13 end (`_qc/media/B13_end_big.png`): cross above the wall, YunqiZ below, sight line red |
| 17 | B14 | YunqiZ destroyed; "YunqiZ destroyed - respawning"; Esc at once: only PAUSED and the pause menu; still a wreck while paused | PASS | log player_destroyed frame 1459 with that message; Esc 0.5 s later; driver asserts paused, still dead, message hidden for the whole pause (6.5 s); frames seen |
| 18 | B15 | Resume; respawn 1.6 s later = 2 s of unpaused game time after destruction | PASS | log respawned after_resume_s 1.57, paused_s 6.5, after_death_s 8.58 → 8.58 − 6.5 = 2.08 s unpaused (0.5 s before the pause + 1.57 s); main.gd RESPAWN_TIME 2.0 |
| 19 | B16 | A bug found by playing: respawn under pause; then the message overlapped PAUSED (screenshot 07); both fixed; each has a test that failed before its fix: TEST-REPORT §3 and §5 | PASS | TEST-REPORT §9 rows 17 Dec (run 3 → message over PAUSED → run 3b, screenshot 07); §3: test_respawn_rules.gd "yes: 5 failed on the unchanged code", test_respawn_message.gd "yes: 2 failed"; §5 measurements |
| 20 | B17 | VICTORY shows time, best and NEW BEST!; Play again has focus | PASS | log victory stats "Time: 50.35 s / Best: 50.35 s NEW BEST!"; `victory_focus` PlayAgainButton |
| 21 | B18 | Main menu shows this round's 50.35 s as best; then Quit | PASS | log `assert_menu_best` "Best: 50.35 s" (menu2); Quit → process exit 0 (round-run.txt) |
| 22 | B19 | New process, same save folder; menu still shows the best | PASS | relaunch-run.txt (keep mode: folder not emptied); relaunch log `assert_menu_best` expect "Best: 50.35 s" ok |
| 23 | B20 | save.json rendered as text: version 1 and best seconds; version read first, whole file checked before change, newer never overwritten | PASS | evidence/save.json-after-round `{"version":1,"best_time_s":50.35}` copied from film-appdata after the take; save_store.gd; TEST-REPORT §3 test_save_store.gd (newer version byte-identical); sentence as given in the film prompt |
| 24 | B21 | Exported build in my own screenshot, best 46.32 s; release build runs on my machine (export-ready there), not tested on a second machine; Film 2 explains | PASS | evidence/a10/export/08-exported-menu-best.png; export/save.json-after-export best 46.3166… → 46.32; README A10 / HANDOFF top |
| 25 | B22 | Film shows 8780c5d, scripted captures labelled; scripted ≠ playtests; checks show build reproduces and rules hold for tested cases | PASS | film prompt wording; TEST-REPORT §1–§3 |
| 26 | B23 | Doesn't show fun, export on another machine, screen reader; seven real playtests with screenshots in FRICTIONAL and TEST-REPORT §9 | PASS | TEST-REPORT §9 (7 rows, screenshots 01–08 in evidence/a10/human-check/); FRICTIONAL A10 section |
| 27 | B24 | Clone, run `bash scripts/run-a10-checks.sh`, last line OVERALL: CLEAN; play; beat 46.32 s | PASS | README A10 "Run the checks"; HANDOFF top; my best 46.32 s (claim 24) |
| 28 | B25 | Contributions: me requirements, decisions, playing, checking; Claude Code code, tests, film; Claude chat prompts and documents | PASS | film prompt beat 12; FRICTIONAL A10 |
| 29 | BOUT | walker-TANK, Yunqi Zhang, revision 8780c5d | PASS | — |

Not claimed anywhere: any number not in the sources above; fun; accessibility beyond keyboard play; performance.

## Human sign-off

I watched and listened to the whole final export from start to finish (2026-12-19). The narration is clear, the labels are readable, and every first-person claim matches what I did. No problems found. — Yunqi Zhang
