# Teaching tutorial: a finite state machine for enemy tanks

walker-TANK · CSYE 7270 Assignment 9 · Godot 4.7.2 · Yunqi Zhang

## 1. What this tutorial teaches

This tutorial teaches you to write a state machine for the enemy tanks, so that instead of wandering at random they patrol, chase, fire, and hide behind a wall when their health is low. It is for someone who has finished A1–A7 but has never written game AI. When you finish, you should be able to explain what a state machine is, how perception and decision split the work, and why decisions run on a clock of their own; and you should be able to implement the three core functions yourself (E1–E3), which map to LO1–LO4.

## 2. Setup

```bash
git clone https://github.com/Meteorzhang02/walker-TANK.git
cd walker-TANK
bash scripts/import-teach.sh
```

**Tell the scripts where Godot is.** `scripts/run-test.sh` and `scripts/import-teach.sh` find Godot through the environment variable `GODOT`; if it is not set, they use the path on the author's machine (`/d/CSYE7270/...`), which will not exist on yours. Set it once per terminal, before the commands above, to your own Godot 4.7.2 console executable:

```bash
export GODOT="/c/path/to/Godot_v4.7.2-stable_win64_console.exe"   # change to your own path
```

**Open the starter in the editor.** Open `teach/starter/project.godot` with Godot 4.7.2 (in the Project Manager: Import, then choose that file), and find the files you will change under `scripts/`.

| Exercise | File you edit | Function you write |
|---|---|---|
| E1 | `teach/starter/scripts/enemy_teach.gd` | `can_see()` |
| E2 | `teach/starter/scripts/e2_choose_state.gd` | `choose_state()` |
| E3 | `teach/starter/scripts/e3_cover_point.gd` | `cover_point()` |

The first time you run the starter, the checks FAIL. That is expected: the three functions are empty, and your job is to fill them in.

## 3. Theory

**What a state machine is.** A state machine means that at any moment the tank is in exactly one state. It never patrols and attacks at the same time. Each decision tick answers a single question: which state should I switch to now? The answer comes from a priority table, checked from top to bottom; the first rule that holds is the new state.

**The four states.** `PATROL` walks between random waypoints and does not fire; it is used when the tank cannot see you. `CHASE` drives toward the last place it saw you and may fire; it is entered when the tank can see you and you are within 420 px. `ATTACK` stops, aims and fires; it is entered when the tank can see you and you are within 300 px. `TAKE_COVER` drives to the side of the nearest intact wall that faces away from you; it is entered when health is at or below 40 % and some wall is still standing.

```mermaid
stateDiagram-v2
    [*] --> PATROL
    PATROL --> CHASE: sees YunqiZ within 420 px
    CHASE --> ATTACK: sees YunqiZ within 300 px
    ATTACK --> CHASE: beyond 340 px, or loses sight
    CHASE --> PATROL: not seen for 2.0 s (or beyond 480 px)
    PATROL --> TAKE_COVER: health <= 40% and a wall stands
    CHASE --> TAKE_COVER: health <= 40% and a wall stands
    ATTACK --> TAKE_COVER: health <= 40% and a wall stands
```

**Perception, decision, clock.** Perception answers: can I see YunqiZ, how far away is he, how much health do I have, is there a wall? Decision takes those answers to the priority table and produces the new state. The clock decides how often a decision happens: here, once every 0.1 s, accumulated from the physics `delta`. Steering, aiming and firing still run on every physics tick; only choosing the state is low-frequency.

**Why games like state machines.** They are easy to read: four states are four pieces of behaviour, and you can match them at a glance. They are easy to test: each state can have its own check, such as "hurt and can see → `TAKE_COVER`". They are easy to debug: when something goes wrong you can say "it is stuck in `CHASE` and never switches to `ATTACK`", instead of facing a pile of scattered `if`s.

## 4. The order of the exercises

Three steps: first learn to *see* (`can_see()` in E1), then learn to *decide* (`choose_state()` in E2), and finally learn to *choose a position* (`cover_point()` in E3). Each step builds on the one before: deciding uses what the tank can see, and choosing a cover point uses what it decided.

## 5. E1: distance first, then the ray

Write this function in `teach/starter/scripts/enemy_teach.gd`.

**Goal (LO1):** write `can_see()`, which decides whether the enemy tank can see YunqiZ.

Checking distance first has a reason: comparing a distance costs almost nothing, while a ray has to search the scene, so you skip it whenever you can. If the distance passes, cast a ray and look at the first thing it hits. Only if that is YunqiZ do you return `true`; if a wall is in the way, return `false`.

```bash
GODOT_PROJECT=teach/starter bash scripts/run-test.sh check_e1_can_see.gd 60
```

