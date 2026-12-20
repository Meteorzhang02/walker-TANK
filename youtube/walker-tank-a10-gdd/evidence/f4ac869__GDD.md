# walker-TANK — Game Design Document (status at a10)

*Hold the line. Break the cover. Bring YunqiZ home.*

CSYE 7270 · Yunqi Zhang · written for Assignment 4 (October 2026), updated for Assignment 10 (December 2026).

The A4 version is `design/gdd/walker-TANK_GDD.docx` (with its figures). It marked features **[BUILT]** or **[PLANNED]**. This version keeps the A4 design text, condensed, and gives every feature one of four labels:

| Label | Meaning |
|---|---|
| **tested** | in the game, and an automated test checks it (the test file is named) |
| **implemented** | in the game and seen by me in a window, but no automated test checks it |
| **proposed** | designed in A4, not built |
| **human decision pending** | built or not, but waiting on a decision of mine |

"Seen by me" means my playtests on 2026-12-16 and 2026-12-17 (`FRICTIONAL.md`, `evidence/a10/human-check/`) and the exported build (`evidence/a10/export/EDITOR-VS-EXPORT.md`). No feature is labelled **human decision pending** at a10: every open question was decided and recorded (the pitch ledger and `CHANGE-BRIEF.md` revisions R2–R5), and the two things I chose not to fix are listed under Known limitations at the end.

**Summary (feature rows in the tables below; some proposed rows group several items):** 36 tested, 22 implemented, 27 proposed, 0 human decision pending.

---

## 1. Name of the game

**walker-TANK**, a top-down tank battle game. The player tank is **YunqiZ**.

| Item | Detail |
|---|---|
| Genre | Tactical top-down tank shooter |
| Platform | PC (Windows). A4 said keyboard and mouse; at a10 the game can also be played with the keyboard only (Q / E aim) |
| Engine | Godot 4.7.2 |
| Players | Single player |
| Session length | A4 planned about 5 minutes per level, 5 levels. At a10 there is one level; my rounds took 46–70 s |

## 2. Concept and pillars

You drive YunqiZ through a ruined brick battlefield, hide behind cover that breaks under fire, choose when to leave it, and destroy every enemy tank. Cover keeps you alive, but no cover lasts; the tank shows its own health by smoking and burning.

| Pillar | At a10 |
|---|---|
| Cold steel battlefield (grey, brown, dark green; slow drum-and-bass music) | implemented |
| Cover is not permanent (intact → cracked → broken) | tested (see 7.2) |
| Every shot has weight (muzzle flash, recoil, deep cannon sound, camera shake) | partly tested (see 7.2, 8, 9) |
| Damage is information (intact → smoking → burning) | partly tested (see 7.2) |

## 3. Game flow

| Screen | A4 | Status at a10 | Evidence |
|---|---|---|---|
| Title screen: Start, Quit, best time | PLANNED | **tested** | `tests/test_menu.gd` (focus on Start, Up/Down, accessibility names, best time shown, never writes the save) |
| Title screen: level select, volume settings | PLANNED | **proposed** | one level only; mute is M / N in battle |
| Mission briefing card and map | PLANNED | **proposed** | |
| Battle (music loops) | BUILT | **tested** | the A9 AI tests and `test_sound_triggers.gd` run the real battle scene |
| Pause (Esc / P), game and music stop | BUILT | **tested** | `tests/test_pause.gd` (enemies frozen for 300 paused ticks, LOSE_TIME does not run) |
| Pause menu: Resume, Restart, Main menu | PLANNED | **tested** | `tests/test_pause.gd` |
| YunqiZ destroyed → respawn at the spawn point | BUILT | **tested** | `tests/test_respawn_rules.gd`, `tests/test_respawn_message.gd` (no respawn while paused, 2.0 s of game time, message hidden under PAUSED and after VICTORY) |
| Level complete: victory panel with time and best | BUILT (time) | **tested** | `tests/test_victory_keys.gd`, `tests/test_accept_guard.gd` (format "57.72 s"), `tests/test_save_isolation.gd` (reaches VICTORY) |
| Debrief: score, accuracy, 1–3 stars, unlock next level | PLANNED | **proposed** | |

## 4. Game elements and assets

