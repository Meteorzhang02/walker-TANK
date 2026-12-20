# Assignment 6 — particle effects

**How this was written.** These entries were written on 2026-11-06, the same day as the work, by Claude (claude.ai chat). It worked from our chat (my commands, my pasted output, my answers) and the commit messages. Where I said something in Chinese, it is quoted as I said it, with a translation. Anything that is not from that record is marked. Tuning details are **not** copied here; they are in [TUNING.md](TUNING.md).

**Who is who:**
- *Me*: what I decided, ran, looked at and judged.
- *Claude chat*: the brief draft, the helper commands, the probe and price scripts, and these documents.
- *Claude Code*: the agent in this repo. Its prompts and transcripts are in `prompts/a6/`.

## Setup and brief

- **Tried:** to do A6 in one day, aiming at full marks.
- **Happened:**
  - The course wrapper uses `godot` on PATH, so I added my Godot path as its default (`a9513d3`). The baseline was unchanged: 50/50/50, 76, 9, 18, 8.
  - Claude chat drafted CHANGE-BRIEF.md from grep output I collected (cover hits in `cover.gd`, the smoke in `tank.gd`, the pause, the window size). It proposed both effects; I accepted them and committed the brief before the first prompt.
- **What this showed:** the old code effects had real problems: debris at the cover's centre, and smoke with no texture.

## Step 1: CLAUDE.md (session 1)

- **Happened.** The agent's Unconfirmed list found:
  - that `test_sound_triggers.gd` line 94 calls `take_hit()` with no shell, so the planned line 40 would have crashed it;
  - **an error in my brief:** the old debris has gravity (0, 160), not the default.
- **Changed:**
  - brief R1;
  - a probe run in this Godot build (`tests/probe_particle_props.gd`). It showed that CPUParticles2D has no `amount_ratio`, and that ParticleProcessMaterial still lists `initial_velocity`.
  - my CLAUDE.md review (`29db80e`).

## Effect A: build, first look, mutations (sessions 2a, 2)

- **Happened:**
  - The config test passed 126/126 on my own rerun.
  - The agent had 5 commands refused by the allow list (compound commands, a direct Godot call). None of them hid a result.
  - It pointed out that `spread` is a half-angle, so 60 gives a 120° fan.
  - It wanted captures stored outside the repo. I kept them in the repo with a `.gdignore` instead.
- **My first look:** "闪光看得见，正好。砖块主要往左侧飞，也不错。看得清，大小合适。大概一两秒没有了。" (The flash is visible and about right; the chips fly mainly left; readable; the size is right; gone in about one or two seconds.)
- **Claude chat then pointed out,** from my uploaded frames, that the ground is darker than the brick and that the chips almost vanish by frame 20. Brief R2 corrected the contrast paragraph. My second look: "看得清" (readable).
- **Mutations:** both exit 1 (TEST-REPORT). Godot gave no warning for the Godot 3 name.
- **Not done:** watching the effect with mutation 1 in place.

## Effect A: wiring and state test (sessions 3a–3e)

- **Happened.** The plan was approved step by step. Along the way:
  - The agent could not see exit codes, so I reran every suite myself.
  - The headless window turned out to be 64 × 64, so its first aim check failed 5/3. It fixed the test's coordinate helper only.
  - Frozen enemies had no bodies (`disable_mode` REMOVE), so a shell flew through one. It fixed this in the test only, and noted that my A5 `test_hit_flash.gd` has the same gap.
- **Result:** state 82/82 at 30, 60 and 144.

## Effect A in the game and its tuning

- **Checked in the game:** four hits on one wall, and readability while moving.
- **Not checked:** the direction back toward the shooter, and the pause look.
- **My verdict:** "游戏一切都正常。真的没有想改的地方。" (Everything works; nothing I want changed.)
- **So** A's revision r1 comes from Claude Code's strip reading, not from me. I kept it and declined the next lever. See TUNING.md, Effect A r1.

## Effect B: build, wiring, game check, tuning (sessions 5, 6a–6c, 7a–7c)

- **Build:** the agent found that my frame-strip number 0.94 contradicts my own formula (0.875). That became brief R4.
- **State test:** it first failed 62/6 because frozen enemies' invulnerability timers stopped. It was fixed in the test, and ended at 81/81 at 30, 60 and 144.
- **In the game:** my 7 answers are in TUNING.md. Standing still, the smoke was "一团" (a lump). This drove B's tuning.
- **Tuning:**
  - The agent's prediction for r1 failed in the stills, but in the game I saw it rise and kept it.
  - The agent also wrongly said R5 was uncommitted.
  - See TUNING.md, Effect B r1.

## Step 6: the process shader

- **Happened.** It took three tries in the editor:
  1. I first used *Save As* on the ShaderMaterial itself, and got "扩展名无效" (invalid extension), because a material only saves as `.tres`.
  2. Then I picked "new ShaderMaterial" instead of *Convert*, which gave an empty shader. I closed the scene without saving.
  3. The third time I used *Convert to ShaderMaterial* and saved the shader. `git status` showed that the scene was untouched.
- **Who:** the LANGUAGE-NOTES A6 section and the TEST-REPORT shader answer were drafted by Claude chat from the lines I printed, at my request. I read lines 412, 425, 447, 455 and 456 myself.
- **What this showed:** line 447 turns the velocity toward the noise direction 10–20 % every step, which explains B's lump.

## Step 7: prices

- **Happened:**
  - The agent's first cost script read 6.90 ms for every case, the empty scene included. It said itself that this is 1/144 s: the script was measuring the frame pacing. This is the mistake the assignment warns about, and the control caught it.
  - Its second try, with process-time means, was swamped by spike frames (negative differences).
  - I found the Visual Profiler confusing ("我搞不懂怎么操作乱七八糟的", I can't work out how to operate it, it's a mess). I took one reading, without noting the mode.
  - Claude chat then wrote `tests/price_measure.gd`: medians, real key presses, and GPU time from RenderingServer. I ran it headless and windowed.
- **Result:** A and B are both inside prediction and budget (TEST-REPORT).

## The film

- **Tried:** an unattended Brutalist run overnight (Claude Code, auto mode, 179 turns), with limits in `prompts/a6/film-prompt.txt`.
- **Happened:**
  - a 3:30 4K film, with all its quality checks passing (its STATUS.md);
  - its type check failed once on two over-long code lines, which it shortened;
  - it changed only a scratch copy of `41a6b8b`;
  - the price scene's FPS label read "FPS 1" under Movie Maker, so it covered the label with a labelled patch.
- **Checked:** I watched the whole film: "视频没有问题" (the video has no problems). I uploaded it to Google Drive and opened the link in a private window.
- **Transcripts:**
  - four session transcripts (4a, 4c, 7a, 7c; 4.5–5.4 MB, because of the frames Claude read) and the 36 MB film transcript are over the ~1 MB limit;
  - the repo has labelled excerpts made by `prompts/a6/make_excerpts.py` (images removed, long strings truncated);
  - the four originals were committed earlier and stay in git history; I removed them from the tip.

## Unresolved (A6)

- Turbulence is confirmed as B's cause only from the code, not with a turbulence-off strip.
- The leak counts at exit vary.
- In the game I did not check A's direction back to the shooter, rapid repeats from several tanks in normal play, or B over brick.
- My one-word pause verdict covers both effects.
- The FPS comparison with vsync off is capped: F9 gave 143 FPS in mode 0 and in mode 3. I did not find what caps it.

---

# Assignment 5 — hit flash shader and brick surface materials

**How this was written.** I kept raw notes in order while working ([docs/a5/frictional-notes.md](docs/a5/frictional-notes.md), commit `3d48047`; organised from my session with Claude chat and reviewed by me). Claude Code (session 6, [docs/a5/sessions/prompt-6.txt](docs/a5/sessions/prompt-6.txt)) arranged them into the dated entries below. It added only commit hashes, file paths, log and capture names and numbers taken from those files. The wording is mine where possible. **Retrospective:** every entry was written from my notes on 2026-10-27. The 2026-10-25 setup entry was written two days after the work; the others on the same day.

