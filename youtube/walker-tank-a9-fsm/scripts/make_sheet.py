"""Author beat_sheet.json for walker-tank-a9-fsm (CSYE 7270 A9: teaching an enemy-tank state machine).

Builders: godot-waikthrough (walker mode: composer opening, built-result summary, gameplay body, Verdict, Your Turn)
with show-tell drawings for Explain. Order (film prompt): opening/summary -> Explain -> Show -> Try -> Verdict ->
Your Turn -> outro. Media precedence in the compositor: media/<beat>.mp4 (captures, code, terminal; built by
scripts/make_media.py) > manim/<beat>.mp4 (drawings) > Remotion clips (bookends, cards).

Identity (film prompt, graded): the narrator speaks as Yunqi Zhang, first person. No instructor name, persona,
channel or credit line: ClaudeTitleOutro and GodotDevWorkbench hardcode another channel's handle, so the outro is
the film's own Manim card (BOUT) and code/terminal views are the film's own renders (make_media.py).

Every claim comes from CHANGE-BRIEF.md, teach/TUTORIAL.md, teach/DEBUGGING.md, FRICTIONAL.md,
scripts/ai/enemy_fsm.gd, logs/, the film's own captures and runs, or the two named sources (FACTCHECK.md).
Names are spelled phonetically in narration_text for Kokoro; written spellings are in display_text.
Run: python scripts/make_sheet.py
"""
import json
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
SLUG = "walker-tank-a9-fsm"
TITLE = "Walker-TANK: Enemy Tanks That Decide"
ME = "Yunqi Zhang"
REV = "bb15755"
KEEP = ("min_frames", "audio_file", "actual_duration_s", "tts_duration_s", "audio_pad", "render_duration_s", "build", "cue_times")
SPARSE = ("show-tell style: one drawn scene on a cream stage per beat, minimal labels, the voice carries the "
          "explanation; only underfill and clustered are waived, edge-bleed, empty-frame and contrast still apply.")
YZ = "Yoon-chee Zee"          # YunqiZ, spoken
R_SPOKEN = "b b one five seven five five"

TAKES = {
    "a8": "tag a8 (13f70c2), game before A9; scenes/main.tscn; enemies randomized (game default)",
    "s1": f"revision {REV}; scenes/main.tscn; ai_seed 104; debug view on (F3)",
    "s2": f"revision {REV}; scenes/ai_cover_yard.tscn; ai_seed 201; debug view on (F3)",
    "stuck_before": "commit c1606ca (before the R11 fix); scenes/ai_cover_yard.tscn; ai_seed 9154; start positions "
                    "as tests/test_ai_r11_unstick.gd 'R11 yard CHASE'; no input after F3",
    "stuck_after": f"revision {REV} (after the R11 fix); same setup as stuck_before",
    "hyst": f"revision {REV}; scenes/main.tscn; ai_seed 9108; start positions as tests/test_ai_f2_hysteresis.gd "
            f"case A (tanks 1 and 2 held by target = null); scripted input",
}


def show(*ev):
    return [{"at": a, "event": e} for a, e in ev]


def base(bid, act, narration, display=None, **extra):
    b = {"beat_id": bid, "act": act, "narration_text": narration, "voice": "am_onyx", "engine": "kokoro",
         "estimated_duration_s": round(len(narration.split()) / 2.6, 1)}
    if display:
        b["display_text"] = display
    b.update(extra)
    return b


def drawn(bid, act, narration, cls, intent, ev, display=None):
    return base(bid, act, narration, display, lane="manim", proof_gate="SHOW",
                honesty="drawing (labelled DRAWING on screen)",
                shot={"type": "GRAPHIC", "source": "own", "visual_intent": intent, "show": show(*ev),
                      "manim": {"class": cls}, "motion_claim": intent},
                qc={"sparse_by_design": True, "sparse_reason": SPARSE})


PLAQUE_QC = {"full_bleed": True,
             "contrast_regions": [{"label": "capture label plaque", "box": [0.71, 0.035, 0.97, 0.12]}],
             "contrast_reason": "Full-frame gameplay capture: the game's own colours are not text; the label plaque "
                                "is a dark box with white type, checked per region. The in-game readout and debug "
                                "labels are part of the captured frame."}


