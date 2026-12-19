"""Author beat_sheet.json for walker-tank-a10-walkthrough (CSYE 7270 A10, film 1: what the finished game does).

Builder: godot-waikthrough, walker mode: B00 composer ask (illustrative reconstruction), B01 built-result summary
(hesitant writer), the gameplay walkthrough (real captures of revision 8780c5d), Verdict -> Your Turn -> contributions
and sign-off -> the outro card. Order and content follow prompts/a10/film-1-walkthrough-prompt.md (beats 1-13).
Media precedence in the compositor: media/<beat>.mp4 (captures, screenshots, rendered file; scripts/make_media.py)
> manim/<beat>.mp4 (BOUT) > Remotion clips (bookends).

Identity (film prompt, graded): the narrator speaks as Yunqi Zhang, first person. No instructor name, persona,
channel or credit line: ClaudeTitleOutro hardcodes another channel's handle, so the outro is the film's own Manim
card (BOUT). Remotion bookends get neutral props (greeting, folderLabel, brandLabel).

Numbers about the captured round are read from the take's own log (scripts/facts.py), never typed by hand.
Every other claim comes from README.md (A10), GDD.md, TEST-REPORT.md, PERFORMANCE.md, CHANGE-BRIEF.md,
FRICTIONAL.md (A10), HANDOFF.md (top) or evidence/a10/ (FACTCHECK.md maps each one).
Names are spelled phonetically in narration_text for Kokoro; written spellings are in display_text.
Run: python scripts/make_sheet.py
"""
import json, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from facts import facts, s  # noqa: E402

REEL = Path(__file__).resolve().parents[1]
SLUG = "walker-tank-a10-walkthrough"
TITLE = "walker-TANK: What the Finished Game Does"
ME = "Yunqi Zhang"
REV = "8780c5d"
R_SPOKEN = "eight seven eight zero c five d"
YZ = "Yoon-chee Zee"          # YunqiZ, spoken
KEEP = ("min_frames", "audio_file", "actual_duration_s", "tts_duration_s", "audio_pad", "render_duration_s", "build",
        "game_audio")
F = facts()

NUM = {1: "one", 2: "two", 3: "three", 4: "four", 5: "five"}


def spoken_s(x):
    """1.57 -> 'one point six' (one decimal)."""
    a, b = f"{x:.1f}".split(".")
    words = {"0": "zero", "1": "one", "2": "two", "3": "three", "4": "four", "5": "five", "6": "six", "7": "seven",
             "8": "eight", "9": "nine"}
    return f"{words.get(a, a)} point {words[b]}"


