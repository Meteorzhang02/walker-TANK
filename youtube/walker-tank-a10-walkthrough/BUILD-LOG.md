# BUILD-LOG — walker-tank-a10-walkthrough (CSYE 7270 A10, film 1)

Built 2026-12-18 by Claude Code for Yunqi Zhang, unattended, from `BUILD-PROMPT.md`
(copy of `prompts/a10/film-1-walkthrough-prompt.md`), with the brutalist.art skill `skills/make/godot-waikthrough/`
and its walker modifier. Every decision taken without asking is listed below with its reason.

## Decisions

1. **Revision.** The prompt names 8780c5d; `git rev-parse --short HEAD` printed **47e4a75**. `git diff --stat 8780c5d HEAD`
   lists only `prompts/a10/film-1-walkthrough-prompt.md` and `film-2…` (no game file). The film shows and captures
   **8780c5d** (on screen in every capture plaque, the B01 banner and the outro); HEAD 47e4a75 is recorded here.
2. **Scratch copies only.** `git archive 8780c5d` → `_scratch/src-8780c5d/` and `_scratch/cap-8780c5d/`. Nothing in the
   game repository was edited, deleted, committed or pushed; the only new path there is this folder
   (`youtube/walker-tank-a10-walkthrough/`). The repo's `.gitignore` already ignores `youtube/*/capture/`, `_scratch/`,
   `media/`, `exports/`, `mp3/`, `*.mp4`, `*.wav`, so no MP4/MP3/WAV can be committed from here.
3. **APPDATA.** Every Godot run used `APPDATA=D:/CSYE7270/assignment2/film-appdata`; it was emptied before the round take.
   Final contents: `evidence/film-appdata-listing.txt` (logs and `save.json` only). Real %APPDATA% was never touched.
