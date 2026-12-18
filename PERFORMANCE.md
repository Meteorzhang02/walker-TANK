# Performance at a10

Machine: i7-12700H, RTX 3060 Laptop GPU, Windows 11, Godot 4.7.2. Editor and game closed, each run a fresh
process, measured 2026-12-17. Logs in `evidence/a10/perf/`; the A6 and A9 logs are at tags `a6` and `a9`.

## Enemy AI (A9 script `tests/cost_ai.gd`, budget 0.05 ms per enemy per physics tick)

Method as in A9 (CHANGE-BRIEF R4 at tag a9): 12 enemies, worst case (all engaged, YunqiZ kept alive), 3000
measured ticks per condition, wall time; three fresh-process runs.

| ms per enemy per tick | A9 code, 9 Dec | A9 code, today | A10 code, today |
|---|---|---|---|
| worst case, (b − a) / 12 | 0.0143, 0.0145, 0.0143 | 0.0156, 0.0156, 0.0155 | 0.0161, 0.0165, 0.0165 |
| AI alone, (b − c) / 12 | 0.0083, 0.0087, 0.0084 | 0.0098, 0.0099, 0.0096 | 0.0101, 0.0106, 0.0105 |
| budget 0.05 ms | PASS | PASS | **PASS (33 % of the budget)** |

Against 9 Dec, the a10 build reads about 13 % slower. To tell the code from the machine, I ran the A9 code
again today on the same machine (a git worktree at tag a9, `a9-today_cost_ai_run*.log`): it was itself about
8 % slower than on 9 Dec (15 % for the AI alone). Same day, same machine, A10 adds about 0.0006–0.0009 ms per
enemy (about 5 %) over A9: the save, round timer, menus and respawn countdown. Most of the shift is the machine.

The mixed case (some enemies patrolling, YunqiZ destroyed partway) rose more, 0.0177–0.0210 → 0.0309–0.0416 ms,
and spread more between runs. A9 labelled it "for comparison only"; I did not investigate it and make no claim
from it.

## Particles (A6 script `tests/cost_particles.gd`, realtime)

| frame ms, 1800 frames per condition | A6 | a10 |
|---|---|---|
| a control | 7.36 (sd 5.54) | 6.90 (sd 0.14) |
| b game idle | 7.50 (sd 6.33) | 6.90 (sd 0.28) |
| c Effect A (cover hit burst) at peak | 7.65 (sd 7.02) | 6.90 (sd 0.11) |
| d Effect B (damage smoke) at peak | 7.72 (sd 7.37) | 6.90 (sd 0.21) |

The log labels this column "frame (capped)": the frame time is held at about 6.9 ms (about 145 fps). So this
table shows that no condition pushed a frame past the cap, at A6 or at a10. It does not measure what the
effects cost. The per-frame process times in the same log are the closer measure, but their standard deviation
is larger than their mean in several rounds (for example game idle, round 1: 27.1 ms, sd 49.1), so I make no
claim that the effects became cheaper or dearer. Bursts alive at peak are the same as at A6 (min 4, mean 4.34,
max 6).

## Not measured

Frame rate at 1920×1080 in a window (the GDD target is 60 FPS), GPU time, the exported build's frame time,
other machines.
