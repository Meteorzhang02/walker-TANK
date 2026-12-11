# CAPTURE — how the gameplay was recorded

## Builds
- **bb15755** (HEAD at start of the run; shown on screen and in the outro). `build_id` = SHA-256 of
  `capture/source-manifest.txt` (sorted `sha256  path` of the 999 files of `git archive bb15755`) =
  `3c9098802a0d5bf62cd006555ecc0360f9662f2e3ebf1f351b58a6d26e73cec9`.
- **tag a8 = 13f70c2** (the old enemy, B07) and **c1606ca** (before the R11 fix, B12): comparison takes, each from its
  own `git archive`. They are listed in `coverage.json` under `comparison_takes_outside_contract`, because the
  checker requires one build for its contract.
- Engine `Godot_v4.7.2-stable_win64_console.exe --version` → `4.7.2.stable.official.ed1daf0bf`, Vulkan Forward+,
  NVIDIA GeForce RTX 3060 Laptop GPU, Windows 11.
- The walker-TANK repository was not modified. Every Godot run used a scratch copy under `_scratch/` (git-ignored).

## Capture copies (`_scratch/cap-<rev>`)
Byte-identical to `git archive <rev>` except: `project.godot` gains `[autoload] FilmDriver="*res://walkthrough/film_driver.gd"`
and `[editor] movie_writer/mjpeg_quality=0.95`; `walkthrough/film_driver.gd` (= `scripts/film_driver.gd`,
sha256 `dd84cef6…` for the five bb15755/c1606ca takes; the a8 take used the final version `7b22424f…`, which differs only in the a8 mode: it fails on any death of YunqiZ and parks for 9.5 s); for 4K takes an `override.cfg` sets
`window_width_override=3840`, `window_height_override=2160` (logical canvas stays 1280×720 under `canvas_items`, rendered ×3).
Runner: `scripts/capture.sh` (Movie Maker, `--write-movie <take>.avi --fixed-fps 30`, AVI/MJPEG). Movie Maker is offline
rendering: it says nothing about real-time FPS. 720p pilots in `capture/_pilot/` are not used in the film.

## Input: scripted, not a human playtest
`film_driver.gd` writes only input during play (`Input.action_press/release` on move_*/fire, one F3 key event = the
game's own `debug_ai` action, `Viewport.warp_mouse` for aim). Before the first physics tick it may do **labelled setup**,
copied from the AI tests: `main.ai_seed` (all bb15755/c1606ca takes); start positions + a zero patrol box for tank 0
(`stuck_*`, as `tests/test_ai_r11_unstick.gd` "R11 yard CHASE"; `hyst`, as `tests/test_ai_f2_hysteresis.gd` case A) and
`target = null` for tanks 1–2 (`hyst`, as that test). It reads state/positions to decide when to press and draws its
own readout panel ("film driver readout · reads game state only"). Every take ends in its own assertion; failures
exit 3 and were discarded (seed searches in `capture/*search*.log`, `capture/capture_all.log`).
Timing arguments (`--intro/--hold/--after/--watch`) only change how long YunqiZ waits, so the action lands on the
narration. Takes are not bit-repeatable between runs (aim goes through the mouse at 4K), so every claim was read
from the final take's own log, not from a pilot.

## The six takes (3840×2160, 30 fps; game audio muted, the narration is the only sound)
| take | revision | scene | seed / args | frames | assertion | sha256 (avi) |
|---|---|---|---|---|---|---|
| a8 | 13f70c2 | main.tscn | unseeded (old game randomizes); retried until YunqiZ was never destroyed | 373 | ok, never destroyed | 052f7e03fb7074841a0ff6dfbf7c24e0aeb6b9209255eb0d05fee949bb084202 |
| s1 | bb15755 | main.tscn | 104; --intro=9.5 --hold=3.0 --after=5.5 | 676 | tank 1 back to PATROL | 09be22f5ea84ae5b648baf35c5502d71e5cb8ae95d6e3f9cfbdd1dbe4de2ab2b |
| s2 | bb15755 | ai_cover_yard.tscn | 202; --watch=8.0 | 725 | TAKE_COVER with a new cover | 5c6525c20b4cb737705aeb686ea1d3b72c29166dbcc722b22a34c0a6c3dcaf97 |
| stuck_before | c1606ca | ai_cover_yard.tscn | 9154 | 391 | longest blocked 513 ticks | 8a71fefd004d70237298bd4418785c7040ca7c105260e8cd9366cd958ee812b5 |
| stuck_after | bb15755 | ai_cover_yard.tscn | 9154 | 391 | longest blocked 2 ticks | 6ba3ccd0171f4dce8f9b06adbc7b3450d64e98a83f682687ea0454aa5e842309 |
| hyst | bb15755 | main.tscn | 9108; --intro=3.0 | 335 | ATTACK held, parked 306.7 px | 75a3ef0ea3d769c8e71a8e133c28e59eed8bd98b9aa2c4a43b86d3a0c0c598d0 |

Input logs: `capture/<take>-inputs.jsonl` (frame = `Engine.get_frames_drawn()` = movie frame).

## What each log shows (frames at 30 fps)
- **a8**: YunqiZ parks behind the wall at (320, 480) from frame 87; `a8_aim` samples every second (frames 117–357): every
  sample with line of sight BLOCKED has the turret 0–2° off YunqiZ (frames 117–267). An earlier a8 take in which YunqiZ
  was destroyed and respawned mid-window was caught on review of the first master and replaced (kept as
  `_scratch/a8_died_take.avi`); 23 later a8 takes were destroyed before the end and discarded.
- **s1**: tank 1 PATROL→CHASE at 414 px (frame 318), CHASE→ATTACK at 296 px (369), fires in ATTACK (400); hide (418);
  tank 1 loses sight (453) and is PATROL at 510 (1.9 s). Tank 2 notices from another side (465), ATTACK (519), fires.
- **s2**: hits 75→50 (122), 50→25 (144); TAKE_COVER (147); at the cross (211); wall stage 1 (495), stage 2 (544); the
  tank keeps TAKE_COVER with the next wall's point to the end.
- **stuck_before** (c1606ca): CHASE from frame 3, stuck on the wall's end; its own shells crack the wall (156) and break it
  (282), after which it is free — B12 uses frames 0–269 only.
- **stuck_after** (bb15755): CHASE, detour round the end, ATTACK at frame 54; longest blocked run 2 ticks.
- **hyst**: CHASE (frame ~111), ATTACK at 294 px, parks at 306.7 px (frame 124) and stays ATTACK to the end.

## Windows used by each beat
`clips.json` (written by `scripts/make_media.py`) lists take, start frame, length and held frames per beat. Frames are
in order at normal speed, never retimed. B09 continues B08's take and ends with **80 held frames (2.7 s)**, and B07 with **12 held frames (0.4 s)**, both labelled
**HELD LAST FRAME**. B15, B21 and B23 re-use frames of B10's / B12's takes and are labelled **REPLAY**.
