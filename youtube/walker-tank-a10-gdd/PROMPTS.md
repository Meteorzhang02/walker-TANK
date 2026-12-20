# PROMPTS — walker-tank-a10-gdd

## The build prompt

`BUILD-PROMPT.md` is a byte copy of `prompts/a10/film-2-gdd-prompt.md` (the prompt Yunqi Zhang wrote for this film).
Claude Code (Opus 5.5) ran it unattended in `D:/CSYE7270/brutalist.art` on 2026-12-19 with the skill
`skills/make/godot-gdd/SKILL.md` and its walker modifier.

## Generative media

None. No paid TTS, no paid or AI-generated images or video, no upload.

- Narration: local Kokoro-82M (`runtime/scripts/generate_audio_kokoro.py`), voice `am_onyx`, the same voice as
  film 1; cost $0.00. The text spoken is each beat's `narration_text` in `beat_sheet.json`.
- Word timings for highlights: local faster-whisper `small.en` (`scripts/cue_times.py`); used only to time highlights,
  never to change the narration.
- Gameplay: film 1's Godot Movie Maker takes of 8780c5d (scripted input — not a playtest).
- Boards: rendered with PIL from the real files' text (`scripts/make_media.py`).
- Bookends: the toolkit's Remotion components `ClaudeComposerAsk`, `BrutalistHesitantWriter`,
  `ClaudeVerdictArtifact`, with neutral props (no instructor greeting, handle or folder).
- Outro: this film's Manim card (`scenes.py`, `BOUT_Title`).

## On-screen prompt text (illustrative reconstructions, labelled)

- B00 composer: "Please use Walker to convert my game design document about walker-TANK, a top-down tank game in
  Godot 4.7.2 where YunqiZ fights three enemy tanks behind brick cover that breaks, into a film that defends why the
  game is specified the way it is." Label: "illustrative reconstruction · real prompts: prompts/a10/".
- B25 Your Turn composer: "Open GDD.md in walker-TANK and pick one row labelled implemented (for example the 0.8 s
  reload or the 0.3 s double-hit rule). Write the headless test that would make it tested, and make it fail first on
  a broken copy."