| Group | Element | Status | Evidence |
|---|---|---|---|
| Player | YunqiZ hull and turret, 8 facings | **tested** | `tests/test_anim_states.gd` (motion machine) |
| Player | Idle, moving, recoil (animation) | **tested** | `tests/test_anim_states.gd`, `tests/test_anim_edges.gd`, `tests/test_pins.gd` |
| Player | Hit flash (shader) | **tested** | `tests/test_hit_flash.gd` |
| Player | Smoking when damaged | **tested** | `tests/test_damage_smoke_state.gd`, `tests/test_damage_smoke_config.gd` |
| Player | Burning, wreck | **implemented** | `scripts/tank.gd` (flames at ≤ 30 % health, wreck tint); seen in playtests |
| Enemies | Medium "line tank" (darker tint) | **tested** | 12 A9 AI tests, `tests/test_ai_*.gd` |
| Enemies | Light scout, heavy "Bulwark", boss "Iron Warden" | **proposed** | |
| Environment | Mud ground, brick cover in three stages (2D sprites) | **tested** | cover: see 7.2 |
| Environment | Rail tracks, river and bridge, factory walls, artillery markers | **proposed** | |
| Effects | Cover hit burst (debris) | **tested** | `tests/test_cover_hit_burst_state.gd`, `tests/test_cover_hit_burst_config.gd` |
| Effects | Muzzle flash, shell trail, explosion | **implemented** | `scripts/main.gd`, `scripts/tank.gd`; seen in playtests and the exported build |
| Pickups | Repair kit, AP shells, smoke canister, engine boost, armor plate | **proposed** | |
| UI | Health bar, enemy counter, music / sound buttons, key hint | **implemented** | seen in every playtest screenshot |
| UI | Lives, reload bar, minimap, pickup slots | **proposed** | |

## 5. Main characters