def spoken_time(t):
    """41.43 -> 'forty-one point four three'."""
    tens = ["", "", "twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety"]
    ones = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine"]
    teens = ["ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen"]
    w, frac = f"{t:.2f}".split(".")
    n = int(w)
    if n < 10:
        wn = ones[n]
    elif n < 20:
        wn = teens[n - 10]
    else:
        wn = tens[n // 10] + ("" if n % 10 == 0 else "-" + ones[n % 10])
    return f"{wn} point {ones[int(frac[0])]} {ones[int(frac[1])]}"


RT = F["round_time"]
RESP = F["respawned"]["after_resume_s"]
PAUSED = F["respawned"]["paused_s"]
LOST_TO_PATROL = s(F["star_patrol"]["frame"] - F["star_lost"]["frame"])


def show(*ev):
    return [{"at": a, "event": e} for a, e in ev]


def base(bid, act, narration, display=None, **extra):
    b = {"beat_id": bid, "act": act, "narration_text": narration, "voice": "am_onyx", "engine": "kokoro",
         "estimated_duration_s": round(len(narration.split()) / 2.6, 1)}
    if display:
        b["display_text"] = display
    b.update(extra)
    return b


PLAQUE_QC = {"full_bleed": True,
             "contrast_regions": [{"label": "capture label plaque", "box": [0.58, 0.035, 0.98, 0.11]}],
             "contrast_reason": "Full-frame gameplay capture: the game's own colours are not text; the label plaque "
                                "is a dark box with white type, checked per region. The game's HUD, menus and debug "
                                "labels are part of the captured frame."}
TAKE_PROV = ("Godot 4.7.2 Movie Maker, native 3840x2160, 30 fps, of the real game on a git-archive scratch copy of "
             "8780c5d started at its own main scene (scenes/menu.tscn) with APPDATA = film-appdata (empty before the "
             "round take); input only by scripts/film_driver.gd as keyboard/mouse events (Input.parse_input_event: "
             "W A S D, Q E, Space, Esc, Enter, Up, Down, F3; mouse motion); no setup; frames in order, never retimed.")


def capture(bid, act, narration, intent, *ev, display=None, takes=("round",), excerpt=None, game_audio=True):
    b = base(bid, act, narration, display, lane="capture", proof_gate="SHOW", kind="capture",
             honesty="real capture, scripted input — not a playtest" + (f"; excerpt of the round take ({excerpt}), "
                                                                        "labelled EXCERPT" if excerpt else ""),
             shot={"type": "VIDEO", "class": "SHOW", "source": "film-capture (scripted input)",
                   "visual_intent": intent, "show": show(*ev), "provenance": TAKE_PROV + " Takes: " + ", ".join(takes),
                   "evidence_media": f"media/{bid}.mp4", "takes": list(takes)},
             qc=dict(PLAQUE_QC), game_audio_wanted=game_audio)
    if bid in ("B02", "B18", "B19"):  # beats that show the game's own start menu
        b["qc"]["sparse_by_design"] = True
        b["qc"]["sparse_reason"] = ("The game's own start menu, captured as it is: a title, the best time and two "
                                    "buttons on a dark screen. Adding content would misrepresent the game.")
    return b


def still(bid, act, narration, kind, intent, source, display=None):
    """A screenshot of mine or a rendered file, built by make_media.py on the cream stage with a label."""
    return base(bid, act, narration, display, lane="media", proof_gate="SHOW", kind=kind,
                honesty=("my own playtest screenshot (labelled with its date), not a film capture" if kind == "screenshot"
                         else "rendered from the real file's text (labelled RENDERED FILE), not a screenshot"),
                shot={"type": "VIDEO", "class": "SHOW", "source": "own render" if kind != "screenshot" else "evidence/a10 screenshot",
                      "visual_intent": intent, "provenance": source, "evidence_media": f"media/{bid}.mp4"},
                qc={"full_bleed": False,
                    "contrast_regions": [{"label": "label", "box": [0.04, 0.025, 0.96, 0.12]}],
                    "contrast_reason": "Ink label on the cream stage, checked as a region; the screenshot / panel is "
                                       "the evidence itself (its own colours are not film typography)."})


def verdict(bid, act, narration, title, heading, lines, display=None):
    return base(bid, act, narration, display, lane="bookend", proof_gate="SHOW",
                shot={"type": "REMOTION", "source": "own",
                      "remotion": {"pattern": "ClaudeVerdictArtifact", "props": {
                          "artifactTitle": title, "artifactHeading": heading, "artifactLines": lines,
                          "brandLabel": ME}}},
                qc={"sparse_by_design": True, "sparse_reason": "Verdict artifact page: the Claude UI card is the subject."})


star_hits = len([e for e in F["star_hits"] if e["hp"] < 75])
kill1_label = F["kills"][0]["remaining_label"]

BEATS = [
    # ------------------------------------------------------------------ opening (walker)
    base("B00", "opening · the ask",
         "Hello. I'm Yoon-chee Jahng, a C S Y E seventy-two seventy student. This is my final project, Walker Tank: "
         "a top-down tank game in Godot four point seven point two, which I built across the semester. The prompt on "
         "screen is an illustrative reconstruction. My real prompts are in the repository, under prompts.",
         "Hello. I'm Yunqi Zhang, a CSYE 7270 student. This is my final project, walker-TANK: a top-down tank game in "
         "Godot 4.7.2, which I built across the semester. The prompt on screen is an illustrative reconstruction. My "
         "real prompts are in the repository, under prompts/.",
         lane="bookend", proof_gate="SHOW", lead_silence_s=0.6,
         honesty="illustrative reconstruction of the ask (labelled on screen); the real prompts are prompts/a2-a10",
         qc={"sparse_by_design": True, "sparse_reason": "Composer ask: the Claude UI card is the subject."},
         shot={"type": "REMOTION", "source": "own",
               "remotion": {"pattern": "ClaudeComposerAsk", "props": {
                   "command": "Please use Walker to convert my game design document about walker-TANK into a playable "
                              "Godot 4.7.2 game: YunqiZ, a tank, drives through a ruined brick battlefield, hides "
                              "behind cover that breaks under fire, and destroys three enemy tanks.",
                   "topic": "WALKER · CSYE 7270 A10",
                   "segment": "What the Finished Game Does",
                   "greeting": "Hello, Yunqi",
                   "runningText": "illustrative reconstruction · real prompts: prompts/",
                   "folderLabel": "walker-TANK",
                   "modelLabel": "Claude Code",
                   "effortLabel": "",
                   "largeText": True}}}),

    base("B01", "opening · what was built",
         "This film shows what the finished game does, at revision " + R_SPOKEN + ". One arena, three enemy tanks run "
         "by a state machine, brick cover that breaks, a start menu, a pause menu, a best time saved to disk, and a "
         "Windows build. Every gameplay shot is my film driver pressing the keys: scripted input, not a playtest.",
         f"This film shows what the finished game does, at revision {REV}. One arena, three enemy tanks run by a state "
         "machine, brick cover that breaks, a start menu, a pause menu, a best time saved to disk, and a Windows build. "
         "Every gameplay shot is my film driver pressing the keys: scripted input, not a playtest.",
         lane="bookend", proof_gate="SHOW",
         qc={"sparse_by_design": True, "sparse_reason": "Hesitant-writer summary: the correction is the motion."},
         shot={"type": "REMOTION", "source": "own",
               "show": show((0.0, "types 'This film shows: every feature I planned'"),
                            (0.6, "'every feature I planned' corrected to 'what the finished game does'")),
               "remotion": {"pattern": "BrutalistHesitantWriter", "props": {
                   "text": "This film shows:\nevery feature I planned",
                   "triggerWords": "every feature I planned",
                   "replacementWords": "what the finished game does",
                   "banner": f"walker-TANK · revision {REV}",
                   "fontSize": 70, "charMs": 30, "hesitateBetween": 6, "hesitateWithin": 1, "mistakeRate": 1,
                   "jitter": 20, "seed": SLUG}}},
         motion_claim="The writer types the planned scope and corrects it to what the finished game does (most of the "
                      "GDD is proposed, GDD.md)."),

    # ------------------------------------------------------------------ the walkthrough
    capture("B02", "walkthrough · launch",
            "I start with an empty save folder. The menu says: best, none yet. Down moves the focus to Quit, Up brings "
            "it back to Start, and Enter starts the round.",
            "Start menu from launch: 'Best: none yet'; focus Start -> Quit -> Start; Enter loads the round.",
            (0.0, "menu, Best: none yet"), (s(F["tap_down1"]["frame"]), "Down: focus to Quit"),
            (s(F["tap_up1"]["frame"]), "Up: focus to Start"), (s(F["tap_enter1"]["frame"]), "Enter: the round starts"),
            display="I start with an empty save folder. The menu says \"Best: none yet\". Down moves the focus to Quit, Up "
                    "brings it back to Start, and Enter starts the round."),
    capture("B03", "walkthrough · drive and aim",
            "W A S D drives and the mouse aims. Q and E turn the turret, new in assignment ten, for play without a "
            "mouse.",
            "WASD driving, a mouse sweep of the turret, then E and Q turning it.",
            (0.0, "WASD"), (s(F["qe_start"]["frame"] - F["round_start"]), "E, then Q"),
            display="WASD drives and the mouse aims. Q and E turn the turret, new in Assignment 10, for play without a "
                    "mouse."),
    capture("B04", "walkthrough · fire, brick cover",
            "Space fires. The wall cracks after two hits, and breaks after four.",
            "Four shots at the wall on the bottom row: cracked at the second hit, rubble at the fourth.",
            (0.0, "Space fires"), (0.0, "crack at hit 2, rubble at hit 4")),
    capture("B05", "walkthrough · first kill, the counter",
            "Three hits destroy the first enemy tank, and the counter drops to two.",
            "Fight with the nearest tank; it is destroyed; 'Enemy tanks left: 2'.",
            (0.0, "fight"), (0.0, "destroyed, counter 3 -> 2")),
    # the earlier layers, each as it happens in this round (excerpts of the same take, labelled)
    capture("B06", "walkthrough · layers: A2",
            "The sprites and the sound effects are from assignment two: the tanks in eight facings, and a sound on "
            "every shot, hit and explosion.",
            "Excerpt: tanks turning through their facings while firing; game sound audible under the voice.",
            (0.0, "sprites + sound"), excerpt="A2",
            display="The sprites and the sound effects are from Assignment 2: the tanks in eight facings, and a sound on "
                    "every shot, hit and explosion."),
    capture("B07", "walkthrough · layers: A5",
            f"The red flash when {YZ} is hit is my hit-flash shader from assignment five. That assignment's brick "
            "materials are on the 3D walls, which this 2D round doesn't use.",
            "Excerpt: YunqiZ hit; its hull and turret flash red and fade.",
            (0.0, "hit flash"), excerpt="A5",
            display="The red flash when YunqiZ is hit is my hit-flash shader from Assignment 5. That assignment's brick "
                    "materials are on the 3D walls, which this 2D round doesn't use."),
    capture("B08", "walkthrough · layers: A6",
            "The burst on every wall hit, and the smoke from a damaged tank, are the particle effects from assignment six.",
            "Excerpt: a cover-hit burst at the shell's contact point; smoke rising from a damaged tank.",
            (0.0, "cover-hit burst, damage smoke"), excerpt="A6",
            display="The burst on every wall hit, and the smoke from a damaged tank, are the particle effects from "
                    "Assignment 6."),
    capture("B09", "walkthrough · layers: A7",
            "The dust behind a moving tank, and the recoil on every shot, are the animation from assignment seven.",
            "Excerpt: track dust behind YunqiZ while it drives; the hull and turret kick back on a shot.",
            (0.0, "track dust, recoil"), excerpt="A7",
            display="The dust behind a moving tank, and the recoil on every shot, are the animation from Assignment 7."),
    capture("B10", "walkthrough · the A9 state machine: the debug view",
            "F three shows the debug view: the state machine from assignment nine, now running in the finished game, "
            "with menus, pause and respawn around it.",
            "F3 on: each tank's state name, its sight and attack circles, and its line to YunqiZ.",
            (0.0, "F3"),
            display="F3 shows the debug view: the state machine from Assignment 9, now running in the finished game, "
                    "with menus, pause and respawn around it."),
    capture("B11", "walkthrough · the A9 state machine: notice, attack",
            "A patrolling tank notices " + YZ + ": chase. In range, it stops and fires: attack.",
            "A tank PATROL -> CHASE -> ATTACK, stops and fires.",
            (0.0, "PATROL -> CHASE"), (0.0, "ATTACK"), (0.0, "fires"),
            display="A patrolling tank notices YunqiZ: CHASE. In range, it stops and fires: ATTACK."),
    capture("B12", "walkthrough · the A9 state machine: lose sight, patrol",
            f"{YZ} hides behind a wall. The tank loses sight of it, and {spoken_s(LOST_TO_PATROL)} seconds later it "
            "goes back to patrol.",
            "YunqiZ drives behind a wall; the tank's line turns red; it shows CHASE, then PATROL.",
            (0.0, "hide"), (0.0, "line red, then PATROL"),
            display=f"YunqiZ hides behind a wall. The tank loses sight of it, and {LOST_TO_PATROL:.1f} seconds later it "
                    "goes back to PATROL."),
    capture("B13", "walkthrough · the A9 state machine: take cover",
            "I hit that tank twice. Down to a third of its health, it switches to take cover, and drives to the far "
            "side of a wall.",
            "Two hits on the tank (75 -> 25); TAKE_COVER; it drives to the cross on the far side of a wall.",
            (0.0, "two hits"), (0.0, "TAKE_COVER"), (0.0, "at the cover point"),
            display="I hit that tank twice. Down to a third of its health, it switches to TAKE_COVER, and drives to the "
                    "far side of a wall."),
    capture("B14", "walkthrough · failure: destroyed, paused",
            f"Now a failure. {YZ} is destroyed, and the message says respawning. I pause at once. Only paused and "
            "the pause menu show, and the tank stays a wreck while paused.",
            "YunqiZ destroyed; 'YunqiZ destroyed - respawning'; Esc: PAUSED and the pause menu only; still a wreck.",
            (0.0, "destroyed"), (0.0, "message"), (0.0, "Esc: PAUSED, no message"),
            display="Now a failure. YunqiZ is destroyed, and the message says respawning. I pause at once. Only PAUSED "
                    "and the pause menu show, and the tank stays a wreck while paused."),
    capture("B15", "walkthrough · recovery: resume, respawn",
            f"Resume. {YZ} respawns {spoken_s(RESP)} seconds later: two seconds of unpaused game time after it was "
            "destroyed.",
            "Enter on Resume; the message is back; YunqiZ respawns at the spawn point.",
            (0.0, "Resume"), (0.0, "respawn"),
            display=f"Resume. YunqiZ respawns {RESP:.1f} seconds later: two seconds of unpaused game time after it was "
                    "destroyed."),
    still("B16", "walkthrough · the bug I found by playing",
          "This was a bug I found by playing. The tank used to respawn under pause, and after that fix, the message "
          "overlapped paused, as in this screenshot from my playtest. Both are fixed, and each has a test that failed "
          "before its fix: test report, sections three and five.",
          "screenshot", "My 17 Dec playtest screenshot: the respawn message drawn over PAUSED (before the run-3b fix).",
          "evidence/a10/human-check/07-pause-no-respawn-message-overlap.png (TEST-REPORT section 9, 17 Dec)",
          display="This was a bug I found by playing. The tank used to respawn under pause, and after that fix, the message "
                  "overlapped PAUSED, as in this screenshot from my playtest. Both are fixed, and each has a test that "
                  "failed before its fix: TEST-REPORT, sections 3 and 5."),
    capture("B17", "walkthrough · completion",
            "Then the last enemy. Victory shows the time, the best, and new best, and Play again has the keyboard focus.",
            "The last tank destroyed; VICTORY with Time, Best and NEW BEST!; focus box on Play again.",
            (0.0, "last kill"), (0.0, "VICTORY"),
            display="Then the last enemy. VICTORY shows the time, the best, and NEW BEST!, and Play again has the "
                    "keyboard focus."),
    capture("B18", "walkthrough · main menu, quit",
            f"I choose Main menu, which now shows this round's {spoken_time(RT)} seconds as the best. Then Quit.",
            "Down to Main menu, Enter; the start menu shows the new best; Down to Quit, Enter; the process ends.",
            (0.0, "Main menu"), (0.0, "Best shown"), (0.0, "Quit"),
            display=f"I choose Main menu, which now shows this round's {RT:.2f} seconds as the best. Then Quit."),
    capture("B19", "walkthrough · relaunch",
            "Then I start the game again, as a new process, with the same save folder. The menu still shows the best.",
            "A new Godot process, same film-appdata: the start menu shows the saved best.",
            (0.0, "new process"), (0.0, "Best shown"), takes=("relaunch",), game_audio=False),
    still("B20", "walkthrough · the save file",
          "Here is the save file, rendered as text: version one, and the best time in seconds. The version is read "
          "first, the whole file is checked before anything changes, and a newer file is never overwritten.",
          "file", "The real save.json from film-appdata after the round take, rendered as text with its path.",
          "film-appdata/Godot/app_userdata/walker-TANK/save.json, copied to evidence/save.json-after-round "
          "(bytes unchanged) right after the takes"),
    still("B21", "walkthrough · the exported build",
          "Last, the exported build, in my own screenshot, with my best from playing: forty-six point three two "
          "seconds. The Windows release build runs on my own machine, so it's export-ready there; it isn't tested on a "
          "second machine. Film two explains the export evidence.",
          "screenshot", "My screenshot of the exported release build's start menu: 'Best: 46.32 s'.",
          "evidence/a10/export/08-exported-menu-best.png (TEST-REPORT section 9, 17 Dec)",
          display="Last, the exported build, in my own screenshot, with my best from playing: 46.32 seconds. The "
                  "Windows release build runs on my own machine, so it's export-ready there; it isn't tested on a "
                  "second machine. Film two explains the export evidence."),

    # ------------------------------------------------------------------ close
    verdict("B22", "verdict · what this film shows",
            "So, the verdict. This film shows the game at " + R_SPOKEN + " doing all of this, with every scripted "
            "capture labelled. Scripted captures aren't playtests. Passing my checks shows the build reproduces, and "
            "its rules hold for the cases tested.",
            "Verdict", "What this film shows",
            [f"The game at {REV}: menu, round, AI, failure and recovery, VICTORY, saved best",
             "Every gameplay shot: scripted input, labelled — not a playtest",
             "My checks pass: the build reproduces; its rules hold for the cases tested"],
            display=f"So, the verdict. This film shows the game at {REV} doing all of this, with every scripted capture "
                    "labelled. Scripted captures aren't playtests. Passing my checks shows the build reproduces, and its "
                    "rules hold for the cases tested."),
    verdict("B23", "verdict · what it does not show",
            "It doesn't show that the game is fun, that the export runs on a machine I didn't use, or that a screen "
            "reader can use it. My seven real playtests, with screenshots, are in FRICTIONAL, and in test report "
            "section nine.",
            "Verdict", "What it does not show",
            ["Not shown: that the game is fun",
             "Not shown: the export on a machine I did not use",
             "Not shown: that a screen reader can use it",
             "My 7 real playtests, with screenshots: FRICTIONAL.md, TEST-REPORT section 9"],
            display="It doesn't show that the game is fun, that the export runs on a machine I didn't use, or that a "
                    "screen reader can use it. My seven real playtests, with screenshots, are in FRICTIONAL, and in "
                    "TEST-REPORT section 9."),
    base("B24", "your turn",
         "Your turn. Clone the repository, and run bash scripts slash run a ten checks. The last line should say: "
         "overall, clean. Then play from the start menu, and try to beat my best: forty-six point three two seconds.",
         "Your turn. Clone the repository, and run bash scripts/run-a10-checks.sh. The last line should say: OVERALL: "
         "CLEAN. Then play from the start menu, and try to beat my best: 46.32 seconds.",
         lane="bookend", proof_gate="SHOW",
         qc={"sparse_by_design": True, "sparse_reason": "Your Turn composer: the Claude UI card is the subject."},
         shot={"type": "REMOTION", "source": "own",
               "remotion": {"pattern": "ClaudeComposerAsk", "props": {
                   "command": "Clone github.com/Meteorzhang02/walker-TANK, import it once (bash scripts/import-game.sh), "
                              "run bash scripts/run-a10-checks.sh until its last line is OVERALL: CLEAN, then play from "
                              "the start menu and try to beat 46.32 s.",
                   "topic": "YOUR TURN · A10",
                   "segment": "Beat 46.32 s",
                   "greeting": "Your turn.",
                   "runningText": "",
                   "output": ["Check 1: the last line says OVERALL: CLEAN",
                              "Check 2: your VICTORY time is under 46.32 seconds"],
                   "folderLabel": "walker-TANK",
                   "modelLabel": "Claude Code", "effortLabel": "",
                   "largeText": True}}}),
    verdict("B25", "close · who did what",
            "Who did what. I set the requirements, made the decisions, played the game, and checked every result. "
            "Claude Code wrote the code, the tests, and this film. Claude chat drafted the prompts and documents. "
            "That's my film. Thanks for watching.",
            "Who did what", "Contributions",
            ["Me: the requirements, the decisions, the playing, checking every result",
             "Claude Code: the code, the tests, this film",
             "Claude chat: drafts of the prompts and documents"]),

    base("BOUT", "outro",
         "Walker Tank: What the Finished Game Does. Yoon-chee Jahng. Revision " + R_SPOKEN + ".",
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
    "slug": SLUG, "title": TITLE, "topic": "CSYE 7270 · A10 · FINAL PROJECT WALKTHROUGH", "skill": "godot-waikthrough",
    "style_preset": "claude",
    "builders": ["godot-waikthrough (walker mode)"],
    "channel": ME, "channel_title": ME, "folderLabel": ME, "greeting": "Hello", "persona": f"{ME} (CSYE 7270 student)",
    "presenter": ME, "credit": ME, "voice": "am_onyx", "voice_kokoro": "am_onyx", "engine": "kokoro",
    "clock": "narration", "palette": "claude", "register": "Teardown", "fps": 30, "aspect_ratio": "16:9",
    "width": 3840, "height": 2160, "caption_policy": "none", "captions": False,
    "bookend_exempt": ["outro"],
    "bookend_exempt_reason": "The outro is the film's own spoken title card with my name and the revision (BOUT, "
                             "Manim): ClaudeTitleOutro hardcodes another channel's handle, which the film prompt "
                             "forbids (no instructor name, persona, channel or credit line).",
    "audience": "CSYE 7270 reviewers; anyone who wants to run or play walker-TANK",
    "source_doc": "walker-TANK at 8780c5d: README.md (A10), GDD.md, TEST-REPORT.md, PERFORMANCE.md, CHANGE-BRIEF.md, "
                  "FRICTIONAL.md (A10), HANDOFF.md, evidence/a10/; the film's own captures",
    "game": {"name": "walker-TANK", "path": "D:/CSYE7270/assignment2/walker-TANK", "revision": REV,
             "engine": "Godot 4.7.2.stable.official.ed1daf0bf"},
    "playlist": "", "chapter_number": 0, "tags": ["walker-TANK", "Godot", "CSYE 7270", "walkthrough"],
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
        b["audio_file"] = f"mp3/beat-{b['beat_id']}.mp3"
        if b["shot"]["type"] == "REMOTION" and b.get("actual_duration_s"):
            b["shot"]["remotion"]["props"]["durationSeconds"] = b["actual_duration_s"]
    sp.write_text(json.dumps({"metadata": meta, "beats": BEATS}, ensure_ascii=False, indent=1), encoding="utf-8")
    words = sum(len(b["narration_text"].split()) for b in BEATS)
    print(len(BEATS), "beats;", words, "words; est", round(sum(b["estimated_duration_s"] for b in BEATS)), "s")


if __name__ == "__main__":
    main()