def capture(bid, act, narration, takes, intent, *ev, display=None, replay_of=None):
    prov = "; ".join(f"{t}: {TAKES[t]}" for t in takes)
    b = base(bid, act, narration, display, lane="capture", proof_gate="SHOW", kind="capture",
             honesty="real capture, scripted input" + (f"; replay of {replay_of}'s frames, labelled REPLAY" if replay_of else ""),
             shot={"type": "VIDEO", "class": "SHOW", "source": "film-capture (scripted input)",
                   "visual_intent": intent, "show": show(*ev),
                   "provenance": "Godot 4.7.2 Movie Maker, native 3840x2160, 30 fps, of the real scene on a git-archive "
                                 "scratch copy; input by scripts/film_driver.gd (Input.action_press/release, F3 key "
                                 "event, mouse warp; labelled setup only where stated); frames in order, never retimed. "
                                 + prov,
                   "evidence_media": f"media/{bid}.mp4", "takes": list(takes)},
             qc=dict(PLAQUE_QC))
    if replay_of:
        b["replay_of"] = replay_of
    return b


def panel(bid, act, narration, kind, intent, source, display=None):
    """Code excerpt or rendered terminal/log page, built by make_media.py (dark panel on the cream stage)."""
    return base(bid, act, narration, display, lane="media", proof_gate="SHOW", kind=kind,
                honesty=("source excerpt, exact lines at " + REV) if kind == "code" else
                        "rendered from a real log or terminal run (labelled RENDERED on screen), not a screenshot",
                shot={"type": "VIDEO", "class": "SHOW", "source": "own render of real text",
                      "visual_intent": intent, "provenance": source, "evidence_media": f"media/{bid}.mp4"},
                qc={"full_bleed": False,
                    "contrast_regions": [{"label": "code / terminal panel", "box": [0.075, 0.17, 0.925, 0.895]},
                                         {"label": "source label", "box": [0.06, 0.04, 0.94, 0.15]}],
                    "contrast_reason": "Light monospace text on a dark panel, and an ink label on the cream stage; "
                                       "checked per region."})


def card(bid, act, narration, heading, items, cue_phrases, why, display=None, focus=None):
    return base(bid, act, narration, display, lane="card", proof_gate="SHOW",
                shot={"type": "REMOTION", "source": "own",
                      "remotion": {"pattern": "ShowTellCard", "props": {
                          "kind": "focus", "heading": heading, "items": items,
                          "focus": focus if focus is not None else len(items) - 1, "cues": []}}},
                cue_phrases=cue_phrases, why_card=why)


def verdict(bid, act, narration, title, heading, lines, display=None):
    return base(bid, act, narration, display, lane="bookend", proof_gate="SHOW",
                shot={"type": "REMOTION", "source": "own",
                      "remotion": {"pattern": "ClaudeVerdictArtifact", "props": {
                          "artifactTitle": title, "artifactHeading": heading, "artifactLines": lines,
                          "brandLabel": ME}}},
                qc={"sparse_by_design": True, "sparse_reason": "Verdict artifact page: the Claude UI card is the subject."})