**YunqiZ.** A battered olive tank with a dozer blade (front), a storage box (rear) and a white identification stripe (#E8E6DF), drawn in 8 facings (5 generated, 3 mirrored) for an oblique top-down view. The hull faces the movement direction; the turret aims on its own.

| Feature | Status | Evidence |
|---|---|---|
| Blade, box and stripe readable at game size | **implemented** | A2 silhouette test (`design/character/silhouette.png`), playtests |
| Independent turret, mouse aim | **tested** | `tests/test_keyboard_aim.gd` (after keyboard aim, a mouse motion gives control back and the turret follows the mouse) |
| Keyboard aim, Q / E at 180°/s, last input wins (added in A10) | **tested** | `tests/test_keyboard_aim.gd` (+180.000° / −180.000° in 1 s at 30, 60, 144 fps) |
| Circular collision, same in every facing | **implemented** | `scripts/tank.gd`; the A10 audit measured a 33.2 px collision circle against an 88.5 px sprite |

**Enemy tanks.**

| Enemy | A4 behaviour | Status | Evidence |
|---|---|---|---|
| Line tank (medium) | Moves between cover, fires with line of sight | **tested** | see the AI row in section 10 |
| Scout (light) | Fast, flanks, retreats when hit | **proposed** | |
| Bulwark (heavy) | Slow, pushes through cover | **proposed** | |
| Iron Warden (boss) | Two turrets, artillery, three phases | **proposed** | |

## 6. Story

The war has reached the river town of Grauwick. YunqiZ is the last running tank of a scattered company and must fight through the town, cross the river and destroy the Iron Warden at the old factory. Five levels follow that route, told through briefing cards and the battlefield itself.

| Feature | Status |
|---|---|
| Story, briefing cards, five-stage route | **proposed** (the one level at a10 is "Brick Quarter", without a briefing) |

## 7. Gameplay

### 7.1 Goals

| Goal | Status | Evidence |
|---|---|---|
| Level goal: destroy every enemy tank | **tested** | `tests/test_save_isolation.gd`, `tests/test_victory_keys.gd`, `tests/test_sound_triggers.gd` reach VICTORY |
| Beat your best time (added in A10, saved between runs) | **tested** | `tests/test_save_store.gd` (57 checks: round trip, missing, corrupt, newer version, unwritable), `tests/test_save_isolation.gd`; best survived a relaunch in my playtest and in the exported build |
| Game goal: clear five levels, defeat the Iron Warden | **proposed** | |
| Mastery goal: three stars per level | **proposed** | |

### 7.2 Mechanics

| Input / rule | Action | Status | Evidence |
|---|---|---|---|
| WASD / arrow keys | Move; the hull turns to 8 facings | **tested** | `tests/test_anim_states.gd`, `tests/test_pins.gd` |
| Mouse | Aim the turret | **tested** | `tests/test_keyboard_aim.gd` |
| Q / E (added in A10) | Aim the turret from the keyboard | **tested** | `tests/test_keyboard_aim.gd` |
| Left mouse / Space | Fire | **tested** | `tests/test_anim_states.gd`, `tests/test_keyboard_aim.gd` (shell leaves along the turret, 0.000° off) |
| Reload 0.8 s, holding fire repeats | Fire rate | **implemented** | `scripts/tank.gd` line 29 (`reload_time := 0.8`); no test reads the reload time |
| Esc / P | Pause | **tested** | `tests/test_pause.gd` |
| M / N | Mute music / sound effects | **implemented** | seen in playtests |
| R | Play again after victory | **implemented** | the Play again button is **tested** (`tests/test_victory_keys.gd`); the R key itself is not |
| Shift (hold) | Dozer ram | **proposed** | |
| E (A4: use pickup) | Use pickup | **proposed**; E now turns the turret, so a pickup key would need another binding |
| Cover breaks after 4 hits | Broken cover stops blocking | **tested** | `tests/test_ai_r2_wall.gd`, `tests/test_ai_r6_wall_loss.gd` (walls broken with 4 shells) |
| Cover cracks after 2 hits | Visual stage | **implemented** | `scripts/cover.gd` (`HITS_TO_CRACK := 2`); no test checks the cracked stage |
| Health: smoke at ≤ 60 % | Damage is information | **tested** | `tests/test_damage_smoke_state.gd` |
| Health: burn at ≤ 30 %, explode at 0 | Damage is information | **implemented** | `scripts/tank.gd` line 286 |
| Two hits within 0.3 s count once | Fairness | **implemented** | `scripts/tank.gd` line 253 (`invuln_left = 0.3`); no test checks it |
| Hits checked against a circle on the hull | Fairness | **implemented** | `scripts/tank.gd` |

### 7.3 Abilities and power-ups

| Feature | Status |
|---|---|
| Repair kit, AP shells, smoke canister, engine boost, armor plate | **proposed** (5 items) |
| Dozer ram ability with a 6 s cooldown | **proposed** |

### 7.4 Levels and challenges

| Level | Status | Evidence |
|---|---|---|
| 2. Brick Quarter, 3 medium tanks | **tested** | `scenes/main.tscn`; every A9 and A10 game test runs it |
| 1. Outskirts (tutorial) | **proposed** | |
| 3. Rail Yard | **proposed** | |
| 4. River Bridge | **proposed** | |
| 5. Factory Ruins, Iron Warden in three phases with artillery | **proposed** | |

### 7.5 Losing or restarting

| Feature | A4 | Status | Evidence |
|---|---|---|---|
| Losing a life: explode, music cuts, respawn with full health, destroyed enemies stay destroyed | BUILT | **tested** | `tests/test_respawn_rules.gd` |
| 3 lives per level, "Mission failed" screen | PLANNED | **proposed** | decided in A10 to keep endless respawn instead of lives (pitch ledger, CHANGE-BRIEF section 5) |
| Restart after victory | BUILT | **tested** | `tests/test_victory_keys.gd` |
| Restart and quit from the pause menu | PLANNED | **tested** | `tests/test_pause.gd` |

### 7.6 Player skills

Reading the battlefield, timing shots around reloads, leading moving targets, moving while aiming elsewhere, target priority and resource management. These describe play, not features; the last two depend on scouts and pickups, which are **proposed**.

## 8. Graphics and styling

Realistic, worn metal seen from a high oblique top-down view, flat overcast light, a desaturated ruined town so the white stripe and orange fire stand out.

| Feature | Status | Evidence |
|---|---|---|
| Palette, oblique view, 8-facing sprites | **implemented** | playtests, `design/` |
| Brick surface materials (A5 shader) | **tested**, but **not in the game** | `tests/test_materials.gd`. They are on the 3D walls of `scenes/asset_room_3d.tscn`, a development scene; the 2D game draws cover with sprites, and the scene is not exported. Corrected 19 Dec after the film-1 fact check |
| Hit flash (A5 shader) | **tested** | `tests/test_hit_flash.gd` |
| Particles: cover hit burst, damage smoke (A6) | **tested** | the four `test_cover_hit_burst_*` / `test_damage_smoke_*` tests; CPU price in `tests/cost_particles.gd` |
| Camera shake on impact | **implemented** | `scripts/main.gd` `shake()`; no test |
| Track wobble | **implemented** | `scripts/tank.gd` line 178 |
| HUD in the corners: health, enemy counter, sound buttons | **implemented** | screenshots |
| HUD: lives, reload, ram cooldown, minimap, pickup slots (A4 mockup) | **proposed** | |
| Stencil-style military font | **proposed** | the UI uses Godot's default theme |

## 9. Music and sound effects

| Feature | Status | Evidence |
|---|---|---|
| Each sound plays exactly once per event | **tested** | `tests/test_sound_triggers.gd` |
| Battle music loop (70 BPM drums and bass) | **implemented** | playtests and the exported build |
| Music pauses with the game and resumes | **implemented** | `scripts/main.gd` `_set_paused()` calls `music_set_paused`; `test_pause.gd` does not read the audio |
| Music cuts on YunqiZ's death, stops before the victory sound | **implemented** | playtests |
| SFX: fire, cover hit, player hit, explosion, victory | **tested** | `tests/test_sound_triggers.gd` |
| Menu ambient track | **proposed** | the start menu is silent |
| Boss phase music, engine, pickup and artillery sounds | **proposed** | |
| Separate mute for music (M) and sound (N) | **implemented** | playtests |

## 10. Technical description

| Area | At a10 | Status | Evidence |
|---|---|---|---|
| Engine | Godot 4.7.2 stable, GDScript, Forward+ | — | `project.godot` |
| Platform target | Windows 11 PC, 60 FPS at 1920×1080 | **implemented** | the exported build ran on my machine; 60 FPS at 1920×1080 was not measured; CPU budgets in `PERFORMANCE.md` |
| Enemy AI | A4 planned "patrol → seek cover → fire with line of sight → reposition when cover cracks". Built in A9 as a four-state machine, PATROL / CHASE / ATTACK / TAKE_COVER, with a 0.1 s decision clock and hysteresis; it takes cover at ≤ 40 % health and moves when its wall **breaks** (not when it cracks) | **tested** | `tests/test_ai_r1_notice.gd` … `test_ai_r11_unstick.gd`, `test_ai_f2_hysteresis.gd`, `test_ai_debug.gd`, `test_ai_pin.gd`; CPU budget `tests/cost_ai.gd` |
| Boss phase controller | | **proposed** | |
| Save data | A4 planned unlocked levels and stars in a ConfigFile. Built in A10: the best round time in `user://save.json` (version first, whole-file validation, temp file then rename, warn and keep playing) | **tested** | `tests/test_save_store.gd`, `tests/test_save_isolation.gd` |
| Export | Windows Desktop preset; release build played on my machine only | **implemented** | `evidence/a10/export/` (pack listing, SHA-256, editor-vs-export log) |
| Testing | headless tests at 30, 60, 144 fps through `scripts/run-a10-checks.sh` and `scripts/run-baseline.sh` | — | `TEST-REPORT.md` |
| Version control | Git and GitHub, tags per assignment | — | github.com/Meteorzhang02/walker-TANK |

## Known limitations (decided, not pending)

- **Spawn camping:** when YunqiZ dies at or near the spawn, the enemy that killed him can be in range and attacking on his first tick back; his 1.0 s of invulnerability is the only protection (A10 audit, CHANGE-BRIEF R3). Not fixed: it needs FSM or collision changes that the A9 tests depend on.
- **Sprite overlap:** enemy collision bodies never sink in by more than 1.1 px, but their 88.5 px sprites are drawn over each other on 13–69 % of ticks (A10 audit). Visual only; not fixed.
- **Accept guard:** VICTORY and the pause menu ignore a ui_accept press that began before the screen opened. No test or playtest shows the guard is needed (its test passed before the guard existed); kept because it is a few lines with no side effect.
- **One level, one enemy type,** no lives, no pickups: most of this document is **proposed**.
