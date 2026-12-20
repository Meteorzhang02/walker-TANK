# TYPECHECK.md — GATE T

Reel: `walker-tank-a10-gdd`  |  Checked: 2026-12-19T21:37  |  Overall: PASS  |  Beats checked: 28  |  FAILs: 0

Spec: `skills/make/kerning/reference/type-spec.md` §8.  Floor: 1.9% frame-height.  Contrast: 4.5:1 WCAG.  Kern threshold: 3.5× expected advance.  Wordy budget: 2 elements.

> **§8.10 REDUNDANCY (advisory — does not block cut):**
> Narration should DISCUSS on-screen text, not recite it.
> Exception: LITERAL beats (viewer types/copies/runs the text) are exempt.

> - §8.10 [B21] narration recites the card (0.90) — discuss it, don't read it
> - §8.10 [B23] narration recites the card (0.88) — discuss it, don't read it
> - §8.10 [B24] narration recites the card (0.91) — discuss it, don't read it

| beat | lane | polarity | worst finding | status | fix |
|------|------|----------|---------------|--------|-----|
| B00 | bookend | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| B01 | bookend | light | min-size §8.1: min text-run height 66px >= floor 41px | PASS | — |
| B02 | media | — | no video | SKIP | — |
| B03 | media | — | no video | SKIP | — |
| B04 | media | — | no video | SKIP | — |
| B05 | media | — | no video | SKIP | — |
| B06 | media | — | no video | SKIP | — |
| B07 | media | — | no video | SKIP | — |
| B08 | media | — | no video | SKIP | — |
| B09 | media | — | no video | SKIP | — |
| B10 | media | — | no video | SKIP | — |
| B11 | media | — | no video | SKIP | — |
| B12 | media | — | no video | SKIP | — |
| B13 | media | — | no video | SKIP | — |
| B14 | media | — | no video | SKIP | — |
| B15 | media | — | no video | SKIP | — |
| B16 | media | — | no video | SKIP | — |
| B17 | media | — | no video | SKIP | — |
| B18 | media | — | no video | SKIP | — |
| B19 | bookend | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| B20 | bookend | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| B21 | bookend | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| B22 | bookend | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| B23 | bookend | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| B24 | bookend | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| B25 | bookend | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| B26 | bookend | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| BOUT | manim | light | min-size §8.1: min text-run height 109px >= floor 41px | PASS | — |

---

## Failures requiring action before cut

*None — GATE T PASS.*
---

## Check summary

| Check | Beats checked | FAILs |
|-------|---------------|-------|
| no-wordy-card §8.5 | 0 | 0 |
| min-size §8.1 | 11 | 0 |
| overflow §8.2 | 11 | 0 |
| contrast §8.3 | 11 | 0 |
| contrast-local §8.3b | 11 | 0 |
| bbox-overlap §8.6b | 11 | 0 |
| card-clip §8.13 | 11 | 0 |
| kerning §8.4 | 1 | 0 |
| redundancy §8.10 (advisory) | 7 | 3 (advisory — no exit effect) |

---

*GATE T: any FAIL blocks `./art run` and `./art final`. Fix the flagged beats and re-run `scripts/type_check.py` until green.*