BEATS = [
    # ------------------------------------------------------------------ opening (walker)
    base("B00", "opening · the ask",
         "Hello. I'm Yoon-chee Jahng, a C S Y E seventy-two seventy student. For assignment nine I wrote a change "
         "brief for the enemy tanks in Walker Tank, and asked Claude Code to build it. The prompt on screen is an "
         "illustrative reconstruction. The real prompts are in the repository, under prompts slash a nine.",
         "Hello. I'm Yunqi Zhang, a CSYE 7270 student. For Assignment 9 I wrote a change brief for the enemy tanks in "
         "walker-TANK, and asked Claude Code to build it. The prompt on screen is an illustrative reconstruction. The "
         "real prompts are in the repository, under prompts/a9.",
         lane="bookend", proof_gate="SHOW", lead_silence_s=0.6,
         honesty="illustrative reconstruction of the ask (labelled on screen); the real prompts are prompts/a9/*.txt",
         qc={"sparse_by_design": True, "sparse_reason": "Composer ask: the Claude UI card is the subject."},
         shot={"type": "REMOTION", "source": "own",
               "remotion": {"pattern": "ClaudeComposerAsk", "props": {
                   "command": "Please use Walker to convert my game design document about walker-TANK's enemy tanks "
                              "into a finite state machine in Godot 4.7.2: patrol, chase, attack and take cover, with "
                              "headless tests and a debug view, plus a starter and solution project that teach it.",
                   "topic": "WALKER · CSYE 7270 A9",
                   "segment": "Enemy Tanks That Decide",
                   "greeting": "Hello, Yunqi",
                   "runningText": "illustrative reconstruction · real prompts: prompts/a9/",
                   "folderLabel": "walker-TANK",
                   "modelLabel": "Claude Code", "effortLabel": "",
                   "largeText": True}}}),

    base("B01", "opening · what was built",
         "Here's what was built, at revision " + R_SPOKEN + ". Three enemy tanks that patrol, chase, attack and take "
         "cover, a debug view, twelve AI tests, and a starter and solution project. This film teaches that one game AI "
         "technique, a finite state machine. First I explain it, then I show it running in the real game, and then "
         "you build part of it yourself.",
         "Here's what was built, at revision bb15755. Three enemy tanks that patrol, chase, attack and take cover, a "
         "debug view, twelve AI tests, and a starter and solution project. This film teaches that one game AI "
         "technique, a finite state machine. First I explain it, then I show it running in the real game, and then "
         "you build part of it yourself.",
         lane="bookend", proof_gate="SHOW",
         qc={"sparse_by_design": True, "sparse_reason": "Hesitant-writer summary: the correction is the motion."},
         shot={"type": "REMOTION", "source": "own",
               "show": show((0.0, "types 'This film teaches: smarter enemy tanks'"),
                            (0.6, "'smarter enemy tanks' corrected to 'a finite state machine'")),
               "remotion": {"pattern": "BrutalistHesitantWriter",
                            "props": {"text": "This film teaches:\nsmarter enemy tanks",
                                      "triggerWords": "smarter enemy tanks",
                                      "replacementWords": "a finite state machine",
                                      "banner": "walker-TANK · revision bb15755",
                                      "fontSize": 70, "charMs": 30, "hesitateBetween": 6, "hesitateWithin": 1,
                                      "mistakeRate": 1, "jitter": 20, "seed": SLUG}}},
         motion_claim="The writer types the vague goal (smarter enemy tanks) and corrects it to the technique."),

    # ------------------------------------------------------------------ Explain
    drawn("B02", "explain · one state at a time",
          "An enemy tank is always in exactly one of four states: patrol, chase, attack, or take cover. On a fixed "
          "decision tick, every tenth of a second, it reads a priority table from the top, and the first rule that "
          "holds becomes its state.",
          "B02_FourStates",
          "Four state blocks in a row; one marker sits on PATROL, then hops; a priority ladder is read top-down and "
          "the first true rung lights; a clock dial ticks.",
          [(0.1, "four states"), (0.5, "priority table read top-down"), (0.8, "first rule that holds")]),

    drawn("B03", "explain · perception, decision, clock",
          "So there are three parts. Perception: can it see " + YZ + ", how far away is he, how hurt is it, and is a "
          "wall still standing? Decision: take cover first, then attack, chase, patrol. And the clock: deciding runs "
          "on that tick, while steering, aiming and firing run every physics tick.",
          "B03_PerceiveDecide",
          "Three stations left to right: an eye with four sensor pages (perception), the ladder (decision), a clock "
          "whose ticks drop decisions, beside a fast steering track (every physics tick).",
          [(0.05, "perception"), (0.5, "decision"), (0.7, "clock")],
          display="So there are three parts. Perception: can it see YunqiZ, how far away is he, how hurt is it, and is "
                  "a wall still standing? Decision: take cover first, then attack, chase, patrol. And the clock: "
                  "deciding runs on that tick, while steering, aiming and firing run every physics tick."),

    drawn("B04", "explain · why games use them (F.E.A.R.)",
          "Why do games use state machines? For Fear, by Monolith, from two thousand five, Jeff Orkin's G D C two "
          "thousand six paper, Three States and a Plan, says its characters' state machine has only three states: "
          "go-to, animate, and use smart object. And A-star plans their actions as well as their paths.",
          "B04_Fear",
          "Three plain boxes labelled Goto, Animate, UseSmartObject light in turn; a planner block above draws a "
          "chain of small action cards. Source line on screen. No art from the game.",
          [(0.3, "three states"), (0.8, "A* plans actions and paths")],
          display="Why do games use state machines? For F.E.A.R., by Monolith, from 2005, Jeff Orkin's GDC 2006 "
                  "paper, Three States and a Plan, says its characters' state machine has only three states: Goto, "
                  "Animate, and UseSmartObject. And A* plans their actions as well as their paths."),

    drawn("B05", "explain · why games use them (Pac-Man)",
          "And for Pac-Man, by Namco, from nineteen eighty, Jamey Pittman's Pac-Man Dossier says the ghosts are always "
          "in one of three modes: chase, scatter, or frightened, and chase and scatter switch on a fixed timer.",
          "B05_PacMan",
          "Three plain mode blocks (chase, scatter, frightened); a timer dial sweeps and the marker swaps between "
          "chase and scatter on each full sweep. Source line on screen. No art from the game.",
          [(0.4, "three modes"), (0.75, "fixed timer")],
          display="And for Pac-Man, by Namco, from 1980, Jamey Pittman's Pac-Man Dossier says the ghosts are always in "
                  "one of three modes: chase, scatter, or frightened, and chase and scatter switch on a fixed timer."),

    card("B06", "explain · my learner and the four objectives",
         "My learner has finished assignments one to seven and written a small Godot game, but has never written game "
         "AI. After my tutorial, they can: one, write can-see, with a distance check and a ray. Two, order the states "
         "by priority, so a hurt tank runs before it fires. Three, put the cover point on the far side of the nearest "
         "standing wall. And four, explain why decisions run on a tenth-of-a-second tick, with acc minus-equals zero "
         "point one, not acc equals zero.",
         "Learner: finished A1–A7, new to game AI",
         [{"label": "LO1 · can_see()", "value": "distance + ray"},
          {"label": "LO2 · priority order", "value": "cover > attack"},
          {"label": "LO3 · cover point", "value": "far side"},
          {"label": "LO4 · decision clock", "value": "acc -= 0.1"}],
         ["Two, order", "Three, put", "And four"],
         "The idea is a table (CHANGE-BRIEF §3, LO1–LO4); the lens moving row to row on each spoken number is the "
         "claim: four objectives, one at a time.",
         display="My learner has finished Assignments 1–7 and written a small Godot game, but has never written game "
                 "AI. After my tutorial, they can: one, write can_see(), with a distance check and a ray. Two, order "
                 "the states by priority, so a hurt tank runs before it fires. Three, put the cover point on the far "
                 "side of the nearest standing wall. And four, explain why decisions run on a 0.1 s tick, with "
                 "acc -= 0.1, not acc = 0."),

    # ------------------------------------------------------------------ Show
    capture("B07", "show · before (tag a8)",
            "Before: the tag A eight build. The old enemies wander between random waypoints, and "
            "their turrets track " + YZ + " even through a wall. The readout shows each turret a few degrees off him "
            "while its line of sight is blocked.",
            ["a8"], "YunqiZ parks behind a wall; three old enemies wander; readout shows turret off-angle and BLOCKED.",
            ("0.1", "YunqiZ drives behind the wall"), ("0.5", "turrets track him through it"),
            display="Before: the tag a8 build. The old enemies wander between random waypoints, and "
                    "their turrets track YunqiZ even through a wall. The readout shows each turret a few degrees off "
                    "him while its line of sight is blocked."),

    capture("B08", "show · scenario 1: notice, chase, attack",
            "Now the state machine, at " + R_SPOKEN + ", in the real level, with the debug view on: F three. A patrolling tank sees " + YZ + " inside four hundred and twenty pixels, and patrol becomes chase. Inside three hundred, it stops in attack, and fires.",
            ["s1"], "s1 take: YunqiZ drives into the open; tank 2 PATROL -> CHASE (green line), closes in, ATTACK, fires.",
            ("0.4", "PATROL -> CHASE"), ("0.8", "ATTACK and fire"),
            display="Now the state machine, at bb15755, in the real level, with the debug view on: F3. A patrolling tank sees YunqiZ inside 420 pixels, and patrol becomes chase. Inside 300, it stops in attack, and fires."),

    capture("B09", "show · scenario 1: hide, give up",
            "Behind the wall, the first tank's line is red. Two seconds after it last saw him, it's back to patrol. "
            "A second tank finds him from the other side.",
            ["s1"], "s1 take, continued: YunqiZ hidden; tank 1 line red, CHASE, PATROL 1.9 s after it last saw him; "
                    "tank 2 notices from another side, ATTACK, fires.",
            ("0.1", "line red"), ("0.3", "PATROL"), ("0.6", "second tank ATTACK")),

    capture("B10", "show · scenario 2: hurt, take cover",
            "Scenario two is the cover yard: one tank, three walls. " + YZ + " hits the tank twice. At forty percent health or less, take cover outranks attack: it switches to take cover, and drives to the cross, on the far side of the nearest wall.",
            ["s2"], "s2 take: two hits (75 -> 25 health), TAKE_COVER, drive to the cross behind the nearest wall.",
            ("0.3", "two hits"), ("0.6", "TAKE_COVER"), ("0.9", "at the cross"),
            display="Scenario two is the cover yard: one tank, three walls. YunqiZ hits the tank twice. At forty percent health or less, take cover outranks attack: it switches to take cover, and drives to the cross, on the far side of the nearest wall."),

    capture("B11", "show · scenario 2: wall lost",
            "Then " + YZ + " shoots that wall to rubble. A broken wall isn't cover, so the cross jumps to the next standing wall.",
            ["s2"], "s2 take, continued: the wall cracks and breaks; the cross jumps to the next wall; the tank drives there.",
            ("0.4", "wall broken"), ("0.7", "cross moves"),
            display="Then YunqiZ shoots that wall to rubble. A broken wall isn't cover, so the cross jumps to the next standing wall."),

    capture("B12", "show · the bug my playtest found",
            "My playtest found this bug. At commit c one six oh six c a, the chasing tank's ray clears the wall's corner by a pixel, but its body doesn't. It's stuck. After the fix, at " + R_SPOKEN + ", from the same start, it detours round the end.",
            ["stuck_before", "stuck_after"],
            "First half: c1606ca, the tank pressed on the wall's end (readout: moved 0.0 px). Second half: bb15755, "
            "same start, the tank slides round the end.",
            ("0.1", "stuck at c1606ca"), ("0.65", "after the fix: detour"),
            display="My playtest found this bug. At commit c1606ca, the chasing tank's ray clears the wall's corner by a pixel, but its body doesn't. It's stuck. After the fix, at bb15755, from the same start, it detours round the end."),

    panel("B13", "show · R11 failed first, then passed",
          "I had the test written first. Rule R eleven: no tank stays blocked for more than one second. On the old "
          "code it failed: blocked for five point one two seconds. After the fix it passes: zero point zero three.",
          "log", "Two rendered log excerpts: before (FAIL, 307 ticks, 5.12 s) and after (PASS, 2 ticks, 0.03 s).",
          "logs/r11_before_fix_60fps.log (my run on the unfixed code, committed before the fix) and "
          "logs/game_test_ai_r11_unstick_60fps.log (after the fix), both at " + REV,
          display="I had the test written first. Rule R11: no tank stays blocked for more than one second. On the old "
                  "code it failed: blocked for 5.12 seconds. After the fix it passes: 0.03."),

    panel("B14", "show · code: the priority table",
          "In the code, the priority table is one if-chain in decide. Hurt, with a wall standing: take cover. Seen, "
          "and in attack range: attack. Seen, or lost less than two seconds ago: chase. Otherwise: patrol.",
          "code", "enemy_fsm.gd _decide(): the if/elif chain; each branch highlights as it is named.",
          "scripts/ai/enemy_fsm.gd at " + REV,
          display="In the code, the priority table is one if-chain in _decide(). Hurt, with a wall standing: take "
                  "cover. Seen, and in attack range: attack. Seen, or lost less than two seconds ago: chase. "
                  "Otherwise: patrol."),

    capture("B15", "show · behaviour: cover outranks attack",
            "That order is why the hurt tank stopped firing and ran for cover.",
            ["s2"], "Replay of the s2 take around the second hit: ATTACK -> TAKE_COVER.", ("0.5", "TAKE_COVER"),
            replay_of="B10"),

    panel("B16", "show · code: hysteresis",
          "Hysteresis: a tank enters attack at three hundred pixels, but leaves only beyond three hundred and forty. "
          "Sight works the same way: four twenty in, four eighty out.",
          "code", "The four range constants and the line that picks the exit range while in ATTACK.",
          "scripts/ai/enemy_fsm.gd at " + REV,
          display="Hysteresis: a tank enters attack at 300 pixels, but leaves only beyond 340. Sight works the same "
                  "way: 420 in, 480 out."),

    capture("B17", "show · behaviour: parked at 307 px, still ATTACK",
            "From the hysteresis test's start positions, " + YZ + " drives in, backs off, and parks at three hundred and seven pixels. The tank stays in attack.",
            ["hyst"], "hyst take: drive in to under 300 px (ATTACK), back out, park at 306.7 px; ATTACK holds.",
            ("0.3", "ATTACK"), ("0.6", "parked at 306.7 px"),
            display="From the hysteresis test's start positions, YunqiZ drives in, backs off, and parks at 307 pixels. The tank stays in attack."),

    panel("B18", "show · code: the decision clock",
          "The clock: add the physics delta, and while a tenth of a second has built up, subtract it, and decide. "
          "Subtracting keeps the leftover time. Setting it to zero would throw it away.",
          "code", "tick(): _acc += delta; while loop; _acc -= DECISION_TICK; _decide().",
          "scripts/ai/enemy_fsm.gd at " + REV),

    card("B19", "show · measured cost",
         "And deciding ten times a second keeps it cheap. I measured zero point zero one four three milliseconds per "
         "enemy per physics tick, at twelve enemies, worst case, on an i7 twelve-seven-hundred H, over three runs. "
         "The budget is zero point zero five.",
         "12 enemies · worst case · i7-12700H",
         [{"label": "run 1", "value": "0.0143 ms"}, {"label": "run 2", "value": "0.0145 ms"},
          {"label": "run 3", "value": "0.0143 ms"}, {"label": "budget", "value": "0.05 ms"}],
         ["worst case", "over three runs", "The budget"],
         "The idea is a set of real measured numbers (logs/cost_ai_run1-3.log); the lens landing on the budget row "
         "is the claim: measured against the budget.",
         display="And deciding ten times a second keeps it cheap. I measured 0.0143 milliseconds per enemy per physics "
                 "tick, at 12 enemies, worst case, on an i7-12700H, over three runs. The budget is 0.05."),

    panel("B20", "show · code: the cover point",
          "The cover point is one line: the wall's position, plus the direction from " + YZ + " to the wall, times "
          "forty-four pixels. Wall minus player, not player minus wall.",
          "code", "_pick_cover(): the cover point line highlighted.",
          "scripts/ai/enemy_fsm.gd at " + REV,
          display="The cover point is one line: the wall's position, plus the direction from YunqiZ to the wall, times "
                  "44 pixels. Wall minus player, not player minus wall."),

    capture("B21", "show · behaviour: the cross",
            "That's the cross: always on the side away from " + YZ + ".",
            ["s2"], "Replay of the s2 take: the cross behind the wall, the tank arriving.", ("0.5", "cross"),
            replay_of="B10", display="That's the cross: always on the side away from YunqiZ."),

    panel("B22", "show · code: blocked and the detour",
          "And the fix. A tank is blocked if it wants to move, but moved less than two pixels in half a second. "
          "Blocked in chase, it detours past the nearer end of the wall. Blocked in patrol, it picks a new waypoint.",
          "code", "_is_blocked() and the CHASE/PATROL branches of _decide().",
          "scripts/ai/enemy_fsm.gd at " + REV),

    capture("B23", "show · behaviour: the detour",
            "That's the detour you saw, at the fixed revision.",
            ["stuck_after"], "Replay of the stuck_after take: the slide round the wall's end.", ("0.5", "detour"),
            replay_of="B12"),

    # ------------------------------------------------------------------ Try
    panel("B24", "try · run E1's check",
          "Your turn to build it. Clone the repository, set GODOT to your Godot four point seven point two console "
          "executable, and run import-teach. Then run E1's check on teach slash starter. It fails, and the message "
          "tells you what to do: can-see returned false for " + YZ + " in the open at two hundred pixels. Check the "
          "distance test, and return true when the first thing the ray hits is " + YZ + ".",
          "terminal", "The command, then the real FAIL output; the failure message highlights.",
          "evidence/terminal/e1_starter_fail.txt: my run, 2026-12-10, on a git-archive scratch copy of " + REV,
          display="Your turn to build it. Clone the repository, set GODOT to your Godot 4.7.2 console executable, and "
                  "run import-teach. Then run E1's check on teach/starter. It fails, and the message tells you what "
                  "to do: can_see returned false for YunqiZ in the open at 200 px. Check the distance test, and "
                  "return true when the first thing the ray hits is YunqiZ."),

    panel("B25", "try · write can_see()",
          "Write can-see in enemy teach dot G D. Distance first, because it's cheap. Then one ray from the tank to the "
          "target, on mask one or two, excluding the tank. Then compare hit dot collider with the target: a wall in "
          "the way means not seen.",
          "code", "The diff of my fix in the starter's enemy_teach.gd: skeleton out, five lines in.",
          "evidence/terminal/e1_fix.diff: the edit I made in the scratch copy's teach/starter/scripts/enemy_teach.gd",
          display="Write can_see() in enemy_teach.gd. Distance first, because it's cheap. Then one ray from the tank to "
                  "the target, on mask 1 | 2, excluding the tank. Then compare hit.collider with the target: a wall "
                  "in the way means not seen."),

    panel("B26", "try · rerun: PASS",
          "Run the check again. Result: pass. Seen in the open, not seen behind the wall, and not seen at five "
          "hundred pixels.",
          "terminal", "The same command, then the real PASS output.",
          "evidence/terminal/e1_fixed_pass.txt: my run, 2026-12-10, after the edit"),

    panel("B27", "try · the challenge",
          "Then the challenge, from tutorial section ten. Its scene runs physics at forty-five hertz, where a tenth of "
          "a second isn't a whole number of ticks. With acc minus-equals zero point one, it prints: seventeen "
          "decisions, mean interval zero point one. Change it to acc equals zero, compare, and explain the difference.",
          "terminal", "The challenge command and its real output; the 'mean interval 0.1000 s' line highlights.",
          "evidence/terminal/challenge.txt: my run, 2026-12-10, teach/solution at " + REV + " (--quit-after 300 added "
          "so the window closes by itself)",
          display="Then the challenge, from tutorial section 10. Its scene runs physics at 45 Hz, where 0.1 s isn't a "
                  "whole number of ticks. With acc -= 0.1, it prints: 17 decisions, mean interval 0.1000 s. Change it "
                  "to acc = 0, compare, and explain the difference."),

    # ------------------------------------------------------------------ close
    verdict("B28", "verdict · what the checks prove",
            "So, the verdict. Twelve AI tests pass, the twenty-one earlier runs are unchanged, nine of nine deliberate "
            "mutations were caught, and every exercise check fails on the starter and passes on the solution. That "
            "proves the code meets the checks. It doesn't prove a learner understood, and no headless run shows "
            "whether the AI looks right. That was my playtest, with F three.",
            "Verdict", "What the checks prove — and don't",
            ["12 AI tests pass; the 21 earlier runs are unchanged",
             "9 of 9 deliberate mutations caught",
             "Every exercise check: FAIL on starter, PASS on solution",
             "Not proved: that a learner understood",
             "Not headless: does the AI look right? My F3 playtest"],
            display="So, the verdict. Twelve AI tests pass, the 21 earlier runs are unchanged, 9 of 9 deliberate "
                    "mutations were caught, and every exercise check fails on the starter and passes on the solution. "
                    "That proves the code meets the checks. It doesn't prove a learner understood, and no headless run "
                    "shows whether the AI looks right. That was my playtest, with F3."),

    verdict("B29", "verdict · the tryout that did not happen",
            "There was no tryout, so every claim about how well the teaching works is a prediction. What I did "
            "observe: my E1 prediction, a ray hitting its own tank, was wrong in Godot four point seven point two. And "
            "my fresh-clone walkthrough found four gaps in the tutorial, which I fixed.",
            "Verdict", "No tryout yet",
            ["Teaching effect: a prediction, not observed",
             "Observed: my E1 trap (ray hits own tank) does not occur in Godot 4.7.2",
             "Observed: my fresh-clone walkthrough found 4 tutorial gaps; fixed"],
            display="There was no tryout, so every claim about how well the teaching works is a prediction. What I did "
                    "observe: my E1 prediction, a ray hitting its own tank, was wrong in Godot 4.7.2. And my "
                    "fresh-clone walkthrough found four gaps in the tutorial, which I fixed."),

    verdict("B30", "close · next step and who did what",
            "The next step is a real learner tryout, then the title, win and lose screens from my assignment eight pitch. "
         "Who did what: I wrote the brief, the learning objectives, the exercise plan, and the tutorial prose, in "
         "Chinese, translated by Claude chat. I found the stuck-tank bug in play, and checked every result. Claude "
         "Code wrote the state machine, the tests, the teaching projects, and this film. Claude chat drafted prompts, "
         "revisions, the debugging guide, and translations.",
            "Next step", "A real learner tryout · who did what",
            ["Next: a learner tryout, then the title and win/lose screens from my A8 pitch",
             "Me: the brief, the LOs, the exercise plan, the tutorial prose (Chinese, translated by Claude chat)",
             "Me: found the stuck-tank bug in play; checked every result",
             "Claude Code: the state machine, the tests, the teaching projects, this film",
             "Claude chat: prompts, revisions, the debugging guide, translations"],
            display="The next step is a real learner tryout, then the title, win and lose screens from my Assignment 8 "
                 "pitch. Who did what: I wrote the brief, the learning objectives, the exercise plan, and the tutorial "
                 "prose, in Chinese, translated by Claude chat. I found the stuck-tank bug in play, and checked every "
                 "result. Claude Code wrote the state machine, the tests, the teaching projects, and this film. Claude "
                 "chat drafted prompts, revisions, the debugging guide, and translations."),

    base("BHTF", "your turn",
         "Your turn. Paste this into Claude, or just do it: clone Walker Tank at " + R_SPOKEN + ", open teach slash "
         "starter, and write choose-state for exercise two. Run its check until it says pass, then note which failure "
         "message pointed you to the fix. That's my film. Thanks for watching.",
         "Your turn. Paste this into Claude, or just do it: clone walker-TANK at bb15755, open teach/starter, and write "
         "choose_state() for exercise two. Run its check until it says PASS, then note which failure message pointed "
         "you to the fix. That's my film. Thanks for watching.",
         lane="bookend", proof_gate="SHOW",
         qc={"sparse_by_design": True, "sparse_reason": "Your Turn composer: the Claude UI card is the subject."},
         shot={"type": "REMOTION", "source": "own",
               "remotion": {"pattern": "ClaudeComposerAsk", "props": {
                   "command": "Clone walker-TANK at bb15755, open teach/starter and write choose_state() in "
                              "scripts/e2_choose_state.gd. Run check_e2_choose_state.gd until it prints RESULT: PASS, "
                              "then tell me which failure message pointed you to the fix.",
                   "topic": "YOUR TURN · E2",
                   "segment": "Write choose_state()",
                   "greeting": "Your turn.",
                   "runningText": "",
                   "output": ["Check 1: the starter run FAILs first, with a teaching message",
                              "Check 2: your run prints RESULT: PASS"],
                   "folderLabel": "walker-TANK",
                   "modelLabel": "Claude Code", "effortLabel": "",
                   "largeText": True}}}),

    base("BOUT", "outro",
         "Walker Tank: Enemy Tanks That Decide. Yoon-chee Jahng. Revision " + R_SPOKEN + ".",
         f"{TITLE}. {ME}. Revision {REV}.",
         lane="manim", proof_gate="SHOW", kind="outro_voice", tail_silence_s=1.0,
         qc={"sparse_by_design": True, "sparse_reason": "Title card: title, name and revision on a cream stage."},
         shot={"type": "GRAPHIC", "source": "own", "visual_intent": "Title, my name, the revision shown; spoken, no music.",
               "show": show((0.0, "title"), (0.3, "name + revision")), "manim": {"class": "BOUT_Title"},
               "remotion": {"props": {"title": TITLE, "handle": ME, "subline": ""}}},
         role_note="Own outro: ClaudeTitleOutro hardcodes another channel's handle, which the film prompt forbids. "
                   "Spoken, never scored: title, my name, the revision; 1.0 s silent tail."),
]

