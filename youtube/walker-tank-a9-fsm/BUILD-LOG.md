# BUILD-LOG — walker-tank-a9-fsm (A9 film, unattended run, 2026-12-10)

## Fix 1 — the F.E.A.R. source URL (2026-12-10, prompt `prompts/a9/film-fix-1.md`)
**Current master:** `D:/CSYE7270/assignment2/walker-TANK/youtube/walker-tank-a9-fsm/exports/landscape/walker-tank-a9-fsm.mp4`
- **Length:** 449.93 s (7:30) · 3840×2160 H.264 30 fps (13,497 frames) + AAC 48 kHz stereo · 114,098,424 bytes
- **SHA-256:** `3f869e03dabe526197721384733152f98ec5ee3224fa6102c6db3844fc9bd0ea` (= `walker-tank-a9-fsm.verified.json`, status `ready`)
- **Previous master** (`8fe1924a…`) kept as `_superseded/walker-tank-a9-fsm-final2-bb15755-8fe1924a.mp4` (+ its `.verified.json`); the old B04 render as `_superseded/B04-before-fix1.mp4`; the old `scenes.py` as `_superseded/scenes.py.before-fix1`.

**What changed.** B04's source card only (`scenes.py`, class `B04_Fear`). Before: `alumni.media.mit.edu/~jorkin/gdc2006_orkin_jeff_fear.pdf` (404). After, four lines: "Source: Jeff Orkin, Three States and a Plan:" / "The A.I. of F.E.A.R., GDC 2006 · GDC Vault and a mirror:" / `gdcvault.com/play/1013394/Three-States-and-a-Plan` / `pages.cs.wisc.edu/~dyer/cs540/handouts/gdc2006_orkin_jeff_fear.pdf`. Citation text kept. SOURCES.md (Orkin entry) and FACTCHECK.md (row 6) updated to match.

**Checked before use (2026-12-10):** GDC Vault page HTTP 200, title "Three States and a Plan: The AI of F.E.A.R.", speaker Jeff Orkin, GDC 2006. Mirror HTTP 200, PDF, SHA-256 `72965c88…143b`; both quotes the film relies on (p.1 "only three states … A* to plan sequences of actions as well as to plan paths", p.2 "Goto, Animate, and UseSmartObject") are in it verbatim. MIT URL still 404.

**Decisions (made without you):**
1. **Layout.** The mirror URL is 15.5 units wide at the card's size 32 (safe width from x = −6.0 is 12.3), so the URLs are set at size 28, one per line, and the words "GDC Vault and a mirror:" were added to line 2 so the viewer knows which URL is which. The card's bottom moved from y −3.05 to −3.3 (safe area ±3.4) so its top (−1.41) clears the "UseSmartObject" label (−1.14). The card is built inline in B04; `src_line()` is unchanged because B05 uses it. Nothing else in the scene moved; the narration and audio were not touched.
2. **Revision shown stays bb15755.** walker-TANK HEAD is now `ee696c9` (the fix-1 prompt commit), but the film documents bb15755 and the prompt says change nothing else.
3. **Re-render route.** `run.sh` renders a Manim beat only when `manim/<beat>.mp4` is missing, so the old B04.mp4 was moved to `_superseded/` and the same commands as the first build were run: `ART_NO_DRAWTEXT=1 ./art run <reel> --height 2160`, then `./art final <reel> --height 2160 --fps 30 --out <reel>/exports/landscape` (background, the only ffmpeg job).

