# SOURCES — walker-tank-a10-gdd (film 2)

## Facts

Every claim comes from these files of the walker-TANK repository (read at HEAD f4ac869; the game source shown is
8780c5d) or from film 1's captures. Hashed copies are in `evidence/` and listed in `gdd-evidence.json`.

- `GDD.md` (status at a10; SHA-256 in `gdd-evidence.json`)
- `PITCH-LEDGER.md`
- `CHANGE-BRIEF.md` (section 1, section 3, section 5, revisions R1–R6)
- `TEST-REPORT.md` (sections 3, 4, 5, 7, 8, 11)
- `PERFORMANCE.md`
- `FRICTIONAL.md` (Assignment 10; "The five Supervisory Capacities (A10)"; "Films (A10)")
- `SOURCES.md` (A10; LABOR SEPARATION DISCLOSURE)
- `README.md` (read for context; no claim depends on it alone)
- `evidence/a10/`: `appdata-backstop.txt`; `export/01-preset-no-templates.png`, `02-export-pack.log`,
  `03a-pack-listing-first.txt`, `03b-pack-listing-final.txt`, `04-export-release-no-templates.log`,
  `06-export-release.log`, `07-build-sha256.txt`, `08-exported-menu-best.png`, `EDITOR-VS-EXPORT.md`
- Code and tests at 8780c5d (`git show`): `scripts/tank.gd`, `scripts/cover.gd`, `scripts/main.gd`,
  `scripts/ai/enemy_fsm.gd`, `tests/test_ai_r2_wall.gd`, `tests/test_pause.gd`, `tests/test_save_store.gd`,
  `tests/test_keyboard_aim.gd`, `tests/test_respawn_rules.gd`, `tests/test_respawn_message.gd`
- Commits named on screen (all exist in `git log`): bf5d186, f771145, 4d57de2, 3b4833b, 1d29490, 3ad7d7a, 8c4b097,
  490370e, 2824fd7, d605695, 67162a9

## Footage

Film 1 (`../walker-tank-a10-walkthrough/`), takes `capture/round.avi` and `capture/relaunch.avi`: Godot 4.7.2 Movie
Maker, 3840×2160, 30 fps, of a `git archive 8780c5d` scratch copy with `APPDATA` = `film-appdata`, input only by film
1's `scripts/film_driver.gd` (scripted input — not a playtest). See `evidence/film1__CAPTURE.md`. This film made no
new Godot run.

## Tools

brutalist.art toolkit (godot-gdd skill, walker modifier; Kokoro TTS; Remotion bookends; `./art final`), Manim,
ffmpeg, Python (PIL, faster-whisper). Fonts from the toolkit: EB Garamond, Lato, PT Mono (OFL).

## Who did what in this film

Claude Code wrote the beat sheet, the narration text from the prompt and the files above, the board renderer and every
script in `scripts/`, and rendered the film. Yunqi Zhang wrote the film prompt (`BUILD-PROMPT.md`), made every
decision it records, and owns the facts and the final sign-off (FACTCHECK.md awaits it).
