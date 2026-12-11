# TYPECHECK.md — GATE T

Reel: `walker-tank-a9-fsm`  |  Checked: 2026-12-10T18:29  |  Overall: PASS  |  Beats checked: 33  |  FAILs: 0

Spec: `skills/make/kerning/reference/type-spec.md` §8.  Floor: 1.9% frame-height.  Contrast: 4.5:1 WCAG.  Kern threshold: 3.5× expected advance.  Wordy budget: 2 elements.

> **§8.10 REDUNDANCY (advisory — does not block cut):**
> Narration should DISCUSS on-screen text, not recite it.
> Exception: LITERAL beats (viewer types/copies/runs the text) are exempt.

> - §8.10 [B28] narration recites the card (0.84) — discuss it, don't read it
> - §8.10 [B30] narration recites the card (0.97) — discuss it, don't read it

| beat | lane | polarity | worst finding | status | fix |
|------|------|----------|---------------|--------|-----|
| B00 | bookend | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| B01 | bookend | light | min-size §8.1: min text-run height 68px >= floor 41px | PASS | — |
| B02 | manim | light | min-size §8.1: min text-run height 168px >= floor 41px | PASS | — |
| B03 | manim | light | min-size §8.1: min text-run height 77px >= floor 41px | PASS | — |
| B04 | manim | light | min-size §8.1: min text-run height 56px >= floor 41px (individual-char fallback at 2×) | PASS | — |
| B05 | manim | light | min-size §8.1: min text-run height 64px >= floor 41px (individual-char fallback at 2×) | PASS | — |
| B06 | card | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B07 | capture | — | no video | SKIP | — |
| B08 | capture | — | no video | SKIP | — |
| B09 | capture | — | no video | SKIP | — |
| B10 | capture | — | no video | SKIP | — |
| B11 | capture | — | no video | SKIP | — |
| B12 | capture | — | no video | SKIP | — |
| B13 | media | — | no video | SKIP | — |
| B14 | media | — | no video | SKIP | — |
| B15 | capture | — | no video | SKIP | — |
| B16 | media | — | no video | SKIP | — |
| B17 | capture | — | no video | SKIP | — |
| B18 | media | — | no video | SKIP | — |
| B19 | card | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B20 | media | — | no video | SKIP | — |
| B21 | capture | — | no video | SKIP | — |
| B22 | media | — | no video | SKIP | — |
| B23 | capture | — | no video | SKIP | — |
| B24 | media | — | no video | SKIP | — |
| B25 | media | — | no video | SKIP | — |
| B26 | media | — | no video | SKIP | — |
| B27 | media | — | no video | SKIP | — |
| B28 | bookend | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| B29 | bookend | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| B30 | bookend | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| BHTF | bookend | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| BOUT | manim | light | min-size §8.1: min text-run height 49px >= floor 41px (individual-char fallback at 2×) | PASS | — |

---

## Failures requiring action before cut

*None — GATE T PASS.*
---

## Check summary

| Check | Beats checked | FAILs |
|-------|---------------|-------|
| no-wordy-card §8.5 | 2 | 0 |
| min-size §8.1 | 13 | 0 |
| overflow §8.2 | 13 | 0 |
| contrast §8.3 | 13 | 0 |
| contrast-local §8.3b | 13 | 0 |
| bbox-overlap §8.6b | 13 | 0 |
| card-clip §8.13 | 13 | 0 |
| kerning §8.4 | 5 | 0 |
| redundancy §8.10 (advisory) | 4 | 2 (advisory — no exit effect) |

---

*GATE T: any FAIL blocks `./art run` and `./art final`. Fix the flagged beats and re-run `scripts/type_check.py` until green.*
