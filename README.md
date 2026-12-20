# walker-TANK

A tank-battle game in Godot: you drive **YunqiZ** through a ruined brick battlefield and destroy three enemy tanks.

- **Films (Assignment 10):** see [Films (A10)](#films-a10) below.
- **Starting point:** my own Assignment 2–9 game in this repository (A10 starts from tag a9, `6542362`).
- **Export:** Windows Desktop release build, played on my own machine (see [Export](#export-a10)).
- **Engine:** Godot 4.7.2 stable. **Renderer:** Forward+ (engine default). 2D: 1280×720, stretch `canvas_items`.
- **Older sections** below describe the game as it was at each tag; files they name (for example `CHANGE-BRIEF.md`) are read at that tag, e.g. `git show a9:CHANGE-BRIEF.md`.

## Assignment 10 — final project, from brief to export

### What Assignment 10 added

- **Start menu** (`scenes/menu.tscn`, now the main scene): Start, Quit and the best time ("Best: 46.32 s" / "Best: none yet").
- **Pause menu** on the existing pause (Esc / P): Resume, Restart, Main menu. **VICTORY** now has Play again and Main menu buttons and shows "Time: 57.72 s / Best: 57.72 s / NEW BEST!".
- **Keyboard-only play:** Q / E turn the turret at 180°/s; the mouse still aims, and the last input wins. Every button has keyboard focus and an `accessibility_name`.
- **Persistence** (`scripts/save_store.gd`): the best round time in `user://save.json` (`{"version": 1, "best_time_s": …}`). Version is read first; the whole file is validated before anything changes; a newer file is never overwritten; writes go to a temp file, then a rename; any failure warns and the game keeps playing. Tests never touch the real save.
- **Respawn fixes** found by playing: no respawn while paused, no respawn message over VICTORY or over PAUSED. Each has a test that failed before its fix.
- **Export:** Windows Desktop preset (`export_presets.cfg`), release build exported and played on my machine.
- **Records:** [CHANGE-BRIEF](CHANGE-BRIEF.md) (revisions R1–R6) · [TEST-REPORT](TEST-REPORT.md) · [GDD](GDD.md) (four status labels) · [PITCH-LEDGER](PITCH-LEDGER.md) · [PERFORMANCE](PERFORMANCE.md) · [FRICTIONAL](FRICTIONAL.md) · [SOURCES](SOURCES.md) · [HANDOFF](HANDOFF.md) · evidence in `evidence/a10/` · prompts and transcripts in `prompts/a10/`.

### Play (Windows, Git Bash, repo root)

```bash
export GODOT="/d/CSYE7270/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe"   # your own path
bash scripts/import-game.sh        # once after cloning (uses $GODOT)
"$GODOT" --path .                  # the game, from the start menu
```

### Check (one command)

```bash
bash scripts/run-a10-checks.sh     # every A10 test at 30/60/144, save tests, 12 A9 AI tests, 21-run baseline
                                   # last line must be "OVERALL: CLEAN"
bash scripts/import-teach.sh       # then the teach checks, as in the A9 section below
```

Every Godot run in that script goes through `scripts/with-scratch.sh`, which points `APPDATA` at `../scratch-appdata`, so `user://` is never the real save folder (on Windows `user://` lives under `%APPDATA%`). Details and results: [TEST-REPORT](TEST-REPORT.md).

### Controls

| Key | Action |
|---|---|
| WASD / arrow keys | move |
| mouse, or Q / E | aim the turret |
| left mouse / Space | fire |
| Esc / P | pause menu |
| Up / Down, Enter / Space | choose and press menu buttons |
| M / N | mute music / sound effects |
| R | play again after victory |

### Save file

`%APPDATA%\Godot\app_userdata\walker-TANK\save.json` (the editor run and the exported build share it). Delete it to reset the best time.

<a id="export-a10"></a>
### Export

Windows Desktop, Forward+ (no renderer switch). With the Godot 4.7.2 Windows x86_64 templates installed:

```bash
"$GODOT" --headless --path . --export-release "Windows Desktop" build/walker-TANK.exe
```

**State: export-ready on my machine only** (Windows 11, i7-12700H, RTX 3060 Laptop GPU); not run on a second machine. Without templates the same command fails and `--export-pack` still works; logs, the pack listing, SHA-256 and the editor-vs-export notes are in `evidence/a10/export/`. `build/` is not in Git. **Export package:** `walker-TANK-a10-windows.zip` (the .exe and .pck, 43.6 MB) · [https://drive.google.com/file/d/1inub60zXjSI09xP5b3FDxlZFWj1sUnqO/view?usp=sharing](https://drive.google.com/file/d/1inub60zXjSI09xP5b3FDxlZFWj1sUnqO/view?usp=sharing) · SHA-256 `8b36802c0fdbcfbdc428000c286193d689f09a727a841fd5130d6b891bf53869`; inside, `walker-TANK.exe` `4a9eaded…5668` and `walker-TANK.pck` `c72e2b02…ed19` (full hashes in `evidence/a10/export/07-build-sha256.txt`).

### Known limitations (A10)

- **Spawn camping:** when YunqiZ dies at or near the spawn, his killer can be in range and attacking on his first tick back; 1.0 s of invulnerability is the only protection. Measured, not fixed (CHANGE-BRIEF R3).
- **Sprite overlap:** enemy tanks can be drawn over each other (88.5 px sprites, 33.2 px collision circles); visual only.
- **No lose state:** YunqiZ respawns forever, so there is no lose screen (a design decision; PITCH-LEDGER item 1).
- **Accept guard:** VICTORY and the pause menu ignore an Enter / Space press that began before they opened. No test or playtest shows it is needed.
- **Not tested:** see TEST-REPORT section 11 (Quit, the R key, the 0.8 s reload, the cracked cover stage, 60 FPS at 1920×1080, a second machine).
- One level and one enemy type: most of the [GDD](GDD.md) is **proposed**.

### License

Code: MIT ([LICENSE](LICENSE)). The teaching projects in `teach/` are MIT too (`teach/LICENSE`). Art, audio and textures are not covered by the MIT licence: each keeps the terms of the model or source that made it, listed in [SOURCES](SOURCES.md) and [effects/textures/CREDITS.md](effects/textures/CREDITS.md).

### Films (A10)

- **godot-walkthrough** (gameplay): [https://drive.google.com/file/d/1WclQCyBYfazZWkW41P3d-i6AYHxl3uJw/view?usp=sharing](https://drive.google.com/file/d/1WclQCyBYfazZWkW41P3d-i6AYHxl3uJw/view?usp=sharing) · `walker-tank-a10-walkthrough.mp4`, 4:34, 3840×2160 · SHA-256 `a1f1764faa164e9ae49ae2e3e8bc2640f8756edd259c02c51d02d02d794b43e2` · records in `youtube/walker-tank-a10-walkthrough/`
- **godot-gdd** (the GDD with status labels, the pitch ledger, the export evidence, the five capacities): [https://drive.google.com/file/d/16840xdjIxGBJtgbOWup0OOmmQaIKmgBA/view?usp=sharing](https://drive.google.com/file/d/16840xdjIxGBJtgbOWup0OOmmQaIKmgBA/view?usp=sharing) · `walker-tank-a10-gdd.mp4`, 8:18, 3840×2160 · SHA-256 `3c49fdf005d5ace60ed40da7d4a010c7f69dd6a9eb3af8b5f2e08d8afde023ca` · records in `youtube/walker-tank-a10-gdd/`

## Assignment 9 — teaching an enemy-tank state machine

### What Assignment 9 added

- **Enemy tank FSM** (`scripts/ai/enemy_fsm.gd`, called from `scripts/enemy.gd` `_think()` after the old guard): four states — `PATROL`, `CHASE`, `ATTACK`, `TAKE_COVER` — chosen from a priority table on a 0.1 s decision clock accumulated from physics `delta`; hysteresis (sight 420/480 px, attack 300/340 px); 2.0 s `LOSE_TIME`; cover on the far side of the nearest standing wall; a detour round a wall's end for tanks blocked against it (from my playtest, rule R11). It replaces the old random wander that aimed through walls.
- **Determinism for tests:** `rng_seed` per enemy, `ai_seed` in `main.gd` (`-1` keeps the game random).
- **Debug view:** `scripts/ai/ai_debug_draw.gd`, toggled with **F3** (see below).
- **Second scenario:** `scenes/ai_cover_yard.tscn` (one enemy, three walls), through layout exports in `main.gd`; `main.tscn` is unchanged.
- **Tests:** 12 AI test files in `tests/test_ai_*.gd` (pin, R1–R8, F2 hysteresis, debug view, R11), `tests/cost_ai.gd`, `scripts/run-baseline.sh` (the 21 earlier runs), `scripts/mutate_ai.sh` (9 deliberate FSM mutations, all caught).
- **Teaching package** in `teach/` (MIT licence): `starter/` and `solution/` (standalone Godot projects, greybox only), three exercise checks, `TUTORIAL.md`, `DEBUGGING.md`, `REPORT.md`.
- **Records:** `CHANGE-BRIEF.md` at tag a9 (`git show a9:CHANGE-BRIEF.md`, revisions R1–R6), [docs/a9/TEST-REPORT.md](docs/a9/TEST-REPORT.md), `FRICTIONAL.md`, `SOURCES.md`, prompts and session results in `prompts/a9/`.

### Run (Windows, Git Bash, repo root)

```bash
export GODOT="/d/CSYE7270/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe"   # your own path
"$GODOT" --headless --path . --import            # once after cloning
"$GODOT" --path .                                # the game (scenes/main.tscn)
"$GODOT" --path . res://scenes/ai_cover_yard.tscn   # the second scenario
```

Checks:

```bash
bash scripts/run-baseline.sh                                  # 21 earlier runs, compared with logs/a9-baseline.txt
for t in pin r1_notice r2_wall r3_attack r4_lose r5_cover r6_wall_loss r7_stop r8_determinism f2_hysteresis debug r11_unstick; do
  for fps in 30 60 144; do bash scripts/run-test.sh test_ai_$t.gd $fps > /dev/null; echo "$t @ $fps: exit=$?"; done
done
bash scripts/run-test.sh cost_ai.gd 60 300                    # cost, worst case (brief R4)
bash scripts/import-teach.sh                                  # teaching projects, once
GODOT_PROJECT=teach/solution bash scripts/run-test.sh check_e1_can_see.gd 60   # must PASS (also e2, e3)
GODOT_PROJECT=teach/starter  bash scripts/run-test.sh check_e1_can_see.gd 60   # must FAIL on an assertion
```

### Controls

As before: WASD / arrows move, mouse aims, left mouse / Space fires, Esc / P pauses, M / N mute music / SFX, R restarts after victory.

**Vsync debug key: F9**, in `previews/price_scene.tscn` only. It is used for the FPS comparison; the game itself has no such key. Keys 0–3 switch that scene's price modes.

- **F3:** toggle the AI debug view.

### Debug view (F3)

Off at start. For each enemy: its state name; the 420 px sight and 300 px attack circles; a line to YunqiZ, green when the tank sees him and red when a wall blocks the ray; a cross at the chosen cover point in `TAKE_COVER`. It only reads enemy state (`tests/test_ai_debug.gd`).

### Known limitations (A9)

- No pathfinding: the detour goes round one wall's end.
- Sight is a single ray to YunqiZ's centre, thinner than a tank.
- Cost measured headless on one machine (i7-12700H): 0.0143 ms per enemy per physics tick at 12 enemies; debug-view and GPU cost not measured.
- **No tryout took place;** the tutorial's effectiveness is a prediction (`teach/REPORT.md`).
- The Challenge in the tutorial is not checked headlessly.
- `scripts/run-test.sh` defaults to my Godot path; set `GODOT` on another machine.

### Film (A9)

- **Watch:** [Google Drive](https://drive.google.com/file/d/1Qnj3EPgUdQTC7otHo0eOAaJNeFz4ULRG/view?usp=sharing) — `walker-tank-a9-fsm.mp4`
- **Length / size:** 7:30 (449.93 s), 3840×2160 landscape, 30 fps
- **SHA-256:** `3f869e03dabe526197721384733152f98ec5ee3224fa6102c6db3844fc9bd0ea`
- **Revision shown:** `bb15755` (game source last changed at `373d2bc`; later commits add documentation, prompts and film records only).
- The MP4 is kept out of Git. Records: `youtube/walker-tank-a9-fsm/` (BUILD-LOG, FACTCHECK, beat sheet, coverage, QC); prompts: `prompts/a9/film-prompt.md`, `prompts/a9/film-fix-1.md`.

## Assignment 6 — particle effects

### What Assignment 6 added

- **Effect A, cover hit burst:** `effects/cover_hit_burst.tscn` — three CPUParticles2D (Flash, Debris, Dust).
  - It fires on every cover hit at the shell's contact point (`cover.gd` line 40 → `main.gd` `spawn_cover_burst()`).
  - Each hit makes a new instance in `World/FX` (overlap rule).
  - It replaces the old debris, which appeared at the cover's centre and fell down the screen.
- **Effect B, damage smoke:** `effects/damage_smoke.tscn` — one GPUParticles2D with turbulence.
  - `amount_ratio` follows health from 60 % down, and a wreck smokes at 1.0 (`effects/damage_smoke.gd` `follow()`, called from `tank.gd`).
  - It replaces the old untextured smoke.
- **Tuning:** Effect A r1 (Debris colour ramp) and Effect B r1 (initial velocity), both kept. See [TUNING.md](TUNING.md).
- **Tests:** config and state tests for both effects; `tests/probe_particle_props.gd`; `tests/price_measure.gd` (prices). The generated process shader is `shaders/particles_generated.gdshader`.
- **Documents:** [CHANGE-BRIEF](CHANGE-BRIEF.md) · [TUNING](TUNING.md) · [TEST-REPORT](docs/a6/TEST-REPORT-a6.md) · [LANGUAGE-NOTES](LANGUAGE-NOTES.md) · [FRICTIONAL](FRICTIONAL.md) · [SOURCES](SOURCES.md) · [CLAUDE.md](CLAUDE.md) · texture credits [effects/textures/CREDITS.md](effects/textures/CREDITS.md). Prompts and transcripts: `prompts/a6/`. Strips: `captures/`.

### Run (Windows, Git Bash, repo root)

```bash
GODOT="/d/CSYE7270/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe"
"$GODOT" --headless --path . --import          # once after cloning
"$GODOT" --path .                              # the game
"$GODOT" --path . res://previews/cover_hit_burst_preview.tscn
"$GODOT" --path . res://previews/damage_smoke_preview.tscn
"$GODOT" --path . res://previews/price_scene.tscn   # keys 0-3 modes, F9 vsync
```

**Tests**, run through the wrapper one per call (`scripts/run-test.sh <file> <fps|realtime> [timeout]`):

```bash
bash scripts/run-test.sh test_hit_flash.gd 30      # also 60, 144: 50 each
bash scripts/run-test.sh test_materials.gd 60      # 76
bash scripts/run-test.sh check_tools_parse.gd 60   # 9
bash scripts/run-test.sh check_a3_assets.gd 60     # 18
bash scripts/run-test.sh test_sound_triggers.gd 60 # 8
bash scripts/run-test.sh test_cover_hit_burst_config.gd 60   # 128
bash scripts/run-test.sh test_cover_hit_burst_state.gd 60    # 82 (also 30, 144)
bash scripts/run-test.sh test_damage_smoke_config.gd 60      # 76
bash scripts/run-test.sh test_damage_smoke_state.gd 60       # 81 (also 30, 144)
bash scripts/run-test.sh price_measure.gd realtime 300       # prices (headless CPU)
```

### Controls

As before: WASD / arrows move, mouse aims, left mouse / Space fires, Esc / P pauses, M / N mute music / SFX, R restarts after victory.

**Vsync debug key: F9**, in `previews/price_scene.tscn` only. It is used for the FPS comparison; the game itself has no such key. Keys 0–3 switch that scene's price modes.

### Known limitations (A6)

- Effect B's dark base colour has about the ground's value, so its dark-to-light change cannot be seen.
- In still frames, B's smoke stays compact. Turbulence turns the velocity every step (generated shader, line 447), and this was not tuned further.
- Not checked by eye: A's direction back to the shooter, rapid repeats from several tanks in normal play, and B over brick.
- The GPU prices come from RenderingServer's measured GPU time in a windowed script run. I took only one Visual Profiler reading, without noting the mode.
- The leak messages at exit vary from run to run.
- With vsync off (F9) the window still shows 143 FPS in every mode, so an FPS comparison is capped on this laptop.

### Film (A6)

- **Watch:** [Google Drive](https://drive.google.com/file/d/17FPpv-BgvUWHX_sF8Ta0uIyBvPPly2C4/view?usp=drive_link) — `claude-liam-walker-tank-a6-particles.mp4`
- **Length / size:** 3:30 (210.33 s), 3840×2160 landscape, 30 fps
- **SHA-256:** `42e9e9074983ac15453db15f2a8d15047bc123ff0d8e859f3c1aad371a2670d4`
- **Revision shown:** repo `41a6b8b` (game source last changed at `96d38be`). The final submission commit adds only film records and docs.
- The MP4 is kept out of GitHub. The film's records (BUILD-LOG, FACTCHECK, beat sheet, QC, evidence) are in `youtube/claude-liam-walker-tank-a6-particles/`; the prompt is `prompts/a6/film-prompt.txt`, and a labelled transcript excerpt is `prompts/a6/film-session.excerpt.jsonl`.

---


A tank-battle game in Godot: you drive **YunqiZ** through a ruined brick battlefield and destroy three enemy tanks.

- **Starting point:** my own Assignment 2 game and Assignment 3 3D asset room in this repository (A5 baseline commit `c4a1f84`). See [SOURCES.md](SOURCES.md).
- **Engine:** Godot 4.7.2 stable. **Renderer:** Forward+ (engine default; `project.godot` sets no renderer). 2D: 1280×720, stretch `canvas_items`, no `hdr_2d`.
- **Film (Assignment 5):** see [Film](#film) below.

## Assignment 5 — hit flash shader and brick surface materials

### What Assignment 5 added

- **Hit flash on YunqiZ (2D):** `shaders/hit_flash.gdshader` (`canvas_item`, hand-written by me) mixes the sprite colour toward red: `mix(COLOR.rgb, flash_color.rgb, hit_amount * flash_strength)`. `scripts/hit_flash_driver.gd`, attached by one line in `scripts/main.gd`, puts one shared ShaderMaterial on YunqiZ's hull and turret.
  - On `damaged` it sets `hit_amount` to 1.0, then fades it to 0.0 over 0.5 s of game time.
  - A new hit restarts the fade. Pause holds it. Death and respawn clear it.
  - Enemies have no material. The existing white `_flash()` is unchanged.
- **Brick materials (3D):** `shaders/brick_surface.gdshader` (`spatial`, hand-written by me). It projects the Poly Haven red_bricks_04 colour and roughness maps from object-space position, because `cover_wall.glb` has no UVs. Uniforms: `albedo_tint`, `brightness`, `roughness_scale`, `uv_scale`.
  - Two materials share it: `materials/cover_wall_intact.tres` on `CoverWall` (through the importer's Use External on `M_Brick`) and `materials/cover_wall_damaged.tres` on a new `CoverWall2` (surface override).
- **Hint experiment:** `scenes/hint_experiment.tscn` with `shaders/hint_experiment.gdshader`. It shows the same 3×1 grey PNG (64/128/192, `tools/make_hint_png.gd`) through a sampler with `source_color` (Quad A) and one without (Quad B).
- **Generated shader for comparison:** `shaders/standard_generated.gdshader` (Godot's *Convert to ShaderMaterial* in `scenes/scratch_standard.tscn`; not used by the game).
- **Tests:** `tests/test_hit_flash.gd`, `tests/test_materials.gd`, `tests/check_tools_parse.gd`. **Capture tools:** `tools/capture_hit_flash.gd`, `tools/capture_hint.gd`, `tools/capture_materials.gd`.
- **Documents:** [CHANGE-BRIEF](CHANGE-BRIEF.md) (with Revisions) · [TEST-REPORT](docs/a5/TEST-REPORT.md) · [MATERIALS](MATERIALS.md) · [LANGUAGE-NOTES](LANGUAGE-NOTES.md) · [FRICTIONAL](FRICTIONAL.md) · [SOURCES](SOURCES.md) · [CLAUDE.md](CLAUDE.md). Evidence: `logs/`, `docs/a5/`.

### Film

- **Watch:** [Google Drive](https://drive.google.com/file/d/13CpPJOGbfbvrYQpmlH9hzfpWRgdgEh8Z/view?usp=drive_link) — `claude-liam-walker-tank-a5-shaders.mp4`
- **Length / size:** 3:05, 3840×2160 landscape
- **SHA-256:** `0e13fc655269689d179f19adf2a869a57c950927165d3c85a1fb14206a2d2a7c`
- **Game-source revision shown:** `561d47d`
- The MP4 is kept out of GitHub. The film's records (build log, fact check, beat sheet, QC) are in `youtube/claude-liam-walker-tank-a5-shaders/`.

### Run (Windows, Git Bash, from the repo root)

```bash
GODOT="/d/CSYE7270/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe"   # as in scripts/run-test.sh line 5

# Import once after cloning
"$GODOT" --headless --path . --import

# The game (main scene, scenes/main.tscn); or open the project in the editor and press F5
"$GODOT" --path .

# The 3D asset room with the two brick walls; or open the scene in the editor and press F6
"$GODOT" --path . res://scenes/asset_room_3d.tscn

# The hint experiment
"$GODOT" --path . res://scenes/hint_experiment.tscn
```

**Tests**, always through the wrapper, one per call. The wrapper runs headless with `--fixed-fps`, a 120 s timeout, and a log in `logs/<name>_<fps>fps.log`. It exits 1 on any FAIL or on `SHADER ERROR` / `SCRIPT ERROR`.

```bash
bash scripts/run-test.sh test_hit_flash.gd 30
bash scripts/run-test.sh test_hit_flash.gd 60
bash scripts/run-test.sh test_hit_flash.gd 144
bash scripts/run-test.sh test_materials.gd 60
bash scripts/run-test.sh check_tools_parse.gd 60
bash scripts/run-test.sh check_a3_assets.gd 60
bash scripts/run-test.sh test_sound_triggers.gd 60
```

Results at `3d48047`: 50/50 at each rate, 76/76, 9/9, 18/18, 8/8, all exit 0 ([TEST-REPORT](docs/a5/TEST-REPORT.md)).

**Capture tools.** These need a real window, because headless draws nothing. Output goes to `docs/a5/captures/`.

```bash
"$GODOT" --path . --resolution 1280x720 --script res://tools/capture_hit_flash.gd
"$GODOT" --path . --resolution 1280x720 --script res://tools/capture_hint.gd
"$GODOT" --path . --resolution 1280x720 --script res://tools/capture_materials.gd
# optional: prefix every file, e.g. after a temporary shader edit
"$GODOT" --path . --resolution 1280x720 --script res://tools/capture_materials.gd -- --tag=shader_edit
```

The game and the two scenes can also be opened in the editor. The command-line scene runs above follow Godot's standard CLI and were not themselves recorded in my notes.

### Controls

Unchanged from Assignment 2 (table below): WASD / arrows move, mouse aims, left mouse / Space fires, Esc / P pauses, M / N mute music / SFX, R restarts after victory.

### Known limitations (A5, from my notes)

- The existing white `_flash()` still runs (the test sees modulate 2.2), but in play it is visually masked by the red at the moment of the hit.
- The pause rule (fade holds while paused) has only the headless check. I could not press Esc within 0.5 s.
- `reset_full()` on a living tank mid-fade would not clear the fade. The game only calls it after death.
- My named pixel P1 is covered by the turret. The brief's hull prediction does not apply there, and a recomputed turret value is in the brief's Revisions. P2 matched exactly.
- No game material uses a normal map. `red_bricks_04_nor_gl_1k.png` is only in the Step 4 scratch material, so the normal-map check is not applicable.
- The interface-sweep looks (wash-out, gloss, brick size) are recorded mostly as numbers. Several are still to confirm by eye.
- The helper bash/python scripts I ran were written by Claude chat and are not in the repo.

---

## Assignment 3

Assignment 3 adds a 3D asset room to this repository; the 2D game from Assignment 2 (below) is unchanged.

- **3D asset room:** `scenes/asset_room_3d.tscn` puts the three assets next to a grey 6.0 × 1.6 × 3.4 m box that stands in for the YunqiZ hull, under one light.
- **Three assets**, built from Blender cubes, 36 triangles each, exported to `assets/models/`:
  - `cover_wall` — broken brick cover wall, 4.0 × 1.0 × 1.8 m (includes one hand edit of my own)
  - `ammo_crate` — olive crate with an off-white stripe, 1.24 × 0.84 × 0.71 m
  - `tank_hedgehog` — three crossed steel beams, 1.794 × 1.794 × 1.400 m
- **Build and export scripts:** `tools/blender/build_cover_wall.py`, `build_ammo_crate.py`, `build_tank_hedgehog.py` rebuild each asset from nothing and check it; `tools/blender/export_glb.py` exports a `.blend` to `.glb`.
- **Headless check:** `tests/check_a3_assets.gd` measures each `.glb` in Godot (size, lowest Y, root scale, height axis): 18 / 18 PASS.
- **Final film:** [Watch on Google Drive](https://drive.google.com/file/d/1tCX0BUF_Jx4Uj2bW2vaNanxA3WYCKaQn/view?usp=drive_link) — `claude-liam-walker-tank-a3-assets.mp4` (3840×2160 landscape, 3:39), SHA-256 `b91f985d83d7ffed36f941aef078ee3efa676d958c6f58b1ad84931d95c98d8c`. It shows game-source revision `9baa12c`. Its beat sheet, script and evidence are in `youtube/claude-liam-walker-tank-a3-assets/`; the MP4 itself is not in Git.

**Versions:** Godot 4.7.2 · Blender 5.2.2 LTS · MCP for Blender add-on 1.8 (protocol 13) · Claude Code 2.1.299 (Opus 5.5) · Windows 11.

### Rebuild, export, import, check (Windows, Git Bash, from the repo root)

```bash
# Rebuild one asset from scratch in background Blender and check it (exit 0 = pass)
"/d/blender/blender.exe" -b --factory-startup --python-exit-code 1 --python tools/blender/build_cover_wall.py
# (same for build_ammo_crate.py and build_tank_hedgehog.py)

# Export one .blend to .glb (one asset per call)
"/d/blender/blender.exe" -b --factory-startup --python-exit-code 1 design/blender/cover_wall.blend --python tools/blender/export_glb.py -- assets/models/cover_wall.glb

# Godot: import, then the headless asset check (exit 0 = all pass, 1 = any FAIL, 124 = time limit hit)
GODOT="/d/CSYE7270/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe"
"$GODOT" --headless --path . --import
timeout 120 "$GODOT" --headless --path . --script res://tests/check_a3_assets.gd --fixed-fps 60
```

`timeout` is Git Bash's GNU `timeout`; Windows' own `timeout.exe` only waits and does not stop a program. To look at the assets, open the project in Godot 4.7 and open **`scenes/asset_room_3d.tscn`**.

### Known limitations (A3)

- The Blender build scripts check material slot names, not colour values, and say nothing about the asset after export.
- The Godot check measures each `.glb` on its own at the origin. It does not check the copies placed in `asset_room_3d.tscn`, colours, lighting, shadows or whether the shapes read correctly; I checked those by eye in the editor.
- With one light and no ambient fill, faces turned away from the light are very dark; how the colours look under the game's real lighting is not tested.
- Each asset is overlapping boxes, so hidden inside faces still count towards the 36 triangles.
- tank_hedgehog's "apply rotation" build step had no real rotation to apply (already baked during the join), so that step is untested.
- ammo_crate is 1.24 × 0.84 × 0.71 m, not the brief's 1.2 × 0.8 × 0.7, because the lid overhang and stripe were left out of the brief; it is inside the ±0.1 m tolerance.
- The cover_wall hand edit overshoots by 0.032 mm, inside the build check's 0.1 mm tolerance.
- The film shows my Blender session as my own screenshots (stills), not a screen recording, and the Godot scene with a static camera.
- The film shows Claude's plan and report but not the text of my prompt (my screenshots do not include it). In its last second the toolkit's locked outro mascot overlaps the @NikBearBrown handle.

Full details: [TEST-REPORT](docs/a5/TEST-REPORT.md) · [BLENDER-NOTES](BLENDER-NOTES.md) · [CHANGE-BRIEF](CHANGE-BRIEF.md) · [FRICTIONAL](FRICTIONAL.md) · [SOURCES](SOURCES.md). The Assignment 2 test report is in [docs/a2/TEST-REPORT.md](docs/a2/TEST-REPORT.md).

---

## Assignment 2

A tank-battle asset slice for CSYE7270 Assignment 2. You drive **YunqiZ**, a worn olive tank with a dozer blade and a white identification stripe, through a ruined brick battlefield: hide behind cover that breaks under fire, pick your moment, and destroy all three enemy tanks.

- **Started from:** an empty Godot 4 project (see [SOURCES.md](SOURCES.md)).
- **Engine:** Godot 4.7.2 stable.
- **Film:** [Watch on Google Drive](https://drive.google.com/file/d/1wZdhVj9YaA1GIYIu9yU09Xp2JRoVltxk/view?usp=drive_link) — `claude-liam-walker-tank-gamedev.mp4` (3840×2160 landscape), SHA-256 `b13a75400f8405be572142c3ab1c4565d49f980c2c82b4a6851c6b8d074fd150`

## Run

1. Open Godot 4.7, **Import** → select `project.godot` in this folder → open.
2. Press **F5**.

Automated sound-trigger check (after opening the project once so assets are imported):

```bash
godot --headless --path . -s res://tests/test_sound_triggers.gd
```

## Controls

| Input | Action |
|---|---|
| WASD / arrow keys | Move (the hull faces the movement direction) |
| Mouse | Aim the turret (moving the mouse gives the aim back to the mouse) |
| Q / E | Turn the turret left / right (180° per second; keyboard-only aim) |
| Left mouse button / Space | Fire (0.8 s reload) |
| Esc / P | Pause |
| **M** | Mute / unmute music |
| **N** | Mute / unmute sound effects |
| R | Play again after victory |

Music and sound are also toggled with the buttons at the top right.

## What the slice demonstrates

- **Character:** YunqiZ in 8 facings (5 generated with SDXL img2img, 3 mirrored), hull and turret as separate sprites, idle and moving states, recoil, hit flash, smoke at ≤60% health and fire at ≤30%, destruction.
- **Environment:** a generated ground tile and brick cover in three generated stages (intact, cracked after 2 hits, broken after 4 hits; broken cover no longer blocks).
- **Sound:** five generated sound effects on real events — fire, cover hit, YunqiZ hit, explosion, victory — each once per event.
- **Music:** a generated 8-bar loop at 70 BPM; pauses with the game, cuts on failure, restarts on respawn, stops at victory.
- **Loop:** three enemy tanks that move and fire back; respawn at the spawn point with destroyed enemies staying destroyed; victory screen.

## Known limitations

- Enemy tanks are the YunqiZ sprites tinted grey, not separate designs.
- Muzzle flash, explosions, smoke and fire are code particles, not generated art.
- The opening top-down zoom (storyboard panel 1) and the low-angle victory illustration (panel 8) were not built.
- The up and right turrets have no commander cupola; the other three do.
- Cannon and explosion sounds are mostly low frequency and may be quiet on laptop speakers.
- The hull snaps between 8 facings and the turret could turn more responsively.

## Documents

[CONCEPT](CONCEPT.md) · [STORYBOARD](STORYBOARD.md) · [CHARACTER-SHEET](CHARACTER-SHEET.md) · [CHANGE-BRIEF](CHANGE-BRIEF.md) · [ASSET-LOG](ASSET-LOG.md) · [TEST-REPORT](docs/a2/TEST-REPORT.md) · [SOURCES](SOURCES.md) · [FRICTIONAL](FRICTIONAL.md)

## Assignment 7 — animation

- **Added:** two animation clips on every tank, each driven by `scripts/tank.gd`'s state machine.
  - `track_dust`, the **cycle**: a 4-cell dust sheet (`assets/game/fx/track_dust_sheet.png`, made by `tools/make_dust_sheet.gd`) on a Sprite2D frame track in `animations/motion_clips.tres`, played by `MotionAnim` while the tank moves; 10 fps, looping.
  - `shoot`, the **committing action**: a cutout rig (`Suspension`, the new parent of hull and turret) baked by `tools/bake_tank_clips.gd` into `animations/fire_clips.tres`, played by `FireAnim` on each shot; 30 fps, startup 1 / active 1 / recovery 3 frames. The shell, muzzle flash and fire sound now come on frame 1 (2 physics ticks after the press), with the aim captured on the press.
- **Preview:** `previews/shoot_preview.tscn` (4× zoom, scripted input) for Movie Maker frame strips.
- **Run:** open the project in Godot 4.7.2 and press F5, or `"$GODOT" --path .`. Controls are unchanged (move with the movement keys, aim with the mouse, fire with Space).
- **Tests (Git Bash, repository root):** `bash scripts/run-test.sh <test> <fps>` for `test_clip_readback.gd 60`, `test_anim_states.gd 30|60|144`, `test_anim_edges.gd 30|60|144`, `test_pins.gd 60`, and every earlier suite in its mode (CLAUDE.md). Results: `TEST-REPORT.md`; tuning: `TUNING.md`.
- **Known limitations:** with the reload forced to 0 (tests only), a shot starting as the previous one ends does not replay `shoot`; unreachable in play (reload 48 ticks, clip 10). The shell leaves 1 physics tick before the clip reaches its frame-1 dip (not visible at 30 fps). Interrupts per phase are covered by the edge tests and the film's scripted captures, not by hand-timed play.

### Film (A7)

- **Watch:** [Google Drive](https://drive.google.com/file/d/19WqKPNIB_HFk-KyG_Up_NBsERS6Orczf/view?usp=sharing) — `claude-liam-walker-tank-a7-animation.mp4`
- **Length / size:** 3:51 (230.87 s), 3840×2160 landscape, 30 fps, 40,340,374 bytes
- **SHA-256:** `11ec29ec023f1a55cd9971c324626f799d5395058627cfe2d8bac223bdaa026a`
- **Revision shown:** `4f88f1b`. Later commits add documentation and film records only.
- Records (no media): `youtube/claude-liam-walker-tank-a7-animation/`; prompt: `prompts/a7/film-prompt.txt`.
- **My check:** I watched the whole final film and listened to the narration: "视频没有问题" (the video has no problems).