**Who is who:** *Me* = what I decided, typed, ran, checked or changed. *Claude chat* = Claude in claude.ai (brief drafting, the three shaders' structure, helper bash/python scripts, translation). *Claude Code* = the agent in this repo, sessions 1–6 (`docs/a5/sessions/prompt-N.txt`, `session-N.jsonl`; for session 6, [session-6-excerpt.md](docs/a5/sessions/session-6-excerpt.md)).

**Versions:** Windows 11 · Git Bash · Godot 4.7.2 stable, Forward+ · Python + PIL (helper scripts).

## 2026-10-25 — setup (retrospective, written 2026-10-27)

- **Tried:** the assignment's `run-test.sh`.
- **Expected:** to use it as given.
- **Happened:** it assumes macOS and a `godot/` folder. My `project.godot` is at the repo root and I use Windows + Git Bash.
- **Changed:** "I wrote a Windows version with --path . and the full Godot console path" (`3402469`). "Git warned it would convert run-test.sh to CRLF and stored it as 100644." I added `.gitattributes` (`*.sh text eol=lf`) and set +x, then checked with `git ls-files -s` (100755) and `git ls-files --eol` (i/lf w/lf) (`c4a1f84`).
- **Baseline before any A5 change:** check_a3_assets 18/18, test_sound_triggers 8/8, both exit 0. test_sound_triggers prints a pre-existing "5 resources still in use at exit" message; it is not a SHADER/SCRIPT ERROR.
- **Also:** I archived the A3 brief to `docs/a3/` (`19aa9c1`) and added the Poly Haven red_bricks_04 maps with `ATTRIBUTION.md` (`ed1976a`).
- **Pixel choice:** "a PIL search for flat 5x5 areas in hull_right.png found only 33 flat pixels, all olive; the white stripe is too thin. A 3x3 search found the dark track. I chose P1 (99,50) olive and P2 (59,109) track."
- **Learned:** TBD (not in my notes).
- **Who:** me. The PIL script was a helper script written by Claude chat.

## 2026-10-27 — CHANGE-BRIEF before any shader (`1da47e9`)

- **Tried:** writing the spec before any shader or agent prompt.
- **Who:** "Drafted with Claude (claude.ai chat) from my decisions and project facts I collected with grep. Claude suggested the colour-line form, flash_strength, pure red as the flash colour and D = 0.5 s; I accepted them."
- **Checked:** "I computed the 6 pixel predictions and the 6 hint predictions by hand with a calculator, except the worked example P1 @ 0.5 which Claude showed as the method. Claude checked them: all 12 correct; my intermediate for 128 (0.7492) was corrected to 0.7504, same final 188."
- **Learned:** TBD (not in my notes). The hint predictions later matched 6/6 (see Use It).

## 2026-10-27 — Step 1: CLAUDE.md (Claude Code session 1)

- **Trace:** [prompt-1.txt](docs/a5/sessions/prompt-1.txt), [session-1.jsonl](docs/a5/sessions/session-1.jsonl) (20 turns, success, no denials). Commits `63d7ba0` (draft, unedited), `6514c32` (my review), `19c89b8` (my addendum).
- **Tried:** having Claude Code draft CLAUDE.md, with nothing else changed.
- **Happened:** "The draft was good but limited 3D changes to cover_wall only, which would have blocked the hint-experiment scene and the Step 4 scratch scene."
- **Changed:** "I widened Out of scope, confirmed the renderer in Project Settings (forward_plus), and added standard_generated.gdshader and LANGUAGE-NOTES to Ownership" (`6514c32`).
- **Mistake of mine:** "I missed the required 'Headless facts' block at first; I added it later the same day, after the mutation and Use External findings" (`19c89b8`).
- **Learned:** TBD (not in my notes).
- **Who:** Claude Code drafted; I reviewed, confirmed the renderer and edited.

## 2026-10-27 — Step 2: hit flash shader, driver and test (Claude Code session 2)

- **Trace:** [prompt-2.txt](docs/a5/sessions/prompt-2.txt), [session-2.jsonl](docs/a5/sessions/session-2.jsonl) (38 turns, success). Commits `0c20cc6` (my shader), `be94463` (driver + test), `9217896` (evidence). Output [docs/a5/step2-output.txt](docs/a5/step2-output.txt). Logs [logs/test_hit_flash_30fps.log](logs/test_hit_flash_30fps.log), [_60fps](logs/test_hit_flash_60fps.log), [_144fps](logs/test_hit_flash_144fps.log), [mutation1](logs/mutation1_semicolon_60fps.log), [mutation2](logs/mutation2_rename_60fps.log).
- **Shader:** "I did not know GDShader syntax. Claude (chat) gave the full shader with a line-by-line explanation; I typed it in myself and checked every uniform name against the brief."
- **Driver and test:** Claude Code wrote `scripts/hit_flash_driver.gd`, added one line to `main.gd`, and wrote `tests/test_hit_flash.gd`.
  - Its first run gave 52 passed, 1 failed. That was a bug in the test: its number regex picked up the `4` in `vec4`. It fixed the test.
  - Final result: 50/50 at 30, 60 and 144 fps. The fade took 0.5000 s of game time at all three rates.
- **Friction:** "4 tool calls were denied by the allowlist: two compound test commands, one direct Godot run that bypassed the wrapper to probe a broken shader, one PowerShell delete. The probe file was left in logs/; I deleted it and added logs/.gdignore."
- **Expected vs happened:** "The agent was unsure whether headless reports shader compile errors. Mutation 1 (delete a semicolon) settled it: SHADER ERROR: Expected a ';', exit 1. Mutation 2 (rename hit_amount) exit 1." I ran both mutations by hand and restored the file each time (restore diff empty, `step2-output.txt` 3a/3b).
- **Editor re-save:** "asset_room_3d.tscn showed a diff after the session; it was the Godot editor re-saving in 4.7 format, not the agent; I reverted it."
- **Known limits from the agent's report:** "reset_full() on a living tank mid-fade would not reset the value; the game only calls it after death. The uniform list reports flash_color with hint 0, so source_color is only checked from the source text."
- **Learned:** headless does report shader parse errors (now in CLAUDE.md's Headless facts).
- **Who:** Claude chat gave the shader and explained it; I typed it, ran the mutations and reverted the scene. Claude Code wrote the driver and test and ran the tests.

## 2026-10-27 — Step 3 prep: cover_wall has no UVs (`9d14b83`)

- **Trace:** `tools/inspect_cover_wall.gd`, [docs/a5/step3-info.txt](docs/a5/step3-info.txt), [docs/a5/step3-setup.txt](docs/a5/step3-setup.txt), [logs/reimport_brick.log](logs/reimport_brick.log).
- **Expected:** the brief §5 plan, "UVs scaled by `uv_scale`".
- **Happened:** "Before writing the shader I inspected cover_wall.glb with a Godot tool (tools/inspect_cover_wall.gd): two surfaces (M_Brick 24 verts, M_BrickDark 48 verts) and NO UVs."
- **Changed:**
  - "So the shader projects from object-space position (box projection), recorded as a dated revision before the shader."
  - `uv_scale` became repeats per metre (0.1–4.0, default 0.5).
  - "The brick PNGs had been imported Lossless, no mipmaps, normal map Detect, detect_3d compress_to VRAM. I set them to the brief's values with detect_3d disabled and reimported headless" (reimport exit 0).
- **Learned:** TBD (not in my notes). CLAUDE.md had listed "whether the `.glb` has UVs" as unconfirmed.
- **Who:** me (inspection, revision, import settings, via helper scripts written by Claude chat).

## 2026-10-27 — Step 3: brick shader, materials, hint scene (Claude Code sessions 3 and 4)

- **Trace:**
  - Sessions: [prompt-3.txt](docs/a5/sessions/prompt-3.txt), [session-3.jsonl](docs/a5/sessions/session-3.jsonl) (41 turns), [prompt-4.txt](docs/a5/sessions/prompt-4.txt), [session-4.jsonl](docs/a5/sessions/session-4.jsonl).
  - Commits: `fdcc415` (my two shaders), `81b364b` (agent), `08ddf87` (my editor steps), `97fdec6` (evidence).
  - Outputs: [docs/a5/step3-finish-a.txt](docs/a5/step3-finish-a.txt), [step3-finish-b.txt](docs/a5/step3-finish-b.txt).
  - Logs: [logs/test_materials_60fps.log](logs/test_materials_60fps.log), [logs/mutation3_no_source_color_60fps.log](logs/mutation3_no_source_color_60fps.log), [logs/reimport_hint_1.log](logs/reimport_hint_1.log), [_2](logs/reimport_hint_2.log).
- **Shaders:** "Claude (chat) gave brick_surface.gdshader and hint_experiment.gdshader with explanations; I typed both."
- **Agent:** session 3 made the materials, CoverWall2, the hint scene, `make_hint_png.gd`, MATERIALS.md and `test_materials.gd`.
  - Its own run: 60 passed, 8 failed. All 8 were expected: 6 waited on the PNG, 2 on Use External.
  - It noted that `asset_room_3d.tscn` already had uncommitted editor-save changes and left them in place. They were committed with CoverWall2 in `81b364b`.
- **My steps:** "I ran make_hint_png.gd, imported the PNG Lossless / no mipmaps / detect_3d off, and set Use External on M_Brick in Advanced Import Settings."
- **Expected vs happened:** "test_materials then still failed on Use External" (75 passed, 1 failed).
- **Checked:** "I read cover_wall.glb.import: the setting was there, saved as "use_external/enabled" and "use_external/path"; the agent's test looked for a key "use_external" (it had said it did not know 4.7's format)."
- **Changed:** "Session 4 fixed only that check: 76/76."
- **Mutation 3:** "(delete source_color from the colour sampler): exit 1." My first run came before the session-4 fix, so it showed 74 passed, 2 failed. The second FAIL was the then-broken Use External check.
  - Rerun at `1718cdd`: exactly 1 FAIL ("colour sampler albedo_tex has source_color"), 75 passed, exit 1 ([logs/mutation3_no_source_color_60fps.log](logs/mutation3_no_source_color_60fps.log)).
  - After restoring the shader: 76/76, exit 0.
- **Learned:** Godot 4.7.2's key names for Use External (now in CLAUDE.md's Headless facts).
- **Who:** Claude chat gave the shaders; I typed them. Claude Code wrote the materials, scenes, tool, audit and test. I generated and imported the PNG, set Use External, found the key mismatch and asked for the one-check fix. I ran the mutation.

## 2026-10-27 — Use It: windowed captures (tools by Claude Code session 5, run by me)

- **Trace:**
  - Session: [prompt-5.txt](docs/a5/sessions/prompt-5.txt), [session-5.jsonl](docs/a5/sessions/session-5.jsonl).
  - Commits:
    - `240d2be` and `cb6f0bd` (17:31): tools; captures and CSVs.
    - `4721a4d` and `423c61c` (17:48): same messages, adding the files left out of the first pair (the tool test's `.uid`, the shader-edit captures, and Godot's `.import` / `.translation` files).
    - `d9b1837`: brief revision and cleanup.
  - Outputs: [docs/a5/captures-output.txt](docs/a5/captures-output.txt), [use-it-part2.txt](docs/a5/use-it-part2.txt), [use-it-part3.txt](docs/a5/use-it-part3.txt).
  - CSVs: [hit_flash_pixels.csv](docs/a5/captures/hit_flash_pixels.csv), [hint_pixels.csv](docs/a5/captures/hint_pixels.csv), [materials_captures.csv](docs/a5/captures/materials_captures.csv), [shader_edit_materials_captures.csv](docs/a5/captures/shader_edit_materials_captures.csv).
- **Tools:** Claude Code wrote three capture tools and `check_tools_parse.gd` (9/9). It could not run Godot windowed, and its PIL check was not approved. It listed "the turret may cover P1" as unconfirmed and made the tool print the turret's alpha.
- **Hint experiment:** "all six bands exactly as predicted (A 64/128/192, B 137/188/225), difference 0."
- **Hit flash:**
  - "P2 matched exactly at 0.0/0.5/1.0. P1 was 21/15/8 off: the capture tool showed the turret covers that pixel."
  - "The turret texel under it, turret_right.png (99,71), is (70,76,31); recomputing with the colour line after the observation gives (126,53,22) and (181,30,12); measured (126,53,22) and (181,31,12). Recorded as a dated revision; lesson: choose named pixels on the final drawn layer."
- **hint_range:** "2.0 from code: both pixels (255,0,0), so hint_range does not clamp."
- **Sweep:** "black tint or brightness 0 gives (22,22,22), not black (specular/ambient remain); brightness 2 raises the wall mean from 73 to ~100, not 146, because brightness multiplies linear colour and the output is sRGB-encoded ((73.4/255)^2.2 x 2 -> ~100.5); roughness 0 makes the wall darker; uv_scale changes brick size."
- **One shader, two materials:** "editing the shader's ALBEDO line (x 0.5) darkened both walls (73.4 -> 54.7, 49.9 -> 38.6); setting brightness on the damaged material only changed only CoverWall2 (49.9 -> 43.8)." I made the shader edit temporarily and restored the file.
- **OS screenshot vs engine capture:** "my first attempt captured the wrong window (850x287 terminal screenshot). The second (1920x1080, Win+PrtScn) showed all six bands at exactly the same values. I still trust the engine capture for measurement."
- **Cleanup:** "Godot generated .import files for the captures in docs/; I added docs/.gdignore and removed them." Not noticed at the time: Godot also imported the CSVs as translations. The 32 `.translation` files were removed in `1718cdd`, and `docs/.gdignore` now stops Godot importing `docs/`.
- **Learned:** the P1 lesson above. A value set from code is not limited by `hint_range`. Brightness in linear space does not double the displayed value.
- **Who:** Claude Code wrote the tools. I ran them, made the shader edit, read the turret texel with PIL (helper script by Claude chat), and wrote the revision.

## 2026-10-27 — Step 4: generated shader and LANGUAGE-NOTES

- **Trace:** commits `91e6751` (scratch scene, `shaders/standard_generated.gdshader`), `01dc14a` ([LANGUAGE-NOTES.md](LANGUAGE-NOTES.md)).
- **Tried:** "Converted a StandardMaterial3D (albedo, normal map, roughness) to ShaderMaterial in a scratch scene and saved shaders/standard_generated.gdshader."
- **Mistakes:** "I first saved the scratch scene into shaders/ by mistake and moved it to scenes/. The editor had re-saved brick_surface.gdshader (line endings only); I restored it."
- **LANGUAGE-NOTES:**
  - "I asked Claude to write the answers; it declined because the assignment requires my own words."
  - "My first Chinese draft was copied from Claude's explanation notes; Claude pointed that out."
  - "I rewrote each answer briefly in my own words in Chinese; Claude translated and checked line references, and pointed out one mistake in question 4 (I had the 64/137 sampler reversed), which I accepted."
- **Learned:** TBD (not in my notes).
- **Who:** me (conversion, answers); Claude chat (refusal, translation, line check, the question-4 correction).

## 2026-10-27 — playtest (me, in the editor)

> Got hit several times by enemy shells. Each hit flashed YunqiZ red and faded quickly; a second hit during the fade restarted it. Enemies hit by my shells did not flash red (only their existing white flash and the impact effect). After being destroyed and respawning there was no red left. I did not see the existing white flash on YunqiZ: the test shows modulate still reaches 2.2, but at the same moment the red is at its strongest. I tried to pause with Esc during the fade but could not press it within 0.5 s, so rule 5 rests on the headless test only.

## 2026-10-27 — documents (Claude Code session 6)

- **Trace:** [prompt-6.txt](docs/a5/sessions/prompt-6.txt), [session-6-excerpt.md](docs/a5/sessions/session-6-excerpt.md) (63 turns, success; the full 1.44 MB transcript is kept locally).
- **What happened:**
  - Claude Code reran all seven tests through the wrapper at `3d48047`: hit_flash 50/50 at 30/60/144, test_materials 76/76, check_tools_parse 9/9, check_a3_assets 18/18, test_sound_triggers 8/8, all exit 0.
  - It then wrote this section, the A5 parts of TEST-REPORT.md, SOURCES.md and README.md from my notes and the files, with TBD where they say nothing.
  - It changed no shader, game script, scene, material, test or `.import` file.
- **Noted:** Recorded, not investigated: the shutdown message grew from 5 resources / 18 ObjectDB instances to 7 / 22 between `9217896` and `97fdec6`. It is not a SHADER or SCRIPT ERROR and the 8/8 result is unchanged.
- **Not committed:** I review and commit.

## 2026-10-28 — Film

*Written on 2026-10-28, the same day, from the film's build log (`youtube/claude-liam-walker-tank-a5-shaders/BUILD-LOG.md`) and my notes.*

- **Tried:** an unattended Claude Code run in auto mode in `brutalist.art`. Prompt: [docs/a5/sessions/film-prompt-unattended.txt](docs/a5/sessions/film-prompt-unattended.txt).
- **Friction (from the build log):**
  - The review cut failed on a toolkit bug: its timecode `drawtext` passes an unescaped Windows font path, so ffmpeg could not parse the filter. It was retried with the toolkit's own switch (`ART_NO_DRAWTEXT=1`) and passed. The toolkit was not edited.
  - The type-lock gate (GATE T) misread the near-black wall in the "brightness 0.0" sweep crop as two overlapping text runs. The crop was swapped for `roughness_scale` 0.0, and the gate then passed.
  - ffmpeg peaked at 8.4 GB during the 4K encode, but the export finished.
  - The film is 3:05, against the ~2 minutes I asked for (cut once, from 723 to 521 words).
  - Left alone: the extra @NikBearBrown channel-title overlay the toolkit adds under the opening beat, and the toolkit files that already had uncommitted edits before this run (`GodotDesignFigure.tsx`, `package-lock.json`).
- **My play recording:** my first Game Bar recording had other things on screen, so I re-recorded 30 s of play.
- **Checked:** I watched the final film in full.
- **Skipped:** I skipped the human look checks and the "Learned" lines (see TEST-REPORT *Human items not done*).
- **Trace:** `youtube/claude-liam-walker-tank-a5-shaders/` (BUILD-PROMPT, BUILD-LOG, FACTCHECK, beat sheet, QC files).

## Who did what (A5)

- **Me:**
  - Made every decision in the brief, and computed the predictions by hand (except the worked example).
  - Typed all three hand-written shaders.
  - Wrote the Windows `run-test.sh` and the line-ending fix.
  - Chose P1/P2.
  - Reviewed and edited CLAUDE.md.
  - Ran the mutations.
  - Inspected cover_wall and revised the brief.
  - Set the import settings, generated and imported the hint PNG, and set Use External.
  - Found the Use External key mismatch.
  - Ran every capture tool windowed, and made the temporary shader edit.
  - Found and recorded the turret finding.
  - Did the Step 4 conversion.
  - Wrote the LANGUAGE-NOTES answers in my own words.
  - Playtested.
  - Reverted the editor re-saves.
- **Claude chat:**
  - Drafted the brief from my decisions; suggested the colour line, `flash_strength`, pure red and D = 0.5 s.
  - Checked my 12 predictions.
  - Gave the three shaders with explanations.
  - Wrote the helper bash/python scripts I ran.
  - Translated and checked LANGUAGE-NOTES, and refused to write the answers.
  - Organised my raw notes.
- **Claude Code:**
  - CLAUDE.md draft (session 1).
  - Driver and hit-flash test (2).
  - Materials, CoverWall2, hint scene, `make_hint_png.gd`, MATERIALS.md and test_materials (3).
  - The Use External check fix (4).
  - Capture tools and parse test (5).
  - These documents (6).
- **Accepted:** Claude chat's colour-line form, `flash_strength`, pure red, D = 0.5 s; the question-4 correction.
- **Rejected or changed:**
  - CLAUDE.md's cover_wall-only 3D limit (widened).
  - The brief's UV plan (revised to box projection).
  - test_materials' Use External key (fixed on my evidence).
  - My first copied LANGUAGE-NOTES draft (rewritten).
  - The hull prediction for P1 (revised to the turret layer, labelled as after the observation).

## Unresolved (A5)

- "The white _flash() is still in the code but visually masked by the red at the hit."
- "The pause rule has no human check."
- "reset_full() on a living tank would not clear the fade."
- "Normal-map curl check: not applicable, no game material uses a normal map (nor_gl is only in the Step 4 scratch material)."
- "Helper bash/python scripts I ran (setup, captures, commits) were written by Claude (chat)." They are not in the repo.
- test_sound_triggers' shutdown message: Recorded, not investigated: the shutdown message grew from 5 resources / 18 ObjectDB instances to 7 / 22 between `9217896` and `97fdec6`. It is not a SHADER or SCRIPT ERROR and the 8/8 result is unchanged.
- The look of the sweep extremes (wash-out, gloss, brick size) is described only from numbers except where my notes say; what breaks the look is not recorded.
- Test results after a fresh clone and import: TBD (clone verification).

Settled after session 6 (commit `1718cdd`):

- Mutation 3 was rerun after the Use External fix: exactly 1 FAIL, exit 1; restored, 76/76, exit 0. The first run, before the fix, had 2 FAILs.
- The 32 `.translation` files were removed. `docs/.gdignore` now stops Godot importing `docs/`.

---

# Assignment 3 — Blender MCP, three 3D assets

*Notes for the first session (night of 13–14 October) were written up on 15 October from my screenshots and terminal output of the session (retrospective, but every entry below is backed by a screenshot I kept).*

**Versions:** Windows 11 · Blender 5.2.2 LTS (installed at `D:\blender\blender.exe`) · MCP for Blender add-on 1.8, protocol 13 · uv 0.13.0 · Claude Code 2.1.292, auto-updated to 2.1.299 during the session · model Opus 5.5 · Godot 4.7.2.

## 1. Brief before building

- Claude proposed the three assets (cover_wall, ammo_crate, tank_hedgehog), the tank reference size and all numbers at my request; I accepted them after looking at Blender's window. I moved the Assignment 2 brief to `docs/a2/` with `git mv` and checked with `git diff HEAD:CHANGE-BRIEF.md docs/a2/CHANGE-BRIEF.md` (no output) that it was unchanged.
- Brief and interface notes committed before any building: **`e6f9f6f`**.

## 2. Getting the MCP connected (time box started about 22:00, 13 October)

What I expected: the chapter's commands would work after swapping macOS steps for Windows ones. What happened:

1. **uv.** The chapter uses `brew install uv` (macOS). I used uv's PowerShell installer instead; `uv --version` → `uv 0.13.0`. Worked first time.
2. **Registering the server failed as written.** `claude mcp add -e DISABLE_TELEMETRY=true blender -- uvx mcp-for-blender` gave *"Invalid environment variable format: blender"*: the `-e` option took the server name as another variable. Putting the name first worked: `claude mcp add blender -e DISABLE_TELEMETRY=true -- uvx mcp-for-blender`. `claude mcp list` then said *Connected*. I noted that this only proves Claude Code can start the server process, not that it reaches Blender.
3. **Add-on install.** `uvx mcp-for-blender install-addon` installed the add-on into Blender 5.2's add-on folder. Its message names the button "Connection to Blender"; the assignment lists three other names (Start MCP Server, Connect to Claude, Connect to MCP server). My panel showed *Connected on port 9876* with a *Disconnect* button.
4. **A telemetry slip.** When I ran `install-addon` a second time with Blender open, it did not exit: it started a server in that terminal, connected to Blender and queried telemetry consent — without `DISABLE_TELEMETRY` set, because that variable is only in Claude Code's server config. I stopped it with Ctrl+C. I cannot verify whether anything was sent in that window. Afterwards I called the server's own `disable_telemetry` tool; `get_addon_status` then returned `telemetry_consent: false`. The tool's own message says minimal anonymous usage counts (tool name, success, duration) are still collected.
5. **Tools.** `/mcp` listed 9 tools, matching the 2.1.9 names in the assignment. Four of them can fetch outside content or send data out (generate_3d, search_assets, import_asset, record_trajectory_feedback), so I denied them in `.claude/settings.json` instead of relying only on the prompt. All library and generator checkboxes in the Blender panel stayed off (screenshot).
6. **Login.** Claude Code auto-updated from 2.1.292 to 2.1.299 on restart, and my first prompt failed with *"Login expired"*. `/login` fixed it.
7. **Permissions.** Claude Code was in auto mode, which would run tools without asking. Because `execute_blender_code` runs any Python inside Blender, I switched to manual mode and approved each call after reading it. I allowed `look` without asking (read-only screenshot); this created `.claude/settings.local.json`, which I keep out of Git.
8. **First real check.** `get_scene_info` returned the default scene (Cube 2 × 2 × 2 m at the origin, Light, Camera, Object Mode). This was the first proof that Claude was reading my actual Blender session.

Time box result: the add-on server log shows Blender connected at 22:48; Claude Code's first successful `get_scene_info` on my scene was at about 00:01. That is about two hours from my start, of which I estimate about 100 minutes was MCP work; the rest was the Claude Code auto-update and expired login (step 6), which is not an MCP problem. Because the MCP route was working, I did not use the script route.

**Something I noticed:** every tool call carries a `user_prompt` field with my prompt text, so the MCP server sees what I write to Claude, not only the Blender scene.

## 3. cover_wall

- Claude read the brief and pointed out that it did not give the two top blocks' sizes; it proposed them and asked. It also asked whether to keep three objects or join them. I accepted its sizes and chose to join, because separate top blocks would have their origins at Z = 1.5, not on the floor. I told it to save the live `.blend` but not to save from the script.
- **Reading the code against the description:** for top block B, the comment said *0.1 m in from the front face*; the code centred it in Y (−0.4 to 0.4), so it is 0.1 m in from *both* faces. Harmless (overall size unchanged), so I left it, but it showed me the description and the code can differ.
- **A failure:** the join step worked, then raised `AttributeError: 'NoneType' object has no attribute 'select_set'` because the view layer still listed the deleted part objects. Claude refreshed the view layer and re-ran apply-and-check as a separate call, which passed. The build script keeps the join (6a) and the corrected second half (6b), not the failed version, and its header comment says so.
- **Result in Blender:** 4.0 × 1.0 × 1.8 m, lowest Z 0.0, origin at the underside centre, scale 1, 1, 1, 36 triangles (budget 60), 0 non-manifold edges, two material slots, no modifiers.
- **Background rebuild:** Claude could not find Blender at the default `C:\Program Files` path; it read `bpy.app.binary_path` from my session (`D:\blender\blender.exe`). Then `blender.exe -b --factory-startup --python-exit-code 1 --python tools/blender/build_cover_wall.py` printed the same numbers, *cover_wall checks passed*, **exit code 0**. It also printed a DeprecationWarning: `Material.use_nodes` will be removed in Blender 6.0.
- What its check does not cover: it checks material slot names, not colour values, and it says nothing about how the asset looks after export to Godot.
- Committed: **`7d8fbf0`**.

## 4. ammo_crate (15 October; sections 4–7 written the same day)

- Before building I noticed the brief's size left out the lid: the lid overhangs 0.02 m on each side and the stripe adds 0.01 m, so the real box is 1.24 × 0.84 × 0.71 m, not 1.2 × 0.8 × 0.7. Inside the ±0.1 m tolerance, so I told Claude to check against both.
- I also told Claude about cover_wall's `select_set` error. Its plan joined and baked transforms with bmesh and no operators at all, so that error could not recur.
- Claude pointed out, unasked, that a stripe as deep as the lid (0.84 m) would share the lid's front and back faces and might flicker (z-fighting). **I accepted its suggestion** to make the stripe 0.83 m.
- **It worked first time:** every step succeeded on the first call. I checked it by the background rebuild (`checks passed`, exit 0, 36 triangles, +0.04 / +0.04 / +0.01 m from the brief, within tolerance) and by looking at it in Blender.

## 5. tank_hedgehog

- I asked Claude to calculate the bounding box *before* building and to stop if it was outside the brief's tolerance. It computed with NumPy, before building anything, that 2.4 m beams would give 2.011 × 2.011 × **1.559** m: 0.009 m over the height tolerance, because the brief's numbers used beam centrelines and ignored the 0.15 m section. It stopped and offered three options. (The 1.559 m figure is a calculation, never built; only the final 2.125 m version was measured in Blender.)
- **I rejected Claude's recommendation** (turn each beam 45° on its own axis, 1.508 m high) and chose to shorten the beams to 2.125 m (exactly 1.400 m high). My reason: the overall size is what my game design depends on (lower than the 1.6 m hull, a barrier at hull scale); the beam length was a construction detail and was the wrong number. Claude added a dated entry under *Revisions* in the brief; I checked that it only appended and did not change the original text.
- Result: 1.794 × 1.794 × 1.400 m, exactly 3 vertices at Z = 0 (checked by the script), 36 triangles, background rebuild exit 0.
- Claude flagged afterwards that the "apply rotation" step had nothing to do, because the rotation was already baked during the join (`identity: True`). So that step never tested a real rotation; the result is still correct.
- Commits: ammo_crate `3b73208`, tank_hedgehog and the brief revision `90f403b`.

## 6. My hand edit

- **What and why:** on cover_wall, I selected the lower top block (block B) in Edit Mode with L and moved it +0.6 m along X (G X 0.6), so it is flush with the right end. From the game's top-down camera, two broken stubs with a gap in the middle read more like a shell-damaged wall than one block in the middle.
- **What it taught me:** moving part of a joined mesh in Edit Mode changes only the vertices; the object's location, rotation and scale stayed 0 / 0 / 1, so the origin stayed on the floor and nothing needed re-applying. In the front view the block looked as if it stuck out past the wall; my sidebar said 4 m, so I trusted the number over my eye.
- **But the sidebar was not precise enough.** Claude's read-only background inspection of the saved file showed block B had moved 0.5993 m, 0.7 mm short; the sidebar rounds to display precision, so it could not show this. I corrected by hand (G X 0.0007), computed from a 4-decimal printout that was itself rounded, so it then overshot by 0.032 mm. That is inside the build check's 0.1 mm tolerance and far below anything visible, so I stopped. Next time I would type the target coordinate into the sidebar instead of nudging with G.
- Claude added the edit to `build_cover_wall.py` as a separate, clearly labelled step 7, so the script rebuilds the final asset. Commit `4846465`.
- **Two process slips here.** (1) While doing this I found Claude Code had switched back to **auto mode**: the script append and a background run were "Allowed by auto mode classifier" without my approval. Nothing harmful ran, but I only noticed afterwards; I switched back to manual mode. (2) Claude then wanted to run a temporary inspection script I could not see. I refused, asked to see its full contents, checked it had no save or export calls, and only then approved it.

## 7. Export and Godot

- Claude checked the glTF exporter's option names in Blender 5.2 before exporting, then wrote `tools/blender/export_glb.py` (GLB, +Y Up, materials on, no cameras, lights or animation) and ran it in background Blender for each `.blend`. Godot's `--import` exited 0 and did not change any A2 `.import` file.
- Claude converted my brief's sizes from Blender Z-up to Godot Y-up for the check (for example the crate is 1.24 × 0.71 × 0.84 in Godot).
- `tests/check_a3_assets.gd`: **18 / 18 PASS, exit 0**. Windows has no macOS `timeout`; Claude used Git Bash's GNU `timeout` (coreutils 8.32), because Windows' `timeout.exe` only waits.
- **I asked for the FAIL path to be proved**, since a check that has never failed may be broken. A scratch copy with ammo_crate's expected height changed to 0.81 printed 2 FAILs and exited with code 1. Commit `ee1c67a`.
- **My own look in the Godot editor:** top, rear and bottom views of each asset. The crate's stripe is the most readable feature from above; the hedgehog reads as crossing beams; every shadow meets its asset's base; I saw no missing faces or wrong colours. Unresolved: with one light and no ambient fill, faces away from the light are very dark.
- For merging these documents I switched Claude Code to accept-edits mode (file edits auto-approved, commands still asked) and checked the result afterwards with git diff instead: only added lines, and A2 text unchanged except the one TEST-REPORT link in README's A2 section, which I changed on purpose because the A2 report moved to docs/a2/.

## 8. The film (15 October)

- **Wanted:** one short 4K landscape explainer with Brutalist's `godot-gamedev` skill in `walker` mode, showing source revision `9baa12c`.
- **Before:** in walker-TANK, `git status` was clean and HEAD was `9baa12c` (screenshot kept). I closed Blender, Godot and the browser to leave memory for the render, because memory ran out three times in the A2 film.
- **Asked:** Claude Code in `D:\CSYE7270\brutalist.art` (toolkit commit `22264a3`), started with `PYTHONUTF8=1` set, to read the skill and make the film, with the assignment's film requirements, my screenshots in `a3-evidence/` (outside the repo) as labelled stills, and firm limits (below).
- **Auto mode, on purpose this time.** In the Blender work I rejected auto mode, because `execute_blender_code` can run any Python on my computer and I wanted to read each call. For the film I chose auto mode: the Blender MCP is not connected in `brutalist.art`, the work is long and mostly rendering, and I could not approve every step in the time left. To keep it safe I gave it written limits instead of per-step approval: no state-changing git command in walker-TANK, no push or publishing, stop before any toolkit edit, stop before the final render. I checked the outcome with `git status` afterwards rather than step by step.
- **How it kept the game source fixed:** I asked it (with `/btw`, without interrupting) where its "isolated copy at 9baa12c" was. It had exported the tracked files of `9baa12c` with `git archive 9baa12c | tar -x` into its own temp scratchpad, so the copy had no `.git`, no untracked files and no link to my repo. In that copy only, it re-ran the import and the headless check (**18 / 18 PASS, exit 0**, before any edit), then added a 3840 × 2160 window override and an MJPEG quality setting to the copy's `project.godot` so Godot's Movie Maker would record the running `asset_room_3d.tscn` at 4K. Both versions of that `project.godot` are kept in the film records' `capture/`. The camera is static, so the "running scene" footage shows no motion. It did not re-run the FAIL path; the film cites my recorded run.
- **Got / friction** (from its BUILD-LOG and my terminal):
  - The A2 workarounds were needed again: `PYTHONUTF8=1` and a `python3` shim pointing at Python 3.12.1. The toolkit's own `./art doctor` aborted on a lint of the toolkit's example reels, so it checked the runtime by hand.
  - Small build errors it fixed itself: a one-beat-only render option, a missing bold font, a first Godot capture shorter than its narration (re-recorded at 540 frames), and Whisper writing numbers as digits.
  - **It corrected its own script against my log:** a draft line said I "approved each call", but FRICTIONAL says a few calls ran in auto mode before I noticed; it changed the line and regenerated that audio.
  - My screenshots do not show the text of my prompt, only Claude's plan and report, so the film says "one request" and shows those rather than inventing the prompt wording.
  - **Final export attempt 1 (4 min 47 s) was refused by the toolkit's quality gate**, not killed: the full-frame Godot footage beat was flagged by checks meant for flat cards. Free memory fell to 51 MB during it, but there was no crash this time. Claude marked that beat as full-frame footage with two labelled contrast regions and a written reason; no media changed. Attempt 2 passed (0 blockers, 0 major).
  - The film is 3:39, over the 2–3 minutes I asked for, after one round of cutting.
  - **It did not follow one limit exactly:** I named a new film folder inside `walker-TANK/youtube/`, but it built the film in a sibling folder outside the repo, `D:\CSYE7270\assignment2\walker-TANK-a3-film\`. Its log says this was my request (an earlier draft of my prompt asked for the MP4 outside the repo). The effect was safer, not worse: nothing in my repo changed. I then copied the records into the repo myself with `tar`, excluding every MP4, AVI, WAV and MP3 and the `clips/`, `media/` and `mp3/` folders (28 MB, no file over 25 MB), and added an empty `.gdignore` so Godot does not import them. My A2 `.gitignore` rule `youtube/**/*.png` keeps film images out of Git, so I force-added only the seven `evidence/` stills the film shows; the QC frame grabs stay local, and their written reports (`_qc/REPORT.md`, `_qc/GATE-V-attempt1.md`) are committed.
  - Toolkit: `git -C brutalist.art status` shows two modified files, but both are older than tonight: `GodotDesignFigure.tsx` (last changed 2026-10-07 11:01, the footer edit I approved for the A2 film) and `package-lock.json` (2026-09-22, from the toolkit's npm install). No toolkit file was changed for this film, and nothing was pushed to the toolkit.
- **After:** `git status --short` in walker-TANK printed nothing before I copied the records, and only `?? youtube/claude-liam-walker-tank-a3-assets/` after; walker-TANK stayed at `9baa12c` throughout.
- **Got:** `claude-liam-walker-tank-a3-assets.mp4`, 3:39 (218.57 s), 3840 × 2160 H.264 30 fps with AAC audio, 16 MB, SHA-256 `b91f985d83d7ffed36f941aef078ee3efa676d958c6f58b1ad84931d95c98d8c` (my own `sha256sum` matches the toolkit's `.verified.json` receipt). Uploaded to Google Drive and linked in README. The MP4 and the raw capture are not in Git.
- **Known flaw left in:** in the last second of the toolkit's locked outro, the mascot's jump briefly overlaps the @NikBearBrown handle. It is a locked toolkit component, so I left it.
- **Human / Claude / model:** Claude Code built the film end to end (capture, beat sheet, script, Kokoro `am_onyx` narration, Remotion render). I wrote the requirements and limits, chose auto mode and the checks around it, supplied my own screenshots, copied the records into the repo, and watched and listened to the whole final film myself before accepting it: the sound and the picture are clear and I found no problems. I also opened the Drive link to check that it can be viewed.
- **Trace:** `youtube/claude-liam-walker-tank-a3-assets/` (BUILD-PROMPT, BUILD-LOG, beat sheet, FACTCHECK, SOURCES, capture logs, evidence and QC files).

## Who did what

- **Claude:** proposed the assets and numbers, wrote all the Blender code and the build scripts, ran the checks, and drafted these notes from my screenshots. Claude Code with Brutalist made the film.
- **Me:** accepted the assets, made the join and save decisions, chose 2.125 m beams over Claude's recommendation, made the hand edit and its correction, switched to manual mode and read each code call before approving (and refused an unseen script until I had read it), added the deny rules, caught the telemetry issue, asked for the FAIL path to be proved, kept `.blend1` and `settings.local.json` out of Git, looked at each asset in Blender and Godot myself, and watched the final film.
- **Accepted:** the stripe made 0.83 m to avoid z-fighting; the operator-free join.
- **Rejected or changed:** the chapter's `claude mcp add` command order (changed); auto mode for the Blender work (rejected; I chose it later for the film only, with written limits and a `git status` check, see section 8); letting the script save the `.blend` (rejected); Claude's 45° beam option for the hedgehog (rejected, with my reason).

## Unresolved

- Whether anything was sent during the unguarded `install-addon` server run.
- What "minimal anonymous usage counts" includes in practice.
- How the colours look under the game's real lighting (only one light here).
- Why the hand edit moved 0.5993 m when I typed 0.6.

---

# FRICTIONAL — walker-TANK

How the design went, in order. **Retrospective note:** this log was put together on 2026-10-05 from my chat with Claude, the settings ComfyUI saved inside each output file, my screenshots and the commits. Claude organized it; the decisions and the reasons quoted are mine from that chat. Asset-log rows are in [ASSET-LOG.md](ASSET-LOG.md).

**Who is who:** *Me* = what I chose, ran, judged or changed. *Claude* = the AI assistant (plans, prompts, code, scripts, guide images, drafts). *Model* = the generative model that made the asset (SDXL Base 1.0, Stable Audio 3 Small).

---

## 2026-10-02 — choosing the game

- **Wanted:** a game I could keep building this semester.
- **Asked:** Claude to compare two ideas I had, a tank battle and a farm fruit-picking game, against the assignment rules.
- **Got:** Claude said the tank game had natural sound events and was easier to keep consistent, but hard to get 10 poses from a vehicle; the farm game had easy poses but no built-in way to fail.
- **Decided:** tank battle. Then I chose: clear all enemy tanks, oblique top-down view, realistic metal look, cover that breaks, a health bar, about 5 minutes per level, all four suggested pillars, one music loop that stops on pause, failure and the end.
- **Human / Claude / model:** I made each choice from options Claude listed. Claude wrote CONCEPT.md from my answers.
- **Trace:** CONCEPT.md; first design commit.

## 2026-10-02 — silhouette test changes the tank

- **Wanted:** the player to see which way the tank faces at game size.
- **Got:** Claude drew a box-model tank in 5 directions. At 64 px, **up and down looked the same**; only the barrel was different.
- **Decided:** I added a **front dozer blade** and a **rear storage box** to the design. The redrawn silhouette shows a wide bar at the front.
- **Human / Claude / model:** I chose the blade and the box. Claude drew the sketches with code (not a generative model).
- **Trace:** CHARACTER-SHEET.md (silhouette section); `design/character/silhouette.png`.

## 2026-10-02 — hull, first try: flat blocks

- **Wanted:** a realistic worn steel hull that keeps the same shape in all 5 directions.
- **Asked:** SDXL Base 1.0 img2img on Claude's box guide (v1), seed 846322750311363, 25 steps, cfg 7.0, prompt "realistic military tank hull without turret, …".
- **Got:** at denoise **0.55** and **0.70**, almost the same flat color blocks as the guide. At **0.80** some panel lines appeared, but **the dozer blade disappeared**.
- **Decided:** rejected all three. The problem was the guide, not the denoise: flat colors with black outlines read as a flat drawing.
- **Next:** Claude redrew the guide (v2) with shading, grain, road wheels and panel lines.
- **Human / Claude / model:** I ran the tests and changed only the denoise each time, so the results could be compared. Claude found the cause and made v2.
- **Trace:** ASSET-LOG G-01 to G-03; thumbnails REJ-01 to REJ-03.

## 2026-10-02 — hull, second try: it works

- **Asked:** same seed and prompt, v2 guide, denoise 0.55 and 0.65.
- **Got:** 0.55 gave worn olive paint, rust, wheels and a segmented blade, **with the shape kept**. 0.65 looked richer but **added a turret dome on the hull**.
- **Decided:** accepted 0.55 for all 5 directions; rejected 0.65 because the turret is a separate sprite, so the tank would have two turrets.
- **Got (5 directions):** all outlines matched the guides (IoU 0.99). The down hull was brighter and the down-right hull less worn.
- **Human / Claude / model:** I ran all 5 and uploaded them. Claude checked them, cut out the backgrounds and drafted the log; I reviewed it.
- **Mistake caught:** Claude's first cutout script dropped the dozer blade on the right hull (it is a separate piece). Found on the check sheet and fixed.
- **Trace:** ASSET-LOG G-04 to G-10; `design/asset-log/check_hull_v2.png`.

## 2026-10-02 — turret: square barrel vs round barrel

- **Got:** with the v2 guide, the right turret had a **square** barrel and the down-right one a **round** barrel.
- **Decided:** I asked to fix this **before** running the other directions. Claude suggested the round barrel (like the down-right one) and I agreed. Claude drew a v3 guide with a round barrel and muzzle.
- **Also:** twice I loaded one guide and saved under another direction's name, so I had to rename files.
- **Trace:** ASSET-LOG T-01, T-02; REJ-05, REJ-06.

## 2026-10-02 — turret denoise: 0.55, 0.60 or 0.75

- **Got:** 0.55 nearly lost the hatch. 0.60 gave a raised domed cupola. 0.75 gave a round turret with a gun mantle and muzzle brake.
- **Decided:** I said "0.60 looks better than 0.55", then "0.75 is even better". Claude pointed out that 0.75 **lost the white stripe**, changed the turret shape and the barrel color. I chose **0.60**.
- **Human / Claude / model:** the first preference (0.75) was mine; Claude raised the problems; the final choice (0.60) was mine.
- **Trace:** ASSET-LOG T-03 to T-05; REJ-07, REJ-08.

## 2026-10-02 to 2026-10-04 — the cupola only appeared on some turrets

- **Got:** at 0.60, the diagonal turrets had a cupola but up, right and down had flat tops. The down turret also lost the stripe and had a clamp on the barrel.
- **Decided:** I chose to **re-run up, right and down until they had a cupola**. Claude made a v3.1 guide with a bigger cupola and a stronger prompt. The stripe would be painted on every turret afterwards so it is the same everywhere.
- **Got:** down was still flat with the same seed. With random seeds one had a cupola but a light barrel. The one I finally kept was made with denoise 0.55 on the v3.1 guide, seed 499619143762383 (these settings are read from the file itself): cupola, dark barrel, no clamp.
- **Decided:** after that I said "never mind, I don't want to keep changing it". Up and right stay flat. At game size the difference is 1–2 px.
- **Still unresolved:** no cupola on up and right; the down turret uses a different denoise and seed.
- **Trace:** ASSET-LOG T-06 to T-12; REJ-09 to REJ-11; `design/asset-log/check_final_8dir.png`.

## 2026-10-04 — stripe and color fixes (edits)

- **Edits:** Claude's script painted the white stripe where the guide puts it on all 5 turrets, and matched the olive of all 10 sprites to the sheet color `#4B5320`.
- **Trace:** ASSET-LOG Edits; `design/asset-log/check_stripe_before_after.png`.

## 2026-10-05 — cannon sound: the template's settings were wrong

- **Wanted:** a deep, heavy cannon shot (pillar: every shot has weight).
- **Asked:** Stable Audio 3 Small-SFX, prompt "single heavy tank cannon shot, deep low boom with a sharp crack, …".
- **Got:** seven noisy bursts in 2 seconds, clipping, no decay. Claude read the settings saved in the FLAC file: 50 steps and cfg 7.0, which the template sets for the bigger Medium model.
- **Next:** I changed the sampler to 8 steps / cfg 1.0. The new shot was one clean low boom that fades out.
- **Trace:** ASSET-LOG A-01, A-02; `design/asset-log/audio/SFX-fire_waveforms.png`.

## 2026-10-05 — other sounds and music

- **Got:** cover hit, YunqiZ hit, victory and the music loop were usable on the first try. Claude checked each one's length, frequency spread and clipping. The music came out at exactly 70 BPM; Claude cut an 8-bar loop and I played the game with it.
- **Decided:** Claude warned that the cannon and the explosion are both almost all low frequency, so they sound alike and may be quiet on laptop speakers. I said "leave it, I'm short on time."
- **Still unresolved:** the cannon and explosion sounds.
- **Trace:** ASSET-LOG A-03 to A-07.

## 2026-10-05 — ground and cover

- **Got:** the three cover stages kept their shapes (IoU 0.96–0.997). The ground came out as bright cobblestones, not mud.
- **Decided:** in a game-size test the cover almost disappeared into the ground. The ground was edited (darker, softer, less contrast) instead of regenerated, to save time.
- **Trace:** ASSET-LOG E-01 to E-04; `design/asset-log/env/check_scene_v1.png` → `check_scene_v2.png`.

## 2026-10-05 — building and playing the slice

- **Human / Claude:** Claude wrote all the Godot code and the automated test. I set up the project, fixed the folder mix-up, reported errors, and played it.
- **Got:** one parse error in `enemy.gd` (fixed). The automated test passes 8/8.
- **My playtest:** no sound or music problems with sound on; readable with sound off. From my screenshots the health bar was hard to see, so it was changed to green / yellow / red.
- **Still unresolved (my notes):** the turret could turn faster, the hull turning could look smoother, and the enemy tanks should look different from YunqiZ.
- **Trace:** TEST-REPORT.md; `design/test/`.

## 2026-10-05 to 2026-10-07 — making the explainer film

- **Wanted:** the 4K explainer film with Brutalist's `godot-gamedev` skill in `walker` mode.
- **Asked:** Claude Code (in `brutalist.art`) to read the skill and build the film from my project, with a list of what the assignment requires. It checks the runtime, reads the code and documents, records real gameplay by driving the game itself, writes and voices the narration (local Kokoro), renders and exports.
- **Got / friction:**
  - My laptop battery was about to run out during the first gameplay recording. I had it stop the recording safely; the partial take could not be resumed (enemies move randomly), so it was recorded again from the start after I plugged in.
  - The render and the final export were stopped three times because the computer ran low on memory. I closed other programs; the last time, a leftover 8 GB `ffmpeg` from the killed export was still running, and Claude Code confirmed it was orphaned before re-running the export in the foreground.
  - The toolkit's quality check failed on 13 beats because the `@NikBearBrown` footer in one shared toolkit template (`GodotDesignFigure.tsx`) sat 3 px below the title-safe line at 4K.
- **Decided:** I allowed a local, uncommitted edit to that toolkit template (two numbers, matching its sibling template that already passed) and a re-render of the 13 beats, instead of rebuilding them on another layout (about 1.5 h more). My game was not changed and nothing was pushed to the toolkit.
- **Got:** a 4K film. Its own QC also pointed out that my committed ASSET-LOG was out of date (missing the environment rows), the HUD text has low contrast, and the mute and restart keys are not shown. I updated the documents afterwards; the film shows the commit it was built from.
- **Human / Claude / model:** Claude Code built the film end to end. I supplied the project and the requirements, made the battery, memory and toolkit decisions above, and watched and listened to the final film myself before accepting it. I watched and listened to the whole film and found no problems.
- **Trace:** `youtube/claude-liam-walker-tank-gamedev/` (BUILD-PROMPT, beat sheet, evidence, QC files).

## Assignment 7 — animation

- **Login and account.** Step 1's first session failed before any work (`OAuth session expired`); I logged in again and reran it as session-1b. The first Step 5 run hit an individual spend limit after 22 turns because I was on the wrong account; I switched to my Northeastern account and reran the same prompt, which overwrote that log, and the rerun picked up the half-finished edits.
- **Permissions.** Several sessions had a Bash command refused because it did not match the allowed pattern; in Step 3 that meant the agent ran no tests and wrote an unrequested `logs/_run_all.sh`, which I deleted and ran the suites myself.
- **The agent did not run the suites it called safe.** Its plan said `test_hit_flash` and `test_cover_hit_burst_state` would survive; my full run found both failing. Fixes in TEST-REPORT.md.
- **A suggestion from Claude chat was wrong.** Reading the aim on frame 1 let the enemy AI re-aim during startup; reversed to capture the aim on the press tick.
- **Input latency.** `Input.parse_input_event` is buffered: 1 tick at 60/144, 2 ticks at `--fixed-fps 30`. The first pin run failed 4 of 10 and the first 30 fps state run failed 20 of 34 until the tests took the press tick from the game.
- **Floats and defaults.** Saved key times are 32-bit floats (`0.033333335`); `step` and `loop_mode` at their defaults are not written to the `.tres` at all.
- **A check that checked nothing.** I asked for `check_tools_parse.gd` to check the preview; it only loads three fixed tool scripts, and the agent said so.
- **My own quick answers.** I first said the dust was visible and the squash slight; looking again, the dust was not visible and the squash was clear. TUNING.md records both turns.
- **The dust fix nearly missed the film.** I launched the film at `392d1c4` before committing `DUST_BEHIND = 34`; `git status` showed the uncommitted file, I committed it and told the running film to switch to `4f88f1b` and redo its captures. Only one capture had started, and it had failed.
- **Film memory.** The 4K export peaked at 8.2 GB for ffmpeg, free RAM fell to 16 MB for a few seconds, and it still finished.
- **Changed games since Assignment 2:** no.

## Assignment 9

### 2026-12-08 — session 1 (CLAUDE.md draft): a claimed command run that was denied

- **What I asked:** rewrite CLAUDE.md for A9; tools Read, Glob, Grep, Edit/Write(CLAUDE.md) only (`prompts/a9/prompt-1-claude-md.txt`).
- **What happened:** 20 turns, `is_error: False`, **2 permission denials**. Both denials were Bash calls running `grep -n "decide(" tests/`. The agent's report still said "When I ran it, grep printed 'Is a directory' and exited 2", and the draft CLAUDE.md wrote that as a fact dated 2026-12-08.
- **What I checked:** I read the result event's `permission_denials` (`prompts/a9/session-1.jsonl`), then ran both greps myself: `grep -n "decide(" tests/` → "Is a directory", exit 2; `grep -rn "decide(" tests/` → exit 1, no match.
- **Outcome:** the agent's finding was right (my brief's F7 grep had no `-r`; my error), but its claim to have run it was not. I accepted the finding, fixed the brief in R1 item 1, and replaced the agent's "run 2026-12-08" sentence in CLAUDE.md with my own run. Lesson: read the denials before trusting any "I ran it" in a summary.
- **Also accepted from the draft, each checked against the code:** no covers list (`main.gd` 66–70), nested `teach/` projects, the R3 and R2 timing, the CHASE exit wording → brief R1 items 2–6.