The three failure messages match three situations. Open ground at 200 px should be `true` (both the distance and the ray must be right). Behind a wall at 200 px should be `false` (the first thing the ray hits is the wall, not YunqiZ). Open ground at 500 px should be `false` (beyond the sight range). One more thing: by default a Godot 4 ray does not hit the body it starts inside (`hit_from_inside` is `false`), so you do not need to worry about the ray hitting the tank itself. The comment above `can_see()` in `scripts/enemy_teach.gd` says when the exclude list still matters:

```gdscript
## A Godot 4 ray ignores the body it starts inside (hit_from_inside = false by default), so here
## the exclude list is not what stops it hitting this tank; it is kept for rays that start outside the body (e.g. a muzzle).
```

## 6. E2: priority and hysteresis

Write this function in `teach/starter/scripts/e2_choose_state.gd`.

**Goal (LO2):** write `choose_state()`, which returns a state by priority, with hysteresis.

The priority, from the top: `TAKE_COVER` → `ATTACK` → `CHASE` → `PATROL`. Why should a hurt tank run first? At 40 % health or less, standing still and firing is suicide; get behind a wall first, because only a tank that survives can keep fighting.

Hysteresis is the second key idea. If `ATTACK` had a single 300 px boundary and you moved back and forth between 299 and 301 px, the tank would switch between `ATTACK` and `CHASE` every 0.1 s and look as if it were twitching. So it enters at 300 px and leaves at 340 px, which leaves a 40 px buffer. The sight range works the same way: enter at 420 px, leave at 480 px.

```bash
GODOT_PROJECT=teach/starter bash scripts/run-test.sh check_e2_choose_state.gd 60
```

## 7. E3: where the cover point is

Write this function in `teach/starter/scripts/e3_cover_point.gd`.

**Goal (LO3):** write `cover_point()`, which finds the nearest wall that is not broken and computes the point on its side facing away from the player.

Why is the direction `cover - player`? Because you want the wall between you and the player, so the cover point has to be on the opposite side of the wall from the player: from the wall's centre, step 44 px in the direction away from the player. Broken walls are skipped, because they no longer stop tanks or shells, so hiding behind one is pointless.

```text
   YunqiZ (player)
        *
        |
        |  player -> cover
        v
   [=== wall ===]   cover
        |
        |  + (cover - player).normalized() * 44
        v
        x   cover point: the side away from YunqiZ
```

```bash
GODOT_PROJECT=teach/starter bash scripts/run-test.sh check_e3_cover_point.gd 60
```

## 8. The clock: why 0.1 s

Each decision casts a ray, so deciding once every 0.1 s is about six times cheaper than deciding every frame. And because the time is accumulated from the physics `delta`, it does not depend on the rendered frame rate: the switch times are the same at 30, 60 and 144 fps. After accumulating, write `acc -= 0.1`, not `acc = 0`: the second throws away the bit of time left over, so decisions slowly fall behind. In this project physics is fixed at 60 Hz, so 0.1 s is exactly 6 physics ticks.

```mermaid
sequenceDiagram
    participant P as Physics tick (every 1/60 s)
    participant A as acc
    participant D as decide()
    P->>A: acc += delta
    Note over A: after 6 ticks, acc >= 0.1
    A->>D: decide() once
    A->>A: acc -= 0.1  (keep the leftover)
    Note over P,D: steering, aiming and firing still run every tick
```

## 9. How to read a failure message

```text
FAIL  hurt (30 %) and seeing YunqiZ at 250 px: TAKE_COVER
      Expected TAKE_COVER, got PATROL — TAKE_COVER has to come before ATTACK in the priority order.
```

The first line tells you which situation failed: hurt to 30 %, able to see YunqiZ, 250 px away, expected `TAKE_COVER`. The second line tells you where to fix it: `TAKE_COVER` has to come before `ATTACK` in the priority order. Reading these two lines is much faster than staring at the code and guessing.

When you have changed the code, run the same command again: if the output says `RESULT: PASS`, you have done it right.

## 10. Challenge

Change the physics rate to 45 Hz and compare the state switch times of `acc -= 0.1` and `acc = 0`. Write a short explanation: why the first keeps a 0.1 s decision rhythm and the second falls further and further behind.

```bash
# open the challenge scene in the editor (it sets physics to 45 ticks per second itself)
"$GODOT" --path teach/solution res://scenes/challenge_clock.tscn
```

The comparison is printed in the terminal, not in the game window. With `acc -= 0.1` it looks like this (my run):

```text
YunqiZ within 420 px at physics tick 75 (t = 1.6667 s)
PATROL -> CHASE at physics tick 77 (t = 1.7111 s), 2 ticks after entry; 17 decisions, mean interval 0.1000 s
```

## 11. Seeing it in the real game

Press F3 to turn on the debug view. The state name above each tank matches the four states in section 3; the green and red lines match the ray in section 5 (sees / blocked); the cross at the cover point matches the position computed in section 7.

---

*Prose: written by Yunqi Zhang in Chinese, translated into English by Claude chat. Commands, diagrams, the code comment and the log excerpt: provided by Claude chat and the teaching projects. See `SOURCES.md`.*