**Gates and checks, run again:**
| Check | Result |
|---|---|
| `./art run` (`_qc/run-fix1.log`): Gate L, A, W, B (layout audit: 18 snapshots, 0 errors, 0 warnings), V | PASS, exit 0. Gate V: 66 frames, 0 BLOCKER, 0 MAJOR (`_qc/REPORT.md`) |
| `./art final` (`_qc/final-fix1.log`): GATE T | PASS; EXPORT_EXIT=0 (18:28–18:40). The SKIN LINT note on BOUT is the same as in export 2 (decision 2 below) |
| Inputs changed (verified.json vs previous) | only `manim/B04.mp4` |
| Frame-by-frame vs previous master (framemd5) | 13,497 = 13,497 frames; 610 differ, 67.6–87.9 s. B04 is 67.70–84.53 s; the rest is H.264 drift up to the next keyframe (87.93 s): PSNR 59.6 dB (84.6–87.9 s) and 79.7 dB (67.55–67.7 s), invisible |
| Audio | decoded audio MD5 identical to the previous master (`b78c4e23…`) |
| Full decode `ffmpeg -f null` | no errors |
| Loudness | −24.8 LUFS, LRA 6.0 LU (unchanged); silences > 1.5 s the same five as before |
| `./art godot-waikthrough --check` | PASS, 9 implemented, 9 evidence intervals, 1 planned (`_qc/check-handoff-fix1.json`) |
| `factcheck_check.py` | clean: 37 rows, 33 beats, 0 uncovered |
| `bookend_check.py` | PASS |
| Whisper base.en (`_qc/whisper-final-fix1.txt`) | no "Bear", "Liam" or "Nik". (`_qc/whisper-final.txt` is from the rejected export 1; wording differences are Whisper's, the audio is bit-identical) |
| Name scan / MP4 tags | tags: encoder only. Text hits only in BUILD-PROMPT.md, capture/source-manifest.txt and this log's own description of the scan |
| Memory | min free RAM 1.59 GB during the export (`_qc/memory-monitor.log`); no fallback |
| Watched | B04 at 4K (`_qc/final-fix1/b04_4k_80s.png`), B04 every second (`b04_window.png`), the whole film every 5 s (`sheet_01-04.png`): new card readable from 0.4 s to the end of B04, no overlap; every other beat as before |

**Scope:** wrote only inside `youtube/walker-tank-a9-fsm/`; nothing committed or pushed; no toolkit file edited.

---

## Result (first build — master superseded by fix 1)
- **MP4:** `D:/CSYE7270/assignment2/walker-TANK/youtube/walker-tank-a9-fsm/exports/landscape/walker-tank-a9-fsm.mp4` (git-ignored)
- **Length:** 449.93 s (7:30) · **3840×2160**, H.264, 30 fps (13,497 frames) + AAC 48 kHz stereo · 113,654,981 bytes
- **SHA-256:** `8fe1924a09ce562c99e61e28451de7b8715ae2bd9ac7062fcb37e456b5509e62` (= `exports/landscape/walker-tank-a9-fsm.verified.json`, status `ready`)
- **Title:** "Walker-TANK: Enemy Tanks That Decide" · **revision shown:** walker-TANK **bb15755** (`git rev-parse --short HEAD` at start), on screen in B01, every bb15755 capture plaque, every code page, the Your Turn prompt, and spoken + shown in the outro.
- **Segments:** opening/summary 0:38 · Explain 1:23 · Show 3:06 · Try 1:00 · Verdict → Your Turn → outro 1:23. 1,382 words, Kokoro `am_onyx`, local, $0.00.

## Quality checks
| Check | Result |
|---|---|
| Gate F (paperwork), L (beat mix), A (static scene), W, B (layout audit) — `./art run` | PASS (`_qc/run-1.log`, `_qc/run-2.log`) |
| Gate V, run 1 | **FAIL**: 0 BLOCKER, 19 MAJOR `low-contrast` (code/terminal region boxes straddled the panel edge and the highlight/diff bands counted as ink; B07's plaque narrower than its region) — `_qc/REPORT-run1.md`. Fixed in `make_media.py` (region inside the panel, bands within the 28/channel tolerance, 1 px glyph stroke, fixed-width plaque); checked locally on 3 frames per panel |
| Gate V, run 2 | PASS — 66 frames, 0 BLOCKER, 0 MAJOR (`_qc/REPORT.md`) |
| GATE T (type check, in `art final`) | PASS (`TYPECHECK.md`), both exports |
| Export 1 | EXPORT_EXIT=0 (`_qc/final-1.log`) — **rejected on review** (see "Review found") and moved to `_superseded/` |
| Export 2 (the master) | EXPORT_EXIT=0, 14:18 (`_qc/final-2.log`) |
| Full decode `ffmpeg -f null` | no errors |
| Loudness | −24.8 LUFS integrated, LRA 6.0 LU; silences > 1.5 s only where gameplay plays on after the narration (≈2 s, ×4) and the outro's 1.7 s silent tail |
| `./art godot-waikthrough --check` | PASS before and after render — 9 implemented features, 9 evidence intervals, 1 planned (`_qc/check-prerender.txt`, `_qc/check-handoff.json`) |
| `factcheck_check.py` | 37 rows, 33 beats covered, 0 uncovered claim-bearing beats |
| `bookend_check.py` | PASS |
| Whisper (local faster-whisper, `_qc/whisper-final.txt`) | no "Bear", "Liam" or "Nik" anywhere; name, revision and commit heard; `small.en` confirms "playtest" (base.en heard "plate has") |
| Instructor-name scan of the reel's text files and MP4 tags | none on screen or in tags; the only hits are the film prompt's own prohibition text (`BUILD-PROMPT.md`) and repository paths in `capture/source-manifest.txt` |
| Claims re-run today | `_qc/verify-2026-12-10.txt`: 12 AI tests × 30/60/144 all exit 0; `run-baseline.sh` 0 of 21 differ; E1/E2/E3 FAIL on starter, PASS on solution |
| Watched | frame every 5 s of both exports (`_qc/final/sheet_01-04.png`), the B07 window of the master (`_qc/final/b07_master.png`), contact sheets of captures and panels during the build |
| Memory | no leftover ffmpeg/Godot/node before either export; free RAM minimum 1.7 GB during export 2 (`_qc/memory-monitor.log`); never killed, so no 1080p fallback |

## Review found (by watching, not by a gate)
- **First master, B07:** the a8 take's window showed "YunqiZ destroyed - respawning". The driver had only asserted he was alive at the end. Fixed: the a8 mode now fails on any death; 23 a8 takes were destroyed and discarded; the accepted take (373 frames) has him alive throughout, with every blocked-sight sample 0–2° off. B07's narration lost "with scripted input" (the plaque says it) to fit the shorter take; B07 ends with 12 labelled held frames.
- **s1 differed between runs:** the takes are not bit-repeatable at 4K, so B09's narration was rewritten twice to match the final take (in it a second tank finds YunqiZ from another side; the narration says so).

## Labels used on screen
REAL CAPTURE · scripted input · REAL CAPTURE · no input after setup · tag a8 (13f70c2) · before the FSM · revision bb15755 · commit c1606ca · before the fix · after the fix · start positions as test_ai_r11_unstick.gd · start positions as test_ai_f2_hysteresis.gd · take continues from B08 / B10 · REPLAY of B10's take / B12's take · HELD LAST FRAME (B07 0.4 s, B09 2.7 s) · film driver readout · reads game state only · drawing · drawing · no art from the game · SOURCE EXCERPT · <file> · lines · revision bb15755 · RENDERED LOG · … real log text, not a screenshot · RENDERED TERMINAL LOG · my run … git-archive copy of bb15755 (not a clone) · MY EDIT · diff of the scratch copy · illustrative reconstruction · real prompts: prompts/a9/

## Decisions made without you (and why)
1. **Skills.** The installed workflow is `skills/make/godot-waikthrough` (the prompt's "godot-walkthrough" is its alias) with the `walker` modifier; Explain uses `show-tell` drawings. Both were read in full.
2. **Instructor identity.** `ClaudeTitleOutro` and `GodotDevWorkbench` hardcode @NikBearBrown, so the outro is my own Manim card (title, my name, revision; spoken, no music, 1 s silent tail) and code/terminal pages are rendered by `scripts/make_media.py`. `ClaudeComposerAsk`, `ClaudeVerdictArtifact`, `ShowTellCard`, `BrutalistHesitantWriter` were used with neutral props (`folderLabel: walker-TANK`, `brandLabel: Yunqi Zhang`, greeting "Hello, Yunqi" / "Your turn."). The narrator speaks as me throughout.
3. **Walker opening.** B00 shows the skill's "Please use Walker to convert my game design document about …" prompt, labelled *illustrative reconstruction* and pointing to the real prompts in `prompts/a9/`; B01 is the built-result summary on the hesitant writer.
4. **Scripted input with labelled setup.** Scenario 1, scenario 2 and a8 are input-only play. The stuck and hysteresis takes copy the tests' start positions (and, for hysteresis, `target = null` on the two other tanks); every plaque says so. Seeds (`ai_seed`) are set before `main` enters the tree, as every AI test does.
5. **Timing to the narration.** Driver arguments (`--intro/--hold/--after/--watch`) set how long YunqiZ waits, so the event a sentence names is on screen as it is spoken; the narration is padded with silence where the action runs longer. No footage was retimed.
6. **The "parked at 305 px" beat** parks at **306.7 px** (keys move 1.8 px a tick); the film says 307.
7. **R11 before/after**: footage from `c1606ca` (before) and bb15755 (after) with the test's start; the logs shown are the repo's `logs/r11_before_fix_60fps.log` and `logs/game_test_ai_r11_unstick_60fps.log`, rendered and labelled.
8. **Try section** is my real run on a git-archive copy (not a clone): E1 FAIL with the exact R6 message, my 5-line edit (same as `teach/solution`), PASS; the Challenge printed `17 decisions, mean interval 0.1000 s`. I added `--quit-after 300` to the Challenge command so the window closes; the page shows the command as run.
9. **coverage.json** covers the four bb15755 takes (the checker requires one build). The a8 and c1606ca takes are listed under `comparison_takes_outside_contract`.
10. **Orkin source.** The prompt's URL returns 404 today; I read the Internet Archive copy and kept the prompt's URL on screen (SOURCES.md has both). The paper's text does not print "2005" or "GDC 2006"; those come from the film prompt.
11. **Mutations (9 of 9)** are cited from `logs/mutations/summary.txt`, not re-run.
12. **Export run mode.** Export 1 was started as a foreground command; the tool moved it to the background after 10 min (its foreground limit) and it finished unattended. Export 2 was started in the background for that reason. Each was the only ffmpeg job running.
13. `ART_NO_DRAWTEXT=1` for `art run`/`final` (Windows drawtext font-path bug, as in A7/A8). Kokoro spellings: Yoon-chee Jahng, Yoon-chee Zee, "b b one five seven five five".

## Not as asked, and why
- **Proportions.** The prompt asked for Show ~4–5 min and Try ~2 min; the film has Show 3:06 and Try 1:00 (total 7:30, inside 7–10). Every Show beat is sized to real action plus its sentence. Padding with held frames or repeated footage would have been filler, and the Try section has four real steps.
- **Held frames.** B07 (0.4 s) and B09 (2.7 s) end on a labelled held last frame, because the take ended before the sentence did.
- **Teaching effect** is not shown: no learner tryout happened (the film says so).

## Scope kept
- walker-TANK: wrote only inside `youtube/walker-tank-a9-fsm/`. Git commands run there were read-only (`rev-parse`, `log`, `show-ref`, `ls-tree`, `status`, `archive`). Nothing committed or pushed. `git status` shows only this folder and `prompts/a9/film-session.jsonl` (untracked before the run). MP4/MP3/WAV/AVI are git-ignored (`.gitignore`: `youtube/**/*.mp4`, `*.mp3`, `youtube/*/capture/`, `youtube/*/_scratch/`, `youtube/*/media/`, `youtube/*/exports/`).
- brutalist.art: no toolkit file edited (its two pre-existing modifications were left as they were).
- No paid call, no generated media, no upload.
- Disk you may want to reclaim after accepting the film: `capture/` 2.8 GB (4K AVI takes, evidence), `_scratch/` 1.6 GB (archive copies, discarded takes).