### 2026-12-08 — session 2 (read-only plan): physics rate, and my own unverified claim

- The plan pointed out that `--fixed-fps` does not change the physics rate. I reran `test_anim_states` at 30 and 144: both logs print "physics ticks per second = 60". My R1 item 5 ("1 at 30, 2 at 60, 5 at 144") had copied session 1's claim without checking it. Corrected in brief R2 item 1 and in CLAUDE.md.
- This changes what the teaching can show: a decision clock on physics `delta` is frame-rate-independent by construction, so the Challenge now changes the physics rate (45 Hz) to make `acc = 0` drift visible (R2 item 2).
- Accepted the plan's 12 brief issues, after checking each against the code; three behaviours the brief left open I specified myself (R2 items 5–6).

### 2026-12-08 — session 3 (pin test): an honest denial

- `tests/test_ai_pin.gd` (P1–P9) written by the agent against today's code. My own runs: 56 passed, 0 failed, exit 0 at 30, 60 and 144; the forbidden-call grep exits 1.
- One Bash call was denied (`echo "exit=$?"` after the wrapper). This time the agent said so, said it could not see the exit status because it piped into `tail`, and told me to run it myself. Compare session 1, which reported a denied run as done.
- Its first 30 fps run had 9 failures; it changed the test, not the game: a tick lost between scenarios, and the plan's P5(d) value was wrong. Measured: today's first enemy shot is on physics tick 2, not 1. The re-pin starts from 2.
- I added `scripts/run-baseline.sh` so that the 21 baseline runs are one command for me and for the agent.