meta = {
    "slug": SLUG, "title": TITLE, "topic": "CSYE 7270 · A9 · TEACHING A TECHNIQUE", "skill": "godot-waikthrough",
    "style_preset": "show-tell",
    "builders": ["godot-waikthrough (walker mode)", "show-tell (Explain drawings)"],
    "channel": ME, "channel_title": ME, "folderLabel": ME, "greeting": "Hello", "persona": f"{ME} (CSYE 7270 student)",
    "presenter": ME, "credit": ME, "voice": "am_onyx", "voice_kokoro": "am_onyx", "engine": "kokoro",
    "clock": "narration", "palette": "claude", "register": "Teardown", "fps": 30, "aspect_ratio": "16:9",
    "width": 3840, "height": 2160, "caption_policy": "none", "captions": False,
    "bookend_exempt": ["outro"],
    "bookend_exempt_reason": "The outro is the film's own spoken title card with my name and the revision (BOUT, "
                             "Manim): ClaudeTitleOutro hardcodes another channel's handle, which the film prompt "
                             "forbids (no instructor name, persona, channel or credit line).",
    "audience": "CSYE 7270 reviewers; programmers who finished A1–A7 and are new to game AI",
    "source_doc": "walker-TANK at bb15755: CHANGE-BRIEF.md, teach/TUTORIAL.md, teach/DEBUGGING.md, FRICTIONAL.md, "
                  "scripts/ai/enemy_fsm.gd, logs/; Orkin GDC 2006; Pittman, The Pac-Man Dossier",
    "game": {"name": "walker-TANK", "path": "D:/CSYE7270/assignment2/walker-TANK", "revision": REV,
             "before_tag_a8": "13f70c2", "bug_commit": "c1606ca", "engine": "Godot 4.7.2.stable.official.ed1daf0bf"},
    "playlist": "", "chapter_number": 0, "tags": ["walker-TANK", "Godot", "CSYE 7270", "game AI", "state machine"],
}


