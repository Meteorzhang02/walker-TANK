# CAPTURE — walker-tank-a10-walkthrough

All gameplay in the film comes from two Godot Movie Maker takes of revision **8780c5d**, recorded 2026-12-18.

## Setup

- Source: `git archive 8780c5d` → `_scratch/src-8780c5d/` (imported headless once, `src-8780c5d.import.log`, exit 0).
  Capture copy `_scratch/cap-8780c5d/` = that copy plus `walkthrough/film_driver.gd` (from `scripts/film_driver.gd`),
  appended to `project.godot`: `[autoload] FilmDriver="*res://walkthrough/film_driver.gd"` and
  `[editor] movie_writer/mjpeg_quality=0.9`; `override.cfg` sets the window to 3840×2160. Nothing else differs from 8780c5d
  (`capture/source-manifest.txt` hashes every tracked file; build_id in `coverage.json`).
- Engine: `Godot_v4.7.2-stable_win64_console.exe` (4.7.2.stable.official.ed1daf0bf), Forward+, NVIDIA RTX 3060 Laptop GPU.
- Command (`scripts/capture.sh`): `APPDATA=D:/CSYE7270/assignment2/film-appdata <godot> --path <cap copy>
  --resolution 3840x2160 --write-movie capture/<take>.avi --fixed-fps 30 --quit-after 13500 -- --mode=<take> --log=...`
- **Every** Godot run of this film (import, pilots, takes, the driver parse check) had `APPDATA` pointing at
  `D:/CSYE7270/assignment2/film-appdata`. The round take emptied it first (`fresh`); the relaunch kept it (`keep`).
- Input: only `scripts/film_driver.gd`, via `Input.parse_input_event` (W A S D, Q E, Space, Esc, Enter, Up, Down, F3)
  and mouse motion with `warp_mouse`. No setup: enemies are not seeded or placed; the game starts at its own main
  scene `scenes/menu.tscn`. The driver reacts to what the game does (it reads tank states and positions to choose
  where to drive), the way a scripted bot would; it never changes game state. Labelled **scripted input — not a playtest**.

## Takes used

| Take | Frames | What happens | Result |
|---|---|---|---|
| `round` | 2391 (79.7 s), 3840×2160 | menu (Best: none yet) → round → first kill → F3 → AI scene (PATROL→CHASE→ATTACK, hide → PATROL, TAKE_COVER) → kill → death, pause, resume, respawn → VICTORY 50.35 s NEW BEST! → Main menu (Best: 50.35 s) → Quit | exit 0; `round-run.txt`; save.json `{"version":1,"best_time_s":50.35}` |
| `relaunch` | 202 (6.7 s), 3840×2160 | new process, same film-appdata: menu shows Best: 50.35 s → Quit | exit 0; `relaunch-run.txt` |

The driver asserts as it goes (menu text, focus, pause state, message hidden while paused, respawn timing, VICTORY
text, menu best after relaunch) and quits with code 3 on any failure; a take is used only if it exits 0.

## Attempts (all kept as logs)

The AI is not seeded, so a run can go wrong (YunqiZ destroyed while the AI scene is being filmed, or the damaged tank
never reaching cover). Such attempts were discarded and their logs kept:
- Loop 1 (untimed driver): attempts 1–7 failed, 8 passed → `capture/take1-untimed/` (round 46.45 s). **Rejected**: narration ran far
  longer than the action.
- Loop 2 (timed driver): attempts 1–6 failed, 7 passed → `capture/take2-timed/` (round 67.62 s). **Rejected**: the noticing
  tank went PATROL→ATTACK directly, so the film couldn't show PATROL→CHASE.
- Loop 3 (driver requires PATROL→CHASE): attempts 1–3 failed, **4 passed → used** (`capture/attempts/`, `capture/capture_all.log`).
- 720p pilots `capture/_pilot/` (p1, pl1–pl10) tuned the driver; none is in the film.

## Observation (not in the film)

In one discarded attempt the damaged tank moved back and forth about 113 px from its cover point (560,370) next to a wall and never settled.
This is the game's own behaviour at 8780c5d, seen once in scripted input; it is reported, not fixed (game repo read-only).