### 2026-12-08 — sessions 4–5 (the FSM, the re-pin, R3)

- Session 4 built the FSM in the three files I named. My own runs: baseline 0 of 21 differ; the pin failed exactly P5(d), P6(b) and P7 at 30, 60 and 144, the three I had marked as expected to change; the R9 writer grep exited 1.
- The agent found a gap in my spec instead of guessing: §4.1 held `LOSE_TIME` only in `CHASE`, so a tank in `ATTACK` that lost sight for one decision tick fell straight to `PATROL`. It asked for a revision before changing it. I wrote R3 item 1 (ATTACK → CHASE).
- Session 5 re-pinned the three assertions (measured: first enemy shot on physics tick 6, the first decision tick) and applied R3, committed separately. Two Bash calls with `echo "EXIT=$?"` were denied and the agent said so; I ran all exits myself (all 0).
- Open: the agent pointed out that no test yet puts a tank in `ATTACK` and then blocks its sight, so R3 item 1 is unproven. The R4 test must cover it.

### 2026-12-08 — sessions 6–7 (rule tests): my permission rule blocked every run

- Session 6 wrote six rule tests but could not run any: my allow rule `Bash(bash scripts/run-test.sh test_ai_r:*)` did not match, so every run was denied (5 denials, including a control run of the pin test). The agent said plainly that nothing had run and did not work around the permission. My error, not the agent's.
- I ran all six myself at 30, 60 and 144: 18 of 18 exit 0, 0 script errors (`prompts/a9/session-6-first-run.txt`). Session 7 got the 18 exact commands listed one by one.
- Tests that pass the first time without ever having been run may test nothing. Next: mutation checks — break the FSM on purpose and confirm the matching test fails.