def main():
    sp = REEL / "beat_sheet.json"
    old = {}
    if sp.exists():
        for b in json.loads(sp.read_text(encoding="utf-8"))["beats"]:
            old[b["beat_id"]] = b
    for b in BEATS:
        o = old.get(b["beat_id"])
        if o and o.get("narration_text") == b["narration_text"]:
            for k in KEEP:
                if k in o:
                    b[k] = o[k]
        if b.get("lane") == "card":
            # lens moves on the spoken words (character share of the padded audio), out of GATE T's 45-55 % window
            n = b["narration_text"]
            cues = []
            pad = b.get("audio_pad")
            for ph in b["cue_phrases"]:
                c = n.index(ph) / len(n)
                if pad:
                    c = (pad["lead_s"] + b["tts_duration_s"] * c) / b["actual_duration_s"]
                c = round(c, 3)
                if 0.42 < c < 0.58:
                    c = 0.42 if c < 0.5 else 0.58
                cues.append(c)
            b["shot"]["remotion"]["props"]["cues"] = cues
        if b["shot"]["type"] == "REMOTION" and b.get("actual_duration_s"):
            b["shot"]["remotion"]["props"]["durationSeconds"] = b["actual_duration_s"]
    sp.write_text(json.dumps({"metadata": meta, "beats": BEATS}, ensure_ascii=False, indent=1), encoding="utf-8")
    words = sum(len(b["narration_text"].split()) for b in BEATS)
    print(len(BEATS), "beats;", words, "words; est", round(sum(b["estimated_duration_s"] for b in BEATS)), "s")


if __name__ == "__main__":
    main()
