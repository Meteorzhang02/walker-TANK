# BUILD-LOG — walker-tank-a10-gdd (CSYE 7270 A10, film 2)

Built 2026-12-19 by Claude Code (Opus 5.5) for Yunqi Zhang, unattended, from `BUILD-PROMPT.md` (byte copy of
`prompts/a10/film-2-gdd-prompt.md`), with the brutalist.art skill `skills/make/godot-gdd/` and its walker modifier
(both present; read in full with `references/design-evidence.md`). Every decision taken without asking is below.

## Decisions

1. **Revision.** Game source shown: **8780c5d** (on screen in every capture plaque, the B01 banner and the outro).
   Repository HEAD is **f4ac869**; `git diff --name-only 8780c5d HEAD` lists only documents, prompts, film-1 records
   and two 17 Dec logs, no game file. GDD.md is quoted at HEAD (it differs from 8780c5d only by the 19 Dec A5
   correction); its SHA-256 is in `gdd-evidence.json`. Code facts were read with `git show 8780c5d:<path>`.
2. **No new Godot run.** All gameplay reuses film 1's Movie Maker takes of 8780c5d (`round.avi`, `relaunch.avi`,
   scripted input, APPDATA = film-appdata), as the prompt allows, labelled as in film 1 ("REAL CAPTURE · scripted
   input — not a playtest · revision 8780c5d", plus "film 1 take '<name>'"). So no `git archive` copy was needed and
   no Godot process ran; film-appdata and the real %APPDATA% were not touched by this film.
3. **Windows into the takes, never retimed.** Each capture beat plays one window (two for B12, labelled "take
   continues") in order at normal speed, scaled into the board; when the narration is longer, the last frame is held
   with **HELD LAST FRAME** on the plaque. Windows (round-take frames): B03 394–514 (wall hits 1–4), B04 1440–1669
   (destroyed, Esc, paused), B05 relaunch 0–200, B06 340–400 (E then Q), B07 404–470 (crack at hit 2), B11 800–1200
   (CHASE, ATTACK, PATROL, TAKE_COVER), B12 200–262 + 1660–1762 (Enter; Resume, respawn). The takes' own sound for the
   same frames is mixed under the narration at 0.22.
4. **Boards are this film's own PIL renders.** The toolkit's `GodotDesignBoard` prints "@NikBearBrown" in its corner,
   which the prompt forbids, so the boards (`scripts/make_media.py`) follow the same reading-view idea: exact GDD.md
   excerpt left (verbatim lines, Markdown as written, line numbers named), labelled evidence right, source path at the
   bottom. Highlights switch at word times measured on the real narration (faster-whisper, `scripts/cue_times.py`).
5. **The four GDD labels kept apart** by colour **and** word: TESTED (green), IMPLEMENTED · NOT TESTED (amber),
   PROPOSED · NOT BUILT (blue), HUMAN DECISION PENDING (purple, B02 only, count 0). Non-GDD boards use a neutral dark
   chip; the pitch ledger's DELIVERED/CHANGED use one neutral colour so they cannot be read as GDD labels. Export
   (B16, B17) is IMPLEMENTED · NOT TESTED, as GDD.md line 206 labels it; "I played the build" is said as a human check.
6. **Instructor identity.** No "Bear", "in for Bear", "@NikBearBrown" or the instructor's name anywhere:
   `ClaudeComposerAsk` (defaults "Hola, Bear", "@NikBearBrown") gets neutral props (greeting "Hello, Yunqi" / "Your
   turn.", folder "walker-TANK"); `BrutalistHesitantWriter`'s default replacement words are overridden;
   `ClaudeTitleOutro` hardcodes "@NikBearBrown" → **not used**; the regular outro is this film's Manim card `BOUT_Title`
   (title, Yunqi Zhang, revision 8780c5d), spoken by Kokoro, as in film 1. Metadata channel/credit = Yunqi Zhang.
   Voice: local Kokoro `am_onyx`, the same as film 1, $0.00. Narration first person as Yunqi Zhang; YunqiZ is "it".
7. **Walker opening is a reconstruction.** B00's composer text is labelled "illustrative reconstruction · real
   prompts: prompts/a10/", and the narration says so.
8. **GDD section 9 (Music and sound effects) is excluded with a reason** in `gdd-evidence.json`: the prompt fixes the
   beats and its implemented-not-tested beat names four non-sound items; film 1 showed the sound. Every other top-level
   section is covered by narration (`GDD-COVERAGE.md`).
9. **"REAL SAVE FOLDER UNCHANGED" (B15)** is shown from TEST-REPORT §4: no separate log of it exists in
   evidence/a10/, and rerunning `check-real-save.sh` would read the real %APPDATA%, which this run must not touch.
10. **Export build revision.** `07-build-sha256.txt` names source 67162a9; `git diff --stat 67162a9 8780c5d -- scripts
    scenes effects shaders assets project.godot export_presets.cfg` is empty, so B17 says the build's game files equal
    8780c5d's and shows "source revision: 67162a9" as the file states.
11. **Spoken forms.** "Yoon-chee Jahng" (Yunqi Zhang), "Yoon-chee Zee" (YunqiZ), "eight seven eight zero c five d",
    "the dot E X E and the dot P C K" (first take said "exe" unclearly; regenerated B17).
12. **Length.** 498.2 s (8:18), inside the 6–9 minute aim; one landscape film.
13. **Review-cut timecode.** `./art run`'s burned-in timecode (ffmpeg drawtext) fails on Windows because the font
    path's backslashes and drive colon are not escaped (`runtime/scripts/compile.py` line ~789). Used the compiler's
    own switch `ART_NO_DRAWTEXT=1` (PIL overlays, as film 1 had) for the review cut and the final; the master never
    carries a timecode anyway. Toolkit not edited.
14. **RIFF.md** says there was no riff stage (beats fixed by the prompt).

## Toolkit changes suggested (not made)

- `GodotDesignBoard`: remove the hardcoded "@NikBearBrown" corner, or take it from a `handle` prop with no default.
- `ClaudeTitleOutro`: a `handle` prop with no instructor default; `ClaudeComposerAsk`: neutral defaults.
- `compile.py` review cut: escape the drawtext `fontfile` path on Windows (`C\:/...` with forward slashes).

## Incidents and fixes

- Overlay bug in my renderer: the board-stills stream carried one frame per state, so the first capture encode froze
  and its plaques never switched; fixed by forcing the stills stream to 30 fps (checked on frames before going on).
- Gate V first run: 34 BLOCKER `edge-bleed` (board titles above the 4K title-safe line, y 108) → titles, chips and
  source lines moved inside the safe area → 0 BLOCKER, 0 MAJOR.
- My own frame review of the first master: Lato has no "→" glyph, so B04's plaque and B09's chip showed empty boxes →
  replaced by words ("destroyed, then Esc: PAUSED", "A4 DESIGN vs THE BUILD"); gates and the final rerun.
- The Remotion render (12 min) and both finals (~10 min) outlasted the tool's 10-minute foreground limit and finished
  as background tasks of the same command; no second copy was started. Before every render: no ffmpeg or Godot process
  running (`tasklist`); free memory 7.4–9.9 GB of 16 GB. No render was killed, so no 1080p fallback.
- `remotion_scenes.py` updates `runtime/remotion/_bench/consumers.json`, which is git-ignored in the toolkit. The
  toolkit's tracked files are unchanged by this build (its two pre-existing modifications, package-lock.json and
  GodotDesignFigure.tsx, were there before and are untouched).

## Gate results

| Gate / check | Result |
|---|---|
| `./art godot-gdd --check REEL --gdd GDD.md` | PASS before rendering and at handoff: 11 sections, 14 exact excerpts, 30 evidence files |
| Gate L (beat-mix lint) | clean |
| Gate A (static pre-flight, BOUT) | 1 scene, clean |
| Gate W (WCAG/margins/overlap) | ran with the BOUT render, no failure reported (`_qc/run.log`) |
| Gate B (Manim layout audit) | 4 snapshots, CLEAN (`layout_audit.md`) |
| Gate V (frame QC) | first FAIL 34 BLOCKER (edge-bleed) → fixed → 56 frames, 0 BLOCKER, 0 MAJOR (`_qc/run3.log`, `_qc/run4.log`, `_qc/REPORT.md`) |
| Gate F (FACTCHECK.md, SHOTLIST.md, PROMPTS.md) | present and non-empty; `./art final` not refused |
| Gate T (type check) | PASS, 0 FAIL; advisory §8.10 on B21, B23, B24 (verdict cards read aloud); boards SKIP ("no video" in that check) and are covered by Gate V and my frame review |
| `./art final` | exit 0; SKIN LINT note "BOUT … OUTRO LAW wants ClaudeTitleOutro" (deliberate, decision 6) |
| Full decode (`ffmpeg -f null`) | no errors |
| Loudness (ebur128) | I −24.9 LUFS, LRA 6.0 LU, peak −3.4 dBFS (toolkit mix, not normalised) |
| Transcript (faster-whisper small.en, `_qc/transcript.txt`) | matches the script; "bear", "nik", "liam", "nikbearbrown", "in for": 0 each. The outro line was misheard in the whole-film pass; a pass on the outro's own audio reads "Walker Tank Why It Is Specified That Way … Revision 8780C5D" |
| Watched frames (`_qc/master_sheet_0..3.png`, 2 per beat; `_qc/fix_B04.png`, `_qc/fix_B09.png`) | every label present and readable; footage matches narration; the glyph defect found here was fixed |
| Leftover ffmpeg/Godot before each render and at the end | none |

## Final

- File: `exports/landscape/walker-tank-a10-gdd.mp4` (Git-ignored)
- Length 498.2 s (8:18) · 3840×2160 · 30 fps · H.264 + AAC 48 kHz stereo · 54,250,760 bytes
- SHA-256 `3c49fdf005d5ace60ed40da7d4a010c7f69dd6a9eb3af8b5f2e08d8afde023ca`
- Native 4K; no render killed.
- Game repo after the build: HEAD f4ac869 unchanged; `git status --short` shows only this folder untracked
  (`youtube/walker-tank-a10-gdd/`). Nothing edited, committed or pushed. The repo's `.gitignore` already excludes
  `*.mp4`, `*.mp3`, `youtube/**/*.wav`, `youtube/**/*.png`, `youtube/**/mp3/`, `youtube/*/media/`, `exports/`,
  `_scratch/`.
- Not done by me: Yunqi Zhang's sign-off on FACTCHECK.md and watching/listening to the whole film.