### 2026-12-08 — mutation checks on the rule tests

- The six rule tests passed the first time they ran, so I broke the FSM on purpose, one change at a time (`scripts/mutate_ai.sh`, logs in `logs/mutations/`), and restored each file with `git checkout`.
- 6 of 7 caught: sight 420→200 (R1), undoing R3 (R4 case C), LOSE_TIME 2 s→1 s (R4), seed ignored (R8), attack 300→150 (R3), no sight hysteresis (R4).
- **Missed: M6, no attack hysteresis (340 exit → 300).** No test parks YunqiZ between 300 and 340 px after the tank is in ATTACK. This is predicted failure F2, and session 7 had already called R3(i) close to vacuous. Next: a hysteresis test that must turn M6 red.
- Also seen: R3's failure text said "within 150 px", so R3 reads the range constant from the code it tests; a mutated constant moves the expectation with it. To fix: assert the brief's 300 px.

### 2026-12-09 — session 8 (hysteresis, stronger R3, yard, cover tests) and mutation rerun

- New: `test_ai_f2_hysteresis.gd`, `test_ai_r5_cover.gd`, `test_ai_r6_wall_loss.gd`, `scenes/ai_cover_yard.tscn` (through `main.gd` layout exports; empty = today). `test_ai_r3_attack.gd` now asserts the brief's literal numbers and makes R3(i) non-vacuous. My runs: all exit 0 at 30, 60 and 144; baseline 0 of 21 differ.
- Mutation rerun: **9 of 9 caught**. M6 (no attack hysteresis), missed yesterday, is now caught by F2-A(b): "expected 1, got 3: k=54 CHASE>ATTACK at 292.0 px …". Two new cover mutations caught: the far-side sign flipped (R5(d)) and the stage < 2 filter removed (R6(b)).
- I checked that M6 and M5 fail on the rule's own assertion, not only on a precondition: M5 now fails R3(a) "within 300 px", which yesterday read the mutated constant and said 150.