4. **Instructor identity.** No "Bear", "in for Bear", "@NikBearBrown" or the instructor's name/persona anywhere:
   - `ClaudeComposerAsk` defaults to greeting "Hola, Bear" and folder "@NikBearBrown" → overridden with neutral props
     (greeting "Hello, Yunqi" / "Your turn.", folder "walker-TANK") in B00 and B24.
   - `ClaudeTitleOutro` hardcodes "@NikBearBrown" → **not used**; the regular outro is this film's own Manim card
     `BOUT_Title` in `scenes.py` (title, Yunqi Zhang, revision 8780c5d), spoken by Kokoro.
   - Voice is Kokoro `am_onyx` (the skill's narrator voice), local, $0.00; the narrator speaks as Yunqi Zhang, first person.
     Metadata channel/credit = Yunqi Zhang; the beat sheet marks the outro `bookend_exempt` with this reason.
   - Toolkit change suggested (not made): a `handle`/`folderLabel` prop with no instructor default on
     `ClaudeTitleOutro`, and neutral defaults on `ClaudeComposerAsk`.
5. **Walker opening is a reconstruction.** B00 types an illustrative ask into a composer, labelled
   "illustrative reconstruction · real prompts: prompts/"; narration says so.
6. **A5 brick materials** are 3D materials used by the asset room, not by the 2D `main.tscn` (`git grep brick_surface 8780c5d`).
   B07 says so instead of claiming they appear in the round.
7. **Pronouns.** YunqiZ is a tank; narration uses "it"/"YunqiZ", never "he".
8. **Driver timing.** The driver waits (menu hold, gaps, F3 wait, time after the tank returns to PATROL, pause length,
   respawn wait, VICTORY hold) were lengthened so the narration fits the action; no game timing was changed.
9. **Sync over continuity.** Narration still runs longer than some actions. Each chained beat starts at its own action,
   plays it at normal speed, continues live up to the next beat's start, then holds its last live frame, with
   **HELD LAST FRAME** on the plaque only while held. Holds: B02 0.3 s, B03 3.3 s, B04 1.4 s, B05 1.7 s, B10 2.3 s,
   B11 4.2 s, B12 2.1 s, B14 1.5 s, B15 0.9 s, B19 0.2 s. Footage is never retimed or slowed.
   (A first version chained beats end to end and drifted up to 17 s off the action: rejected after the plan check.)
10. **B11 wording.** The log has the tank's shot at frame 852 (299.7 px) one frame before CHASE→ATTACK at 853; the FSM fires
    in any state when aimed and in range (enemy_fsm.gd l.287). Narration: "In range, it stops and fires: attack", with no claim about order.
11. **Game audio** from the same frames is mixed under the narration at 0.22 (`scripts/mix_audio.py`); silence on held frames.
12. **Scripted best vs my best.** The scripted round set 50.35 s (shown in B17–B20). My own best, 46.32 s, comes from my export
    playtest (`evidence/a10/export/`) and is used for B21 and Your Turn.
13. **Gate fixes.** Gate B: the outro title overflowed because EB Garamond isn't installed (Manim falls back to a wider
    sans), so it's scaled to 11 units wide. Gate V: the plaque region box included game background → the plaque became a
    fixed box (x 2200–3780) with the region inside it; the start-menu beats (B02, B18, B19) declare `sparse_by_design`
    with a written reason (the game's own menu). Gate T §8.9: "…under 46.32 s" in B24 read as truncated →
    "Check 2: your VICTORY time is under 46.32 seconds". The plaque covers the game's own "Music: ON (M) Sound: ON (N)"
    HUD text in the top-right corner of every capture.
14. **Coverage scope.** `coverage.json` lists 18 implemented features with evidence intervals and 1 planned feature (more levels / enemy types /
    story, with reason). Features the game has but this film doesn't show (pause Restart/Main menu, R, M/N mute, LMB fire, P to resume…)
    are listed under `implemented_not_shown_in_this_film`.
15. **RIFF.md** was not written: the film prompt fixes the beats, so there was no riff stage.

## Incidents

- Once, a 720p pilot (which empties film-appdata) ran while a 4K attempt was running (loop 1 attempt 5, which failed
  anyway and was discarded). One-Godot-at-a-time was kept after that. A headless `--check-only` parse of the driver
  (APPDATA=film-appdata, exit 0) also overlapped one attempt. Neither run is in the film.
- `./art final` outlasted the tool's 10-minute foreground limit and continued as a background task of the same
  command (no second copy was started). Before every render: no ffmpeg/Godot process was running (`tasklist`).

## Gate results

| Gate / check | Result |
|---|---|
| `./art godot-waikthrough --check` (coverage.json, build_id 95a2be97…) | PASS, exit 0: 18 implemented features with evidence, 1 planned |
| Gate F (FACTCHECK.md, SHOTLIST.md, PROMPTS.md) | first run FAIL (paperwork missing) → written → PASS |
| Gate L (beat-mix lint) | clean |
| Gate A (static pre-flight) | 1 scene, clean |
| Gate W (WCAG/margins/overlap) | pass (no failure reported) |
| Note | Gates A, W, B run only when a Manim scene is rendered: they ran on the BOUT render (`_qc/run.log`); the last review cut (`_qc/run2.log`) only recompiled, running L and V |
| Gate B (Manim layout audit, BOUT_Title) | first run 1 error (title off-frame, missing EB Garamond) → fixed → CLEAN |
| Gate V (frame-level QC, `_qc/REPORT.md`) | first run 32 MAJOR (plaque region, menu underfill) → fixed → 54 frames, 0 BLOCKER, 0 MAJOR |
| Gate T (type check, `TYPECHECK.md`) | first run FAIL §8.9 B24 → fixed → PASS (advisory §8.10 B23 only) |
| `./art final` | exit 0; SKIN LINT note: "BOUT … OUTRO LAW wants ClaudeTitleOutro" (deliberate, decision 4) |
| Full decode (`ffmpeg -f null`) | no errors |
| Loudness (ebur128) | I −24.0 LUFS, LRA 6.7 LU, peak −4.2 dBFS (not normalised; the toolkit's mix as is) |
| Transcript scan (faster-whisper small.en, local, `_qc/transcript.txt`) | matches the script; "bear", "nik", "liam", "nikbearbrown", "in for": none |
| Watched frames (`_qc/master_sheet.png`, 2 per beat, plus `_qc/media_sheet*.png`, `_qc/remotion_sheet.png`) | every label present and readable; footage matches narration |
| Leftover ffmpeg/Godot before each render and at the end | none |

## Final

- File: `exports/landscape/walker-tank-a10-walkthrough.mp4` (Git-ignored)
- Length 274.1 s (4:34) · 3840×2160 · 30 fps · H.264 + AAC 48 kHz stereo · 119,963,537 bytes
- SHA-256 `a1f1764faa164e9ae49ae2e3e8bc2640f8756edd259c02c51d02d02d794b43e2`
- Native 4K; no 1080p fallback needed (no render was killed).
- Game repo after the build: HEAD 47e4a75 unchanged; `git status` shows this folder untracked, plus
  `logs/game_cost_ai_60fps.log` (modified) and `logs/game_cost_particles_realtime.log` (untracked), both dated 2026-12-17,
  before this build. They were already there and this build did not touch them. Nothing committed or pushed.