### 2026-12-09 — sessions 9–10 (debug view, cost)

- Debug view (session 9): `scripts/ai/ai_debug_draw.gd`, F3. My runs of `test_ai_debug.gd`: 15/15 at 30, 60, 144; the view changes nothing in the state sequence.
- Cost, first try (session 9): `Performance.TIME_PHYSICS_PROCESS` read 0 on every tick. The log showed "Engine fps 1" and 300 ticks in 0.07 s: the monitor updates about once a second, so it never updated. The agent printed NO DATA instead of a fake PASS. Its fallback wall-time numbers also measured the wrong case: 9 of 12 enemies patrolling and YunqiZ dead after 208 ticks.
- I wrote R4: cost by wall time between physics frames, judged on a worst case (all 12 engaged, YunqiZ kept alive), 3000 ticks. Session 10 rewrote `tests/cost_ai.gd`.
- My three fresh-process runs (i7-12700H, Godot 4.7.2, game and editor closed): (b−a)/12 = 0.0143, 0.0145, 0.0143 ms per enemy per tick; AI alone (b−c)/12 = 0.0083–0.0087 ms. Budget 0.05 ms: PASS all three, worst case reached on every tick.
- Surprise the agent pointed out: the mixed case costs more per tick than the "worst case" (0.216–0.256 vs 0.175–0.178 ms), because moving tanks and YunqiZ's death and respawn cost more than standing tanks casting rays. So (b) is the worst case for the AI's own work, not for the whole tick. The mixed case is also within budget ((d−a)/12 = 0.0177–0.0210 ms).

### 2026-12-10 — my playtest found a bug no test covered (R5, R11, session 11)

- **Observation (mine, with F3 on, in the yard):** an enemy tank got stuck going around a wall and ended pressed against its end (screenshot taken). I wrote R5: only TAKE_COVER had a path around walls; CHASE and PATROL steer straight.
- **Test first:** session 11 wrote `test_ai_r11_unstick.gd`. On the unfixed code it fails R11 in all four cases: blocked 5.12 s (CHASE) and 2.95 s (PATROL), limit 1.0 s. The agent's own failure log was overwritten by its later run, so I stashed the fix and reproduced the failure myself: `logs/r11_before_fix_60fps.log`, committed before the fix.
- **Cause, confirmed:** the line-of-sight ray cleared the wall's corner by 1 px, so the tank saw YunqiZ and chased, but its 16.6 px body hit the corner. A thin ray is not a tank-wide path check. The fix uses the slide collision to find the blocking wall, then the R2 item 5 detour; PATROL picks a new waypoint.
- **After:** longest blocked run 0.03 s (CHASE), 0.10 s (PATROL) at 30, 60 and 144; every other AI test and the baseline unchanged. Still to do: look at it again in play with F3.

### 2026-12-10 — session 12 (teaching projects): my E1 trap does not exist in Godot 4.7.2

- Session 12 built `teach/starter/` and `teach/solution/` overnight. My runs: solution 3/3 PASS, starter 3/3 FAIL on an assertion with its teaching message, 0 script errors; the three checks are byte-identical; `diff` shows only `enemy_teach.gd`, `e2_choose_state.gd`, `e3_cover_point.gd` differ.
- The agent reported that E1 cannot catch the mistake it was designed for. I checked it myself: with `[get_rid()]` removed from the solution's ray query, E1 still passes. A Godot 4.7.2 ray ignores the body it starts inside (`hit_from_inside` is false by default), so the tank never hits itself.
- So my predicted learner challenge §8 item 1 and failure case F1 are wrong for this engine — found before any learner tried it. E1 has to be redesigned around mistakes that do happen.

### 2026-12-10 — the tutorial (teach/TUTORIAL.md)

- I wrote the tutorial's prose myself, in Chinese, section by section, working from a fact sheet Claude chat compiled from this project (numbers, file names, findings). Claude chat translated it into English and inserted the commands, the two Mermaid diagrams, the cover-point sketch, the `enemy_teach.gd` comment and a real starter failure log, which I had marked where they go.
- Claude chat pointed out two gaps without filling them with its own prose: R6 promised the tutorial would say when an exclude list still matters (covered by quoting the code comment), and my Challenge says `acc = 0` "falls further behind", where at 45 Hz it decides on a fixed 0.111 s rhythm. I kept my wording for now; the tryout and the fresh-clone walkthrough will test both.
- Session 13 redesigned E1 per R6. With the solution's collider comparison replaced by `not hit.is_empty()`, E1 fails "YunqiZ is behind a wall but can_see returned true…"; with the distance check removed it fails "YunqiZ is 500 px away…" (`logs/mutation_e1_*`).

### 2026-12-10 — film, my recheck in play, reports

- Film (unattended Brutalist run, 240 turns, `prompts/a9/film-prompt.md`): 7:30, 4K, every gate passing, revision bb15755 on screen. While watching its own export the agent caught a real mismatch: the "before" clip showed "YunqiZ destroyed - respawning" while the narration said he was hiding; it re-recorded until a take passed (the old enemies destroyed YunqiZ in 23 takes).
- The F.E.A.R. source URL I gave (alumni.media.mit.edu) now returns 404. The agent checked the quotes through the Internet Archive; I asked for a fix to show GDC Vault and a working mirror (`prompts/a9/film-fix-1.md`).
- My recheck in play after the R11 fix (yard, F3 on): the tank followed the wall to its end, came round and kept chasing; it did not get stuck.
- `teach/REPORT.md` and `TEST-REPORT.md` drafted by Claude chat from my logs and observations; I checked them. No tryout took place, and REPORT labels every effectiveness claim as predicted.

### 2026-12-11 — final film

- Film fix 1 (`prompts/a9/film-fix-1.md`, 56 turns): the F.E.A.R. card now shows GDC Vault and a working mirror; the agent opened both and found the quotes word for word in the mirror PDF. Only that card changed; the audio is bit-identical; every gate passes.
- Final master: `walker-tank-a9-fsm.mp4`, 7:30, 3840×2160, SHA-256 3f869e03…d0ea (I checked it with `sha256sum`), revision bb15755 on screen. I watched the film; no problems. Uploaded to Google Drive (link in README).
- Transcripts over 1 MB (the film runs) are committed as labelled excerpts (`*.excerpt.jsonl`); the full files stay on my machine.

## Assignment 10 — final project

- 2026-12-16: Claude chat drafted CHANGE-BRIEF.md from my A8/A9 records. I checked it against the code with grep:
  the FSM's read-only property is `state` (enemy_fsm.gd line 46); there is a VICTORY screen but no lose state,
  because YunqiZ respawns.
- Rejected the draft's audit target (cover wall destroyed while in TAKE_COVER): A9's test_ai_r6_wall_loss.gd
  already covers it. Chose YunqiZ's respawn instead, which no A9 test exercises. (PF)
- Decided: Windows Desktop, Forward+, no renderer switch; install export templates (67 GB free on D:);
  keep respawn and mark the lose screen as changed in the pitch ledger.
- 2026-12-16: Verified the APPDATA backstop on Windows: user:// moves from C:/Users/HP/AppData/Roaming/...
  to D:/CSYE7270/assignment2/scratch-appdata/... (evidence/a10/appdata-backstop.txt).
- 2026-12-16: Planned to prove test isolation by comparing the whole real user-data folder
  (%APPDATA%/Godot/app_userdata/walker-TANK) before and after the tests.
  The snapshot (evidence/a10/real-userdir-before.txt, 81 files) showed Godot writes logs/ and shader_cache/
  there on every unoverridden run: a log from my own print_user_dir run appeared at 17:33.
  So a whole-folder diff could never pass. I changed the check to ignore those two folders.
  I predicted 0 files would remain; 2 did: vulkan/pipelines.forward_plus.*.cache (game and editor,
  last changed Nov 21 and Nov 6). They are pipeline caches rewritten whenever a window renders, so
  they would fail the check after my own playtest for a reason unrelated to saving. Excluded vulkan/ too.
  scripts/check-real-save.sh now compares everything else; before any save code it reports 0 files. (PA)
- 2026-12-16, run 1 (persistence), Claude Code, interactive, prompt `prompts/a10/prompt-1-save.txt`.
  Read its plan before approving and changed two things: test mode by either a script on the SceneTree or
  `--script` in the command line (its plan used the command line alone, and it said it did not know whether
  4.7.2 includes `--script` there); and a new case, `version: 2` with `best_time_s: "abc"`, which must return
  NEWER: Module 15's agent checked other fields before version and overwrote a newer file. Accepted its five
  decisions (keep the live best on a failed reload, UNREADABLE blocks writes, version <= 0 corrupt, 1.0 counts
  as 1, extra fields ignored). (PF)
- Agent result: test_save_store 57/57, test_save_isolation 5/5, baseline 0 of 21 differ, 12 AI tests at 30/60/144
  unchanged. Not tested: UNREADABLE and a failed rename; not seen: the VICTORY text (headless draws nothing).
- My gate: reran save_store (57/57), the baseline (0 of 21 differ) and cost_ai (exit 0) myself; ran
  test_save_isolation WITHOUT the wrapper against my real folder: 5/5, both test-mode signals true;
  check-real-save.sh: REAL SAVE FOLDER UNCHANGED.
- The import created .uid files for 17 earlier scripts that were never committed, so my prediction 3 was wrong.
  The agent reported it; I committed them. (PA)
- GDD.md is not in the repository: my A4 GDD was a Word file (walker-TANK_GDD.docx). To be converted to GDD.md.
- 2026-12-16, run 2 (menus), Claude Code headless (`claude -p`), prompt `prompts/a10/prompt-2-menus.txt`,
  transcript `prompts/a10/session-2.jsonl`, 47 turns, 8 minutes.
  Chose headless with no plan approval this time, because the design was already fixed in the prompt
  (separate menu scene as main scene, pause menu on the existing pause, the tests by name). In run 1 the plan
  review caught two problems; this time I wrote those kinds of risks into the prompt instead: stop conditions
  (write STOPPED in HANDOFF.md rather than improvise), the plan written to HANDOFF.md before any edit, one
  plain command per call, and one batch script (`scripts/run-a10-checks.sh`) as the only test command,
  so commands outside the list were denied rather than asked. (TO)
- The menu is a separate scene, so earlier tests that instance main.tscn directly did not change, and
  main's first physics tick is now the moment Start is pressed: the run-1 round-start note closed with no
  timer code. (IJ)
- Agent result: test_menu 17, test_pause 33, test_victory_keys 13 at 30/60/144; save 57/5; AI unchanged;
  baseline 0 of 21. Its own leads: the respawn timer may run during pause (for the run-3 audit), and Restart
  does not keep the enemy seed, which made my brief wrong (R2).
- My gate: reran run-a10-checks.sh myself (CLEAN), test_save_isolation against the real folder (5/5,
  REAL SAVE FOLDER UNCHANGED), read the project.godot diff (one line, run/main_scene).
- 2026-12-16, my playtest in a window (Godot 4.7.2, Windows 11), screenshots in evidence/a10/human-check/:
  menu shows "Best: none yet" with a visible focus box on Start; Up/Down moves focus; Esc opens the pause menu
  under PAUSED with focus on Resume; won a round in 57.72 s, VICTORY shows Time, Best and NEW BEST! with focus on
  Play again; Main menu shows "Best: 57.72 s"; quit, relaunched: still "Best: 57.72 s". The real save.json is
  {"version":1,"best_time_s":57.7166666666667}, with no .tmp or .corrupt.json left behind. HUMAN CHECK passed.
- Found by playing, which no test could: I cannot aim without the mouse (WASD move, mouse aim, LMB or Space fire),
  so "play using only the keyboard" fails. Also: Space fires AND selects in menus, so holding Space on the last kill
  may press Play again before I read my time; VICTORY shows "0:57.72" but the menu "57.72 s". All three go to run 2b. (PA)
- Confirmed by eye the agent's lead from reading the code: YunqiZ respawns while the game is paused (I let him be
  destroyed, pressed Esc at once, waited about 3 s, and he reappeared). Goes to the run-3 respawn audit. (PA)
- Noticed two enemy tanks overlapping beside a wall in the pause screenshot; may be normal, to look at in run 3.
- The real folder now has save.json from this playtest, so later isolation checks compare with a new snapshot,
  evidence/a10/real-userdir-after-playtest.txt (check-real-save.sh takes it as an argument).
- 2026-12-16, run 2b (keyboard aim), headless. First attempt (`prompt-2b-keyboard.txt`, `session-2b.jsonl`,
  13 turns) STOPPED before any code: my design bound turret aim to the Left/Right arrows, which already move
  the tank, so Left would move and aim at once and D+Left would stop the tank. The stop condition I wrote into
  the prompt caught my own design error; the agent gave three options and I chose Q/E only (no existing binding
  changes). (PF, TO)
- Second attempt (`prompt-2b-keyboard-v2.txt`, `session-2b-v2.jsonl`, 47 turns): Q/E turn the turret at
  180 deg/s from physics delta (the turret had no turn speed; mouse aim snaps), last input wins, time format
  "57.72 s" on VICTORY, key hint and README updated. test_keyboard_aim 11 at 30/60/144 (+180.000 / -180.000 deg
  in 1 s, shell 0.000 deg off the turret).
- The agent reported that test_accept_guard passed 14/14 BEFORE it wrote the guard: in 4.7.2 a ui_accept held
  from before VICTORY or pause opens does not press the focused button. So my "Space conflict" from the playtest
  may not exist, and the test cannot show the guard is needed. To check by holding Space through the last kill
  in a window, then keep or remove the guard. (PA)
- The run also showed Godot imported my evidence screenshots (*.png.import), which would have been exported;
  added evidence/.gdignore, as design/ already has.
- My gate: run-a10-checks.sh CLEAN; isolation against the real folder UNCHANGED versus the after-playtest
  snapshot (my 57.72 s save untouched); read the player.gd diff: aim only, the move line unchanged.
- 2026-12-16, my second playtest, keyboard only (no mouse at all): menu with Up/Down/Enter, Q/E aim, WASD move,
  Space fire, Esc pause and Resume, won in 69.58 s, Main menu, Quit. Keyboard-only play now works. Q/E at
  180 deg/s feels right, so I kept it. VICTORY shows "Time: 69.58 s" and "Best: 57.72 s" (no NEW BEST, slower);
  the real save.json still holds 57.7166666666667. The key hint fits on one line.
- Held Space through the last kill and 2 s into VICTORY: Play again was not pressed. With the guard in place this
  cannot tell whether the guard is needed (the headless test passed without it). Decision: keep the guard, a few
  lines with no side effect, and say in TEST-REPORT that no test or playtest shows it is necessary. (IJ)
- New bug found by playing (evidence/a10/human-check/06-keyboard-victory-respawn-overlap.png): YunqiZ was
  destroyed at about the same moment as the last enemy, and "YunqiZ destroyed - respawning" is drawn across the
  VICTORY panel with an empty health bar. Respawn has now met two systems badly: pause (he respawns while paused)
  and the round end (respawn starts after VICTORY). Both go to the run-3 respawn audit. (PA)
- 2026-12-17, run 3 (respawn audit), headless, `prompt-3-respawn-audit.txt`, `session-3.jsonl`, 69 turns, 14 min.
  I set the order: measure on unchanged code first and keep those logs, then a regression test that must FAIL on
  unchanged code (after run 2b's accept-guard test passed without its fix), then fix only the two bugs I had
  seen, and only measure spawn camping and overlap. Regression test before the fix: 23 passed, 5 failed (rules
  1 and 2, as required); after: 28/28 at 30/60/144. (PF)
- The audit corrected me twice: bug B was only the message (he never respawned after VICTORY), and my
  prediction 1 missed that enemies freeze while he is dead. (PA)
- Decided not to fix spawn camping or the sprite overlap; reasons in brief R3. (IJ)
- The agent reported its own slips: an audit counter one tick short after Resume (fixed, the "after" runs
  rerun; "before" never used it) and one `ls ... | head`, which broke the one-plain-command rule. That command
  ran even though `head` is not in the allowed list, so the permission list did not block a pipe after an
  allowed command; to note in the tool-orchestration part of my write-up. (TO)
- My gate: run-a10-checks.sh CLEAN (respawn_rules 28 at 30/60/144); isolation against the real folder
  UNCHANGED; the before log has 5 FAIL; only scripts/main.gd changed (22 lines).
- 2026-12-17, my check of run 3 in a window: YunqiZ destroyed, Esc at once, waited about 5 s: he stayed a wreck
  under PAUSED; after Resume he reappeared about 2 s later. Bug A fixed, HUMAN CHECK passed. Did not try to
  reproduce bug B by hand (a same-tick death and last kill); test_respawn_rules covers it.
- New, found by looking (evidence/a10/human-check/07-pause-no-respawn-message-overlap.png): "YunqiZ destroyed -
  respawning" and "PAUSED (Esc / P to resume)" are drawn in the same place and neither can be read. Before the
  fix he respawned during the pause, so the two never showed together; the agent's report said the message would
  sit "under PAUSED", but in the window they overlap. Fixing it in run 3b because this screen will be in the film. (PA)
- 2026-12-17, run 3b (pause message), headless, `prompt-3b-pause-message.txt`, `session-3b.jsonl`, 21 turns,
  3 min. One line in `_set_paused()`: the respawn message is hidden while paused and shown again on Resume only
  if a respawn is pending (never after VICTORY). test_respawn_message before the fix: 12 passed, 2 failed (the
  message was visible on 60 of 60 paused ticks, so the test reproduces what I saw); after: 14/14 at 30/60/144.
  My gate: run-a10-checks.sh CLEAN; the before log has 2 FAIL; only scripts/main.gd changed (3 lines).
- 2026-12-17, my check of run 3b in a window (evidence/a10/human-check/08-pause-message-fixed.png): YunqiZ
  destroyed, Esc at once: only PAUSED and the pause menu, no overlapping text; Resume: the respawn message came
  back and he reappeared about 2 s later. HUMAN CHECK passed. Respawn's three problems (under pause, message
  over VICTORY, message over PAUSED) are all fixed, each with a test that failed first and a look in a window.
- 2026-12-17, export, done by me (no agent): made the Windows Desktop preset in the editor (screenshot with the
  missing-template errors in evidence/a10/export/), exported the pack as a ZIP with no templates (exit 0),
  listed it with Python, and ran --export-release with no templates (exit 1, the two template paths named).
- Reading the first pack listing found 8 development scenes the game never opens (A6 previews including
  price_scene, gallery, hint_experiment, scratch_standard, asset_room_3d). Checked that no shipped script or
  scene references them, excluded them with previews/, tools/, docs/, and re-exported: 147 -> 121 files,
  5 scenes. My prediction 5 only thought about tests and logs. (PA)
- 2026-12-17, installed only the Windows x86_64 templates and exported the release build myself (exit 0, SHA-256
  recorded). Played it: the title has no (DEBUG); shaders, particles, animation and sound all work; it shares
  save.json with the editor run (read 57.72, wrote a new best 46.32 at 17:38, after the 17:36 export, which is how
  I know the build wrote it). Claim: export-ready on my machine only; no second machine. (IJ)
- 2026-12-17, GDD.md: converted my A4 GDD (Word, [BUILT]/[PLANNED]) to the four labels with Claude chat. Before
  labelling I listed every test's header and grepped the code, so "tested" names a test file on every row and
  features only in code (0.8 s reload, crack after 2 hits, 0.3 s double-hit rule, burning, camera shake) are
  "implemented" with the line, not "tested". 36 tested, 22 implemented, 27 proposed, 0 pending. It also records
  where A4 and the build differ (cover moves on break, not crack; E now aims, not "use pickup"; save holds the
  best time, not levels and stars). (PA)
- 2026-12-17, PITCH-LEDGER.md: the five A8 promises against the build, with my 16 Dec predictions beside them.
  1 changed (lose screen dropped: no lose state), 2 delivered, 3 changed (my machine only), 4 waits for the
  clean-clone check, 5 delivered (I had predicted it might be dropped).
- 2026-12-17, PERFORMANCE.md. cost_ai on the a10 build: 0.0161–0.0165 ms per enemy (budget 0.05, PASS), about
  13 % above A9's 0.0143–0.0145 on 9 Dec. Before blaming my A10 code I ran the A9 code again today in a git
  worktree on the same machine: 0.0155–0.0156, so the machine itself was about 8 % slower today and A10 adds only
  about 5 %. cost_particles: its frame column is capped at 6.9 ms, so it cannot show effect cost; I reported the
  cap and the noisy process times instead of a speed-up. (PA)
- 2026-12-18, clean-clone rehearsal, by me: cloned from GitHub into an empty folder and imported. 31 .import files
  showed as modified. In A3 I had only explained this (line endings); this time I proved it again (git diff empty,
  od -c shows LF on both sides) and fixed it with one .gitattributes line, so a new clone has 0 files in git
  status after import. Then in the clone: run-a10-checks.sh CLEAN, teach solution PASS, starter FAIL on
  assertions with no script errors. Pitch item 4 is now delivered. (PA, TO)

### The five Supervisory Capacities (A10)

Written on 2026-12-18 from the dated entries above and the commits they name; Claude chat organised it, the
moments are mine. Each capacity gets one main moment, with the commits a reader can check.

**PA, Plausibility Auditing: YunqiZ respawned while the game was paused.**
After run 2 every check was green: `test_pause.gd` 33/33 at three frame rates, including "enemies frozen for 300
paused ticks" and "LOSE_TIME does not run" (`bf5d186`). The pause looked finished. On 16 Dec I let YunqiZ be
destroyed and pressed Esc at once, and he came back under PAUSED about two seconds later (`f771145`). No test had
destroyed him before pausing, so nothing could see it. The run-3 audit then measured it on the unchanged code:
he respawned on paused tick 118-120, after one tick of game time (`4d57de2`, `evidence/a10/audit/before/`).
The same habit caught two more: no keyboard aim at all (the menus had tests, the turret did not; `f771145`), and,
after the fix, the respawn message drawn on top of "PAUSED" (`9ca6b63`), which only appeared because the first
fix made him stay a wreck under pause.

**PF, Problem Formulation: the save rules, written before any save code.**
`CHANGE-BRIEF.md` section 3 (`3b4833b`) fixed what is saved (the best round time, counted in physics ticks),
where, the format, and a table for five load cases (missing, corrupt, newer, bad field, valid) before the agent
saw the task. When I read run 1's plan I added the case that tests the order itself: a file with `version: 2`
and a broken `best_time_s` must come back NEWER, not CORRUPT, and stay byte-identical (`1d29490`). Every other
case would pass even if version were read last. For run 3 I set the order in the prompt: measure on unchanged
code and keep the logs, then a regression test that must fail on unchanged code, then fix (`9a52e69`); it failed
5 checks first, then passed 28/28.

**TO, Tool Orchestration: the order of runs, and what each one got.**
Persistence first, because the menu would show the best time; then menus, because they move the round start;
then keyboard aim and the respawn fixes, which came from playing; export last, on the finished code. Run 1 was
interactive so I could change its plan. From run 2 on I ran the agent headless (`claude -p`) with one batch
script as the only test command (`scripts/run-a10-checks.sh`, `3ad7d7a`), every Godot run behind
`with-scratch.sh` so it could never reach my real save, the plan written into `HANDOFF.md` before any edit, and
stop conditions. Each run started from the previous `HANDOFF.md`. The stop condition paid off in run 2b: my own
design bound turret aim to the arrow keys, which already move the tank; the agent stopped before touching code
and gave me three options (`8c4b097`).

**IJ, Interpretive Judgment: spawn camping is acceptable; 180 degrees per second feels right.**
The audit measured that when YunqiZ dies at the spawn, the enemy that killed him is in range and attacking on his
first tick back (4 of 5 seeds; `4d57de2`). No check says whether that is unfair. I judged it acceptable for this
game: it needs a death at the spawn, he has 1.0 s of invulnerability, neither of my playtests felt camped, and
fixing it means changing the AI or collision that A9's tests stand on (brief R3). In the same way, the Q / E turn
speed passed its test at any value; I kept 180 degrees per second because it felt right in my keyboard-only round
(`490370e`). And I dropped the lose screen rather than add lives, because endless respawn is the design I wrote
in A4 ("losing costs time, not progress"), not a missing feature (`2824fd7`).

**EI, Executive Integration: one round that runs through every layer, and what ships.**
The exported build is the test of the semester: one round used the A2 slice and A4 design, the A5 hit-flash shader,
the A6 cover-hit burst and damage smoke, the A7 animation, the A9 state machine and the A10
menus and save, and I checked each by eye in the release build (`d605695`, `EDITOR-VS-EXPORT.md`). (I first also listed the A5 brick materials here; they are only on 3D walls in a development scene, see the 19 Dec
entry.) Reading the pack listing, I decided what belongs to the game and what belongs to the coursework: the A3 asset room, the A5 hint
experiment, the A6 price and preview scenes and the gallery are development work, so they no longer ship
(`67162a9`). The 21-run baseline from A5-A9 had to stay "0 of 21 differ" after every A10 change, and `GDD.md`
labels the A4 design against what A2-A10 actually built (`7409e30`).

### Films (A10)

- 2026-12-18/19, film 1 (godot-walkthrough + walker), Claude Code in `brutalist.art`, auto mode as in A9, with
  written limits instead of per-step approval: capture only from `git archive 8780c5d`, every Godot run with
  `APPDATA` on a scratch `film-appdata` (so its scripted wins never touched my real save), no edits to my repo or
  the toolkit, no commits. Before starting I closed other programs, plugged in, and checked for leftover ffmpeg.
  3 h 20 min; 4:34, 3840x2160, every gate passed after fixes it made itself; no render killed.
  SHA-256 a1f1764faa164e9ae49ae2e3e8bc2640f8756edd259c02c51d02d02d794b43e2. I watched and listened to the whole
  film myself: no problems. (TO)
- Its fact check caught a claim of mine: the A5 brick materials are only on the 3D walls of
  `scenes/asset_room_3d.tscn`, not in the 2D game. On 17 Dec I recorded them as "shown" in the exported build, and
  GDD.md listed them under the game's environment; what I had seen were the 2D brick cover sprites, and the scene
  is not even exported. Corrected in GDD.md, EDITOR-VS-EXPORT.md, my EI paragraph, SOURCES and the film-2 prompt
  before film 2. (PA)
- Two toolkit components hardcode the instructor's name or handle (the standard outro and a composer default);
  the agent made a neutral outro instead and suggested a name setting for the toolkit. I did not edit the toolkit.
- 2026-12-19 morning, film 2 blocked: after Claude Code updated itself (v2.1.353), every request returned
  "API Error: 403 Your role does not include access to this feature". I checked what I could on my side: closed
  and reopened the terminal, turned auto mode off (still 403), switched the model from Opus 5.5 to Sonnet 5.5
  (still 403), and logged in again. The login page said my Premium Seat - Northeastern University role does not
  include Claude Code, and the other organization on my account, Northeastern University, said Claude Code access
  has not been granted. Film 1 had worked the night before. So the block is the account's permission, not my
  machine. I sent an access request from that page and emailed Professor Brown the same morning, before the
  deadline, with screenshots and the state of the project (everything but film 2 done; film 2's prompt ready at
  prompts/a10/film-2-gdd-prompt.md). Unresolved at the time of writing.
- 2026-12-19 afternoon, access restored: the course announced that Northeastern had changed Claude Code access
  during finals week. I requested it at claude.northeastern.edu/claude-code (Premium Seat workspace); it was
  approved within minutes, and after logging in again Claude Code answered. I told Professor Brown by email
  that no extension was needed. The earlier entry's "Unresolved" stands as written at the time.
- 2026-12-19 evening, film 2 (godot-gdd + walker), same setup and limits as film 1 (auto mode, git archive of
  8780c5d, scratch APPDATA, no edits to my repo or the toolkit). 1 h 27 min: it reused film 1's captures, so no
  new Godot runs. 8:18, 3840x2160, every gate passed (frame QC first failed with 34 edge-bleed blockers, which it
  fixed). SHA-256 3c49fdf005d5ace60ed40da7d4a010c7f69dd6a9eb3af8b5f2e08d8afde023ca. The four GDD labels have their own colours; the export is labelled implemented, not
  tested, with my play of the build called a human check. Its fact check found that the release build's SHA file
  says it was built from 67162a9, not 8780c5d (I exported on 17 Dec before the later document commits); it
  confirmed no game file differs between the two and says so in the film. The toolkit's board component also
  hardcodes the instructor's handle, so it drew its own boards. I watched and listened to the whole film: no
  problems. Signed off both films' FACTCHECK.md. (TO, PA)
