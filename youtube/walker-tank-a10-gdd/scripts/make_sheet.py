"""Author beat_sheet.json for walker-tank-a10-gdd (CSYE 7270 A10, film 2: why walker-TANK is specified that way).

Builder: godot-gdd, walker modifier. B00 composer ask (illustrative reconstruction), B01 hesitant-writer summary,
the GDD defence (GDD.md with game evidence, the pitch ledger, the technique, the save rules, the export), then
Verdict (the five Supervisory Capacities) -> Your Turn -> contributions -> the outro card.
Order and content follow prompts/a10/film-2-gdd-prompt.md, beats 1-18.

Media: media/<beat>.mp4 for every body beat is built by scripts/make_media.py (document boards rendered with PIL from
the real files' text, my own screenshots, and windows of film 1's round/relaunch takes of revision 8780c5d). The
Remotion bookends (composer, hesitant writer, verdict pages) are rendered by the toolkit's remotion_scenes.py.
The toolkit's GodotDesignBoard prints another channel's handle in its corner, which the film prompt forbids, so the
boards are this film's own PIL renders with the same reading-view idea (exact excerpt left, labelled evidence right).

Identity (graded): the narrator speaks as Yunqi Zhang, first person; no instructor name, persona, channel or credit.
Names are spelled phonetically in narration_text for Kokoro; written spellings are in display_text.
Every claim comes from GDD.md, PITCH-LEDGER.md, CHANGE-BRIEF.md, TEST-REPORT.md, PERFORMANCE.md, FRICTIONAL.md (A10),
SOURCES.md (A10), README.md, evidence/a10/, or film 1's captures (FACTCHECK.md maps each one).
Run: python scripts/make_sheet.py
"""
import json
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
REPO = REEL.parents[1]
SLUG = "walker-tank-a10-gdd"
TITLE = "walker-TANK: Why It Is Specified That Way"
ME = "Yunqi Zhang"
REV = "8780c5d"
R_SPOKEN = "eight seven eight zero c five d"
YZ = "Yoon-chee Zee"          # YunqiZ, spoken
KEEP = ("audio_file", "actual_duration_s", "tts_duration_s", "audio_pad", "render_duration_s", "build", "game_audio",
        "cue_times", "words")

GDD_LINES = (REPO / "GDD.md").read_text(encoding="utf-8").splitlines()


def gdd(a, b=None):
    """Exact GDD.md lines a..b (1-based, inclusive)."""
    b = b or a
    return {"start_line": a, "end_line": b, "text": "\n".join(GDD_LINES[a - 1:b])}


def base(bid, act, narration, display=None, **extra):
    b = {"beat_id": bid, "act": act, "narration_text": narration, "voice": "am_onyx", "engine": "kokoro",
         "estimated_duration_s": round(len(narration.split()) / 2.6, 1)}
    if display:
        b["display_text"] = display
    b.update(extra)
    return b


BOARD_QC = {"full_bleed": False,
            "contrast_regions": [{"label": "board title", "box": [0.04, 0.02, 0.96, 0.12]}],
            "contrast_reason": "Document board on the cream stage: ink and white-on-dark labels, checked as regions. "
                               "Captures and screenshots inside the board are evidence; their own colours are not "
                               "film typography."}


def board(bid, act, narration, status, board_spec, display=None, excerpt=None, cues=None, honesty=None, game_audio=False):
    """A body beat rendered by make_media.py. status: proposed|implemented|observed|pending|comparison."""
    props = {}
    if excerpt:
        props["excerpt"] = excerpt["text"]
    b = base(bid, act, narration, display, lane="media", proof_gate="SHOW", kind="board", design_status=status,
             honesty=honesty or "document board rendered from the real files' text (labelled), not a screenshot",
             shot={"type": "VIDEO", "class": "SHOW", "source": "own render (scripts/make_media.py)",
                   "visual_intent": board_spec.get("intent", ""), "evidence_media": f"media/{bid}.mp4",
                   "board": board_spec, "remotion": {"props": props}},
             qc=dict(BOARD_QC), game_audio_wanted=game_audio)
    if excerpt:
        b["gdd_excerpt"] = {"start_line": excerpt["start_line"], "end_line": excerpt["end_line"]}
    if cues:
        b["cues"] = cues          # [[spoken word to find, highlight index], ...] resolved by scripts/cue_times.py
    return b


def verdict(bid, act, narration, title, heading, lines, display=None):
    return base(bid, act, narration, display, lane="bookend", proof_gate="SHOW",
                shot={"type": "REMOTION", "source": "own",
                      "remotion": {"pattern": "ClaudeVerdictArtifact", "props": {
                          "artifactTitle": title, "artifactHeading": heading, "artifactLines": lines,
                          "brandLabel": ME}}},
                qc={"sparse_by_design": True, "sparse_reason": "Verdict artifact page: the Claude UI card is the subject."})


CAP = "film 1 take 'round' · REAL CAPTURE · scripted input — not a playtest · revision 8780c5d"
CAP_RE = "film 1 take 'relaunch' · REAL CAPTURE · scripted input — not a playtest · revision 8780c5d"
HON_CAP = ("document board with an exact GDD excerpt, beside a window of film 1's real capture of revision 8780c5d "
           "(scripted input — not a playtest), labelled as in film 1; frames in order, never retimed; the last frame is "
           "held and labelled HELD LAST FRAME while the narration continues")

E = {  # one exact excerpt per beat, from GDD.md (status at a10)
    "B02": gdd(9, 14), "B03": gdd(131), "B04": gdd(53), "B05": gdd(113), "B06": gdd(86), "B07": gdd(132),
    "B08": gdd(149, 153), "B09": gdd(130), "B11": gdd(203), "B13": gdd(213), "B14": gdd(205), "B15": gdd(207),
    "B16": gdd(206), "B18": gdd(202),
}

BEATS = [
    # ------------------------------------------------------------------ opening (walker)
    base("B00", "opening · the ask",
         "Hello. I'm Yoon-chee Jahng, a C S Y E seventy-two seventy student. This is film two of my final project, "
         "Walker Tank: a single-player, top-down tank battle game for Windows, in Godot four point seven point two. "
         "The player's tank is " + YZ + ". The prompt on screen is an illustrative reconstruction. My real prompts "
         "are in the repository, under prompts.",
         "Hello. I'm Yunqi Zhang, a CSYE 7270 student. This is film two of my final project, walker-TANK: a "
         "single-player, top-down tank battle game for Windows, in Godot 4.7.2. The player's tank is YunqiZ. The "
         "prompt on screen is an illustrative reconstruction. My real prompts are in the repository, under prompts/.",
         lane="bookend", proof_gate="SHOW", lead_silence_s=0.6,
         honesty="illustrative reconstruction of the ask (labelled on screen); the real prompts are in prompts/a10",
         qc={"sparse_by_design": True, "sparse_reason": "Composer ask: the Claude UI card is the subject."},
         shot={"type": "REMOTION", "source": "own",
               "remotion": {"pattern": "ClaudeComposerAsk", "props": {
                   "command": "Please use Walker to convert my game design document about walker-TANK, a top-down "
                              "tank game in Godot 4.7.2 where YunqiZ fights three enemy tanks behind brick cover that "
                              "breaks, into a film that defends why the game is specified the way it is.",
                   "topic": "WALKER · CSYE 7270 A10",
                   "segment": "Why It Is Specified That Way",
                   "greeting": "Hello, Yunqi",
                   "runningText": "illustrative reconstruction · real prompts: prompts/a10/",
                   "folderLabel": "walker-TANK",
                   "modelLabel": "Claude Code",
                   "effortLabel": "",
                   "largeText": True}}}),

    base("B01", "opening · what was built, what is proposed",
         "Film one showed what Walker Tank does. This film defends why it is specified that way, at revision "
         + R_SPOKEN + ". One level is built. Most of my assignment four design is still proposed, and my design "
         "document says which is which.",
         f"Film one showed what walker-TANK does. This film defends why it is specified that way, at revision {REV}. "
         "One level is built. Most of my Assignment 4 design is still proposed, and my design document says which is "
         "which.",
         lane="bookend", proof_gate="SHOW",
         qc={"sparse_by_design": True, "sparse_reason": "Hesitant-writer summary: the correction is the motion."},
         shot={"type": "REMOTION", "source": "own",
               "remotion": {"pattern": "BrutalistHesitantWriter", "props": {
                   "text": "This film shows:\nwhat the game does",
                   "triggerWords": "what the game does",
                   "replacementWords": "why it is specified that way",
                   "banner": f"walker-TANK · GDD.md · revision {REV}",
                   "fontSize": 70, "charMs": 30, "hesitateBetween": 6, "hesitateWithin": 1, "mistakeRate": 1,
                   "jitter": 20, "seed": SLUG}}},
         motion_claim="The writer types film 1's subject and corrects it to film 2's (film prompt beat 1)."),

    # ------------------------------------------------------------------ the GDD with game evidence
    board("B02", "gdd · the four labels",
          "My design document gives every feature one of four labels. Tested: it's in the game, and an automated test "
          "checks it, with the test file named. Implemented: it's in the game, and I saw it, but no test checks it. "
          "Proposed: designed in assignment four, not built. And human decision pending. The count is thirty-six "
          "tested, twenty-two implemented, twenty-seven proposed, and zero pending. None is pending, because every "
          "open question was decided and recorded, and the things I chose not to fix are listed as known limitations.",
          "comparison",
          {"intent": "The four labels with their colours and counts; why 0 pending.", "kind": "labels",
           "title": "The four labels in GDD.md",
           "section": "GDD.md · the label table (lines 9–14)",
           "note": "Summary, GDD.md line 18 · 0 pending: open questions decided and recorded (pitch ledger, brief R2–R5); "
                   "what I chose not to fix is under Known limitations",
           "source": "RENDERED FILE · GDD.md (status at a10), repository root"},
          display="My design document gives every feature one of four labels. Tested: it's in the game, and an "
                  "automated test checks it, with the test file named. Implemented: it's in the game, and I saw it, but "
                  "no test checks it. Proposed: designed in Assignment 4, not built. And human decision pending. The "
                  "count is 36 tested, 22 implemented, 27 proposed, and 0 pending. None is pending, because every open "
                  "question was decided and recorded, and the things I chose not to fix are listed as Known limitations.",
          excerpt=E["B02"], cues=[["Tested", 0], ["Implemented", 1], ["Proposed", 2], ["pending", 3], ["count", 4],
                                  ["None", 5]]),

    board("B03", "gdd · tested: cover breaks after 4 hits",
          "First, tested. A pillar of my design is that cover is not permanent. A wall breaks after four hits, and "
          "then it stops blocking. The test that checks it is the R two wall test, which breaks walls with four "
          "shells. Here it is in play, in film one's capture.",
          "observed",
          {"intent": "Excerpt of the cover-break row beside film 1's capture of a wall breaking at hit 4.",
           "kind": "capture", "status": "tested", "title": "Tested: cover breaks after 4 hits",
           "section": "GDD.md · 7.2 Mechanics (line 131) · pillar 2, line 41",
           "evidence": ["tests/test_ai_r2_wall.gd", "tests/test_ai_r6_wall_loss.gd"],
           "segments": [{"take": "round", "start": 394, "end": 514, "label": "hits 1–4 on one wall; rubble at hit 4"}],
           "source": "GDD.md line 131 · test files at 8780c5d: tests/test_ai_r2_wall.gd, tests/test_ai_r6_wall_loss.gd"},
          display="First, tested. A pillar of my design is that cover is not permanent. A wall breaks after four hits, "
                  "and then it stops blocking. The test that checks it is the R2 wall test (test_ai_r2_wall.gd), which "
                  "breaks walls with four shells. Here it is in play, in film one's capture.",
          excerpt=E["B03"], honesty=HON_CAP, game_audio=True),

    board("B04", "gdd · tested: pause freezes the enemies",
          "Pause freezes the enemies. The pause test holds the game paused for three hundred ticks. Every enemy's "
          "state and position stays the same, no shell spawns, and the lose-sight timer doesn't run. In this capture, "
          + YZ + " is destroyed, and I pause at once. The field stays frozen until I resume.",
          "observed",
          {"intent": "Excerpt of the pause row beside the capture: destroyed, Esc, PAUSED, frozen field.",
           "kind": "capture", "status": "tested", "title": "Tested: pause freezes the enemies",
           "section": "GDD.md · 3 Game flow (line 53)",
           "evidence": ["tests/test_pause.gd · 33 checks at 30, 60, 144 fps"],
           "segments": [{"take": "round", "start": 1440, "end": 1669, "label": "destroyed, then Esc: PAUSED, until Resume"}],
           "source": "GDD.md line 53 · TEST-REPORT.md section 3 (test_pause.gd, 33 each at 30/60/144)"},
          display="Pause freezes the enemies. The pause test (test_pause.gd) holds the game paused for 300 ticks. Every "
                  "enemy's state and position stays the same, no shell spawns, and the lose-sight timer (LOSE_TIME) "
                  "doesn't run. In this capture, YunqiZ is destroyed, and I pause at once. The field stays frozen until "
                  "I resume.",
          excerpt=E["B04"], honesty=HON_CAP, game_audio=True),

    board("B05", "gdd · tested: the best time is saved",
          "The best time is saved between runs. The save store test runs fifty-seven checks: a round trip, a missing "
          "file, corrupt files, a newer version, and a folder it can't write. In this capture, a new process with the "
          "same save folder still shows the best time from the round before.",
          "observed",
          {"intent": "Excerpt of the best-time row beside the relaunch capture: Best: 50.35 s after a new process.",
           "kind": "capture", "status": "tested", "title": "Tested: the best time is saved",
           "section": "GDD.md · 7.1 Goals (line 113)",
           "evidence": ["tests/test_save_store.gd · 57 checks", "tests/test_save_isolation.gd · 5 checks"],
           "segments": [{"take": "relaunch", "start": 0, "end": 200, "label": "new process, same save folder: Best: 50.35 s"}],
           "source": "GDD.md line 113 · TEST-REPORT.md section 3 · film 1 relaunch take (film-appdata, never my real save)"},
          display="The best time is saved between runs. The save store test (test_save_store.gd) runs 57 checks: a round "
                  "trip, a missing file, corrupt files, a newer version, and a folder it can't write. In this capture, "
                  "a new process with the same save folder still shows the best time from the round before.",
          excerpt=E["B05"], honesty=HON_CAP.replace("take of revision", "relaunch take of revision")),

    board("B06", "gdd · tested: keyboard aim",
          "Keyboard aim, added in assignment ten. Q and E turn the turret at one hundred eighty degrees per second, and "
          "the last input wins. The keyboard aim test measures plus and minus one hundred eighty point zero zero zero "
          "degrees in one second, at thirty, sixty, and one hundred forty-four frames per second.",
          "observed",
          {"intent": "Excerpt of the keyboard-aim row beside the capture of E then Q turning the turret.",
           "kind": "capture", "status": "tested", "title": "Tested: keyboard aim (Q / E)",
           "section": "GDD.md · 5 Main characters (line 86)",
           "evidence": ["tests/test_keyboard_aim.gd · 11 checks at 30, 60, 144 fps"],
           "segments": [{"take": "round", "start": 340, "end": 400, "label": "E, then Q, turn the turret"}],
           "source": "GDD.md line 86 · TEST-REPORT.md section 3 (+180.000° / −180.000° in 1 s)"},
          display="Keyboard aim, added in Assignment 10. Q and E turn the turret at 180 degrees per second, and the last "
                  "input wins. The keyboard aim test (test_keyboard_aim.gd) measures +180.000 and −180.000 degrees in one "
                  "second, at 30, 60, and 144 frames per second.",
          excerpt=E["B06"], honesty=HON_CAP, game_audio=True),

    board("B07", "gdd · implemented, not tested",
          "Now, implemented but not tested, said plainly. The point eight second reload. The cracked stage of the "
          "cover, after two hits, which you see here. The rule that two hits within point three seconds count once. "
          "And camera shake. They're in the code and in play, but no test reads them, so my document doesn't call "
          "them tested.",
          "implemented",
          {"intent": "Excerpt of the cracked-cover row; four implemented items with their code lines; the capture "
                     "shows the crack at hit 2.",
           "kind": "capture_cards", "status": "implemented", "title": "Implemented, not tested",
           "section": "GDD.md · 7.2 Mechanics (line 132)",
           "cards": [["0.8 s reload", "scripts/tank.gd line 29: reload_time := 0.8"],
                     ["cracked cover stage, after 2 hits", "scripts/cover.gd line 5: HITS_TO_CRACK := 2"],
                     ["two hits within 0.3 s count once", "scripts/tank.gd line 253: invuln_left = 0.3"],
                     ["camera shake", "scripts/main.gd line 287: func shake()"]],
           "segments": [{"take": "round", "start": 404, "end": 470, "label": "hit 2: the wall cracks"}],
           "source": "GDD.md lines 125, 132, 135, 178 · TEST-REPORT.md section 11 (not tested) · code at 8780c5d"},
          display="Now, implemented but not tested, said plainly. The 0.8 second reload. The cracked stage of the cover, "
                  "after two hits, which you see here. The rule that two hits within 0.3 seconds count once. And camera "
                  "shake. They're in the code and in play, but no test reads them, so my document doesn't call them tested.",
          excerpt=E["B07"], cues=[["reload", 0], ["cracked", 1], ["rule", 2], ["camera", 3]], honesty=HON_CAP,
          game_audio=True),

    board("B08", "gdd · proposed",
          "Proposed means designed, and not built. The other four levels: Outskirts, Rail Yard, River Bridge, and "
          "Factory Ruins. The scout, the heavy Bulwark, and the boss, the Iron Warden. Pickups, lives, and stars, and "
          "the story of the river town, Grauwick. Most of my assignment four design is proposed. One level is built: "
          "Brick Quarter.",
          "proposed",
          {"intent": "Proposed diagram (not gameplay): the five-level route with level 2 built; enemies, pickups, lives, "
                     "stars and story proposed.", "kind": "proposed", "title": "Proposed: designed in A4, not built",
           "section": "GDD.md · 7.4 Levels and challenges (lines 149–153)",
           "source": "PROPOSED DIAGRAM, drawn from GDD.md sections 4, 5, 6, 7.1, 7.3, 7.4, 7.5 · not gameplay"},
          excerpt=E["B08"], cues=[["levels", 0], ["scout", 1], ["Pickups", 2], ["Most", 3]],
          honesty="proposed diagram (labelled), never presented as gameplay"),

    board("B09", "gdd · where the build differs from A4",
          "Where the build differs from my assignment four design. Cover: in A4, the AI moved when its cover cracked. "
          "The built AI moves when its wall breaks. The E key: A4 used it for a pickup. Now E aims the turret, so a "
          "pickup would need another key. And the save: A4 planned unlocked levels and stars. The save holds the best "
          "time.",
          "comparison",
          {"intent": "Three rows, A4 design → the build, with their GDD lines.", "kind": "diff",
           "title": "Where the build differs from my A4 design",
           "section": "GDD.md · 7.2 Mechanics (line 130)",
           "rows": [["Cover and the AI", "moves when its cover cracks", "moves when its wall breaks", "GDD line 203"],
                    ["The E key", "use a pickup", "turns the turret; a pickup key would need another binding", "GDD line 130"],
                    ["The save", "unlocked levels and stars (ConfigFile)", "the best round time, user://save.json", "GDD line 205"]],
           "source": "RENDERED FILE · GDD.md lines 130, 203, 205 (A4 text is design/gdd/walker-TANK_GDD.docx)"},
          display="Where the build differs from my Assignment 4 design. Cover: in A4, the AI moved when its cover "
                  "cracked. The built AI moves when its wall breaks. The E key: A4 used it for a pickup. Now E aims the "
                  "turret, so a pickup would need another key. And the save: A4 planned unlocked levels and stars. The "
                  "save holds the best time.",
          excerpt=E["B09"], cues=[["Cover", 0], ["key", 1], ["save", 2]]),

    # ------------------------------------------------------------------ the pitch ledger
    board("B10", "pitch ledger · five A8 promises",
          "Next, my pitch ledger: the five things my assignment eight pitch said would exist, what I predicted on "
          "December sixteenth, and what happened. One, title and win-lose screens: changed. There's no lose screen, "
          "because " + YZ + " respawns, which is a design decision. Two, one level: delivered. Three, the Windows "
          "export: changed. It runs on my machine only. There was no second machine. Four, a one-command test runner: "
          "delivered, and proved in a fresh clone. Five, a log of the editor versus the export: delivered.",
          "comparison",
          {"intent": "PITCH-LEDGER.md rendered: five rows, prediction and outcome.", "kind": "ledger",
           "title": "The pitch ledger: A8 promises against the build",
           "rows": [["1", "Title screen and win/lose screens", "change", "changed",
                     "no lose screen: YunqiZ respawns (a design decision)"],
                    ["2", "One level playable from start to end", "deliver", "delivered", "scenes/main.tscn, 3 enemy tanks"],
                    ["3", "Windows desktop export, run on a second machine", "change", "changed",
                     "my machine only; no second machine"],
                    ["4", "One-command test runner, TEST-REPORT a stranger can rerun", "deliver", "delivered",
                     "OVERALL: CLEAN in a fresh clone, 18 Dec"],
                    ["5", "A log of what changed between editor and export", "change or drop", "delivered",
                     "export/EDITOR-VS-EXPORT.md"]],
           "source": "RENDERED FILE · PITCH-LEDGER.md (predictions: CHANGE-BRIEF.md section 5, written 16 Dec)"},
          display="Next, my pitch ledger: the five things my Assignment 8 pitch said would exist, what I predicted on "
                  "December 16, and what happened. One, title and win/lose screens: changed. There's no lose screen, "
                  "because YunqiZ respawns, which is a design decision. Two, one level: delivered. Three, the Windows "
                  "export: changed. It runs on my machine only. There was no second machine. Four, a one-command test "
                  "runner: delivered, and proved in a fresh clone. Five, a log of the editor versus the export: delivered.",
          cues=[["One", 0], ["Two", 1], ["Three", 2], ["Four", 3], ["Five", 4]]),

    # ------------------------------------------------------------------ the technique as it now works
    board("B11", "technique · the A9 state machine in the game",
          "The technique from assignment nine now runs inside the finished game: a finite state machine with four "
          "states, patrol, chase, attack, and take cover, deciding on a point one second clock. F three shows it. This "
          "tank notices " + YZ + " and chases, attacks, loses sight and patrols, and when it's hurt, takes cover.",
          "observed",
          {"intent": "Excerpt of the Enemy AI row beside the F3 debug capture: PATROL → CHASE → ATTACK, PATROL, "
                     "TAKE_COVER.", "kind": "capture", "status": "tested",
           "title": "The A9 state machine, inside the finished game",
           "section": "GDD.md · 10 Technical description (line 203)",
           "evidence": ["12 A9 AI tests: tests/test_ai_r1_notice.gd … test_ai_r11_unstick.gd",
                        "scripts/ai/enemy_fsm.gd: DECISION_TICK := 0.1, LOSE_TIME := 2.0"],
           "segments": [{"take": "round", "start": 800, "end": 1200,
                         "label": "F3 debug view: CHASE 0:01, ATTACK 0:02, PATROL 0:04, TAKE_COVER 0:10"}],
           "source": "GDD.md line 203 · CHANGE-BRIEF.md section 1 · film 1 round take, frames 800–1200"},
          display="The technique from Assignment 9 now runs inside the finished game: a finite state machine with four "
                  "states, PATROL, CHASE, ATTACK, and TAKE_COVER, deciding on a 0.1 second clock. F3 shows it. This tank "
                  "notices YunqiZ and chases, attacks, loses sight and patrols, and when it's hurt, takes cover.",
          excerpt=E["B11"], honesty=HON_CAP, game_audio=True),

    board("B12", "technique · menus, pause and respawn around it",
          "Around it now: the start menu, where the enemies don't think yet. Pause, which freezes the machine, so the "
          "lose-sight timer doesn't run while paused. And the respawn fixes. After Resume, " + YZ + " comes back after "
          "two seconds of game time, not during the pause.",
          "observed",
          {"intent": "Two windows of the same take: Enter on the start menu; Resume, then the respawn.",
           "kind": "capture", "status": "tested", "title": "The machine meets the menus, pause and respawn",
           "section": "CHANGE-BRIEF.md section 1 · what \"finished\" means",
           "evidence": ["tests/test_menu.gd · tests/test_pause.gd", "tests/test_respawn_rules.gd · test_respawn_message.gd"],
           "segments": [{"take": "round", "start": 200, "end": 262, "label": "start menu: Enter starts the round"},
                        {"take": "round", "start": 1660, "end": 1762, "label": "Resume; YunqiZ respawns 1.6 s later"}],
           "source": "CHANGE-BRIEF.md section 1, R2, R3 · TEST-REPORT.md section 3 · film 1 round take"},
          display="Around it now: the start menu, where the enemies don't think yet. Pause, which freezes the machine, so "
                  "the lose-sight timer (LOSE_TIME) doesn't run while paused. And the respawn fixes. After Resume, YunqiZ "
                  "comes back after two seconds of game time, not during the pause.",
          honesty=HON_CAP + "; two windows of one take, cut, labelled 'take continues'", game_audio=True),

    board("B13", "technique · the respawn audit",
          "The respawn audit measured before and after. Before, " + YZ + " respawned on paused tick one hundred "
          "eighteen to one hundred twenty. After, never under pause, and back after exactly two point zero seconds of "
          "game time. The message over Victory showed on three hundred of three hundred ticks. After, on zero. Each "
          "regression test failed before its fix. Spawn camping and the sprite overlap were measured, and, by my "
          "decision, not fixed.",
          "comparison",
          {"intent": "TEST-REPORT section 5 rendered: before → after; failed first; two measured, not fixed.",
           "kind": "audit", "title": "The respawn audit: before and after",
           "section": "GDD.md · Known limitations (line 213)",
           "rows": [["Respawn while paused", "on paused tick 118–120", "never in 300 paused ticks; 2.000 s of game time"],
                    ["Message over VICTORY", "300 of 300 ticks", "0 of 300"],
                    ["Failed before its fix", "test_respawn_rules: 5 FAIL · test_respawn_message: 2 FAIL",
                     "28/28 and 14/14 at 30/60/144"],
                    ["Spawn camping · sprite overlap", "measured (4 of 5 seeds · 13–69 % of ticks)",
                     "NOT FIXED: my decision (brief R3)"]],
           "source": "RENDERED FILE · TEST-REPORT.md sections 3 and 5 · before logs: evidence/a10/audit/before/"},
          display="The respawn audit measured before and after. Before, YunqiZ respawned on paused tick 118 to 120. After, "
                  "never under pause, and back after exactly 2.0 seconds of game time. The message over VICTORY showed on "
                  "300 of 300 ticks. After, on zero. Each regression test failed before its fix. Spawn camping and the "
                  "sprite overlap were measured, and, by my decision, not fixed.",
          excerpt=E["B13"], cues=[["Before", 0], ["message", 1], ["Each", 2], ["Spawn", 3]]),

    # ------------------------------------------------------------------ the save rules
    board("B14", "save rules · CHANGE-BRIEF section 3",
          "The save rules came before any save code, in my change brief, section three. It saves the best round time, "
          "in user, save dot json. The load table: a missing file is a first run. A corrupt file: warn, and use "
          "defaults. A newer version: warn, and never write. A version one file with a bad field counts as corrupt. "
          "A valid file is loaded. The version is read first. The whole file is validated before anything changes. It "
          "writes a temp file, then renames it. And any failure warns, and the game keeps playing.",
          "comparison",
          {"intent": "CHANGE-BRIEF section 3's load table rendered, rows lit as spoken; the write rules.",
           "kind": "loadtable", "title": "The save rules, written before any save code",
           "section": "GDD.md · 10 Technical description (line 205)",
           "rows": [["File missing", "no warning; first run", "defaults", "yes"],
                    ["Corrupt (not JSON, no integer version)", "push_warning, game plays", "defaults",
                     "yes, after save.corrupt.json"],
                    ["version > 1 (newer)", "push_warning", "defaults", "none"],
                    ["version 1, a field wrong", "treated as corrupt", "defaults", "as corrupt"],
                    ["version 1, every field valid", "loaded", "from the file", "yes"]],
           "rules": ["version read before any other field", "whole file validated before any live state changes",
                     "write save.json.tmp, then rename over save.json", "any failure: push_warning, keep playing"],
           "source": "RENDERED FILE · CHANGE-BRIEF.md section 3 (lines 33–64), written 16 Dec before any save code"},
          display="The save rules came before any save code, in my change brief, section 3. It saves the best round time, "
                  "in user://save.json. The load table: a missing file is a first run. A corrupt file: warn, and use "
                  "defaults. A newer version: warn, and never write. A version 1 file with a bad field counts as corrupt. "
                  "A valid file is loaded. The version is read first. The whole file is validated before anything "
                  "changes. It writes a temp file, then renames it. And any failure warns, and the game keeps playing.",
          excerpt=E["B14"], cues=[["missing", 0], ["corrupt", 1], ["newer", 2], ["bad", 3], ["valid", 4],
                                  ["version", 5], ["whole", 6], ["temp", 7], ["failure", 8]]),

    board("B15", "save rules · test isolation",
          "Tests must never touch my real save. The scratch wrapper, with scratch, moves the user folder. On Windows I "
          "verified it: these are the two paths. Then I ran the isolation test against my real folder, and the check "
          "script said: real save folder unchanged.",
          "observed",
          {"intent": "appdata-backstop.txt rendered (the two paths); the check-real-save result from TEST-REPORT.",
           "kind": "isolation", "title": "Test isolation: never my real save",
           "section": "GDD.md · 10 Technical description (line 207)",
           "source": "RENDERED FILES · evidence/a10/appdata-backstop.txt · TEST-REPORT.md section 4 · "
                     "scripts/with-scratch.sh, scripts/check-real-save.sh"},
          display="Tests must never touch my real save. The scratch wrapper, with-scratch.sh, moves the user folder. On "
                  "Windows I verified it: these are the two paths. Then I ran the isolation test against my real folder, "
                  "and the check script said: REAL SAVE FOLDER UNCHANGED.",
          excerpt=E["B15"], cues=[["wrapper", 0], ["paths", 1], ["isolation", 2]]),

    # ------------------------------------------------------------------ the export
    board("B16", "export · without templates",
          "The export, step one: without templates. Export pack exited zero. Export release exited one, naming the "
          "missing templates, as in my editor screenshot and the log. Reading the first pack listing, I found eight "
          "development scenes shipped. I excluded them: one hundred forty-seven files became one hundred twenty-one, "
          "with five scenes.",
          "implemented",
          {"intent": "My editor screenshot (no templates) beside the logs' exit lines and the two pack listings.",
           "kind": "export1", "status": "implemented", "title": "Export, step 1: without templates",
           "section": "GDD.md · 10 Technical description (line 206)",
           "source": "evidence/a10/export/01-preset-no-templates.png (my screenshot, 17 Dec) · 02-export-pack.log · "
                     "04-export-release-no-templates.log · 03a/03b pack listings"},
          display="The export, step one: without templates. --export-pack exited 0. --export-release exited 1, naming the "
                  "missing templates, as in my editor screenshot and the log. Reading the first pack listing, I found "
                  "eight development scenes shipped. I excluded them: 147 files became 121, with five scenes.",
          excerpt=E["B16"], cues=[["pack", 0], ["release", 1], ["listing", 2], ["excluded", 3]],
          honesty="my own screenshot (labelled with its date) and rendered log/listing text (labelled RENDERED FILE)"),

    board("B17", "export · with the Windows templates",
          "Step two: with the Windows templates. The release export exited zero, and these are the SHA-256 hashes of "
          "the dot E X E and the dot P C K. I played the build. There was no debug in the title, every layer worked, and it wrote "
          "a new best, forty-six point three two seconds, recorded in my editor versus export log. My claim: "
          "export-ready on my machine only.",
          "implemented",
          {"intent": "07-build-sha256.txt rendered; my screenshot of the exported build's menu (Best: 46.32 s); "
                     "the claim.", "kind": "export2", "status": "implemented",
           "title": "Export, step 2: with the Windows templates",
           "source": "evidence/a10/export/06-export-release.log · 07-build-sha256.txt · 08-exported-menu-best.png "
                     "(my screenshot, 17 Dec) · EDITOR-VS-EXPORT.md"},
          display="Step two: with the Windows templates. The release export exited 0, and these are the SHA-256 hashes of "
                  "the .exe and the .pck. I played the build. There was no (DEBUG) in the title, every layer worked, and "
                  "it wrote a new best, 46.32 seconds, recorded in my editor-vs-export log. My claim: export-ready on my "
                  "machine only.",
          cues=[["hashes", 0], ["played", 1], ["claim", 2]],
          honesty="rendered hash file (labelled RENDERED FILE) and my own screenshot (labelled with its date)"),

    board("B18", "export · the price",
          "The price, in one line. The AI costs zero point zero one six one to zero point zero one six five "
          "milliseconds per enemy per tick, against a budget of zero point zero five. An assignment nine control run "
          "on the same day showed that most of the change since assignment nine was the machine.",
          "observed",
          {"intent": "PERFORMANCE.md's AI table rendered: A9 9 Dec, A9 today, A10 today; budget 0.05 ms.",
           "kind": "price", "title": "The price: AI cost per enemy per tick",
           "section": "GDD.md · 10 Technical description (line 202)",
           "rows": [["A9 code, 9 Dec", "0.0143, 0.0145, 0.0143"], ["A9 code, 17 Dec (control)", "0.0156, 0.0156, 0.0155"],
                    ["A10 code, 17 Dec", "0.0161, 0.0165, 0.0165"]],
           "source": "RENDERED FILE · PERFORMANCE.md (worst case, (b − a) / 12; 3 fresh-process runs each) · "
                     "evidence/a10/perf/"},
          display="The price, in one line. The AI costs 0.0161 to 0.0165 milliseconds per enemy per tick, against a budget "
                  "of 0.05. An Assignment 9 control run on the same day showed that most of the change since Assignment 9 "
                  "was the machine.",
          excerpt=E["B18"]),

    # ------------------------------------------------------------------ close: verdict, the five capacities
    verdict("B19", "verdict · PA, plausibility auditing",
            "So, the verdict, in the five supervisory capacities, one moment each, with its commits on screen. "
            "Plausibility auditing. The pause test passed thirty-three of thirty-three, yet when I played, " + YZ +
            " respawned while the game was paused.",
            "Verdict · the five Supervisory Capacities", "PA · Plausibility Auditing",
            ["test_pause.gd passed 33/33 (bf5d186)",
             "I played: YunqiZ respawned while paused (f771145)",
             "the audit measured it; the fix and its test followed (4d57de2)"],
            display="So, the verdict, in the five Supervisory Capacities, one moment each, with its commits on screen. "
                    "Plausibility auditing. The pause test passed 33 of 33, yet when I played, YunqiZ respawned while the "
                    "game was paused."),
    verdict("B20", "verdict · PF, problem formulation",
            "Problem formulation. I wrote the save rules and the load table before any save code. And I added one test "
            "to run one's plan: a version two file with a bad field must come back as newer, untouched. That's the "
            "only case that proves the version is read first.",
            "Verdict · the five Supervisory Capacities", "PF · Problem Formulation",
            ["save rules and the load table, before any save code (3b4833b)",
             "added to run 1's plan: version 2 with a bad field → NEWER, byte-identical (1d29490)"],
            display="Problem formulation. I wrote the save rules and the load table before any save code. And I added one "
                    "test to run 1's plan: a version 2 file with a bad field must come back as NEWER, untouched. That's the "
                    "only case that proves the version is read first."),
    verdict("B21", "verdict · TO, tool orchestration",
            "Tool orchestration. Persistence, then menus, keyboard, respawn, and export. Headless runs, with one batch "
            "command, the scratch wrapper, and stop conditions. A stop condition caught my own design: turret aim on "
            "the arrow keys, which already move the tank.",
            "Verdict · the five Supervisory Capacities", "TO · Tool Orchestration",
            ["persistence → menus → keyboard → respawn → export",
             "headless runs: one batch command, the scratch wrapper, stop conditions (3ad7d7a)",
             "the stop that caught my arrow-key design (8c4b097)"]),
    verdict("B22", "verdict · IJ, interpretive judgment",
            "Interpretive judgment. Spawn camping is acceptable. One hundred eighty degrees per second is the right "
            "turret speed. And there's no lose screen. No check could decide these, so I did.",
            "Verdict · the five Supervisory Capacities", "IJ · Interpretive Judgment",
            ["spawn camping judged acceptable (4d57de2)",
             "180°/s turret speed judged right (490370e)",
             "no lose screen: endless respawn is the design (2824fd7)"],
            display="Interpretive judgment. Spawn camping is acceptable. 180 degrees per second is the right turret speed. "
                    "And there's no lose screen. No check could decide these, so I did."),
    verdict("B23", "verdict · EI, executive integration",
            "Executive integration. One round in the release build ran through every layer the game uses: assignment "
            "two's sprites and sound, five's hit flash, six's particles, seven's animation, nine's AI, and ten's menus "
            "and save. Reading the pack listing, I decided which coursework scenes ship. The assignment three asset "
            "room and the assignment five brick materials live only in 3D development scenes, so they don't. To be "
            "plain: the brick materials are not in the 2D game. I first wrote that they were, and I corrected it after "
            "film one's fact check.",
            "Verdict · the five Supervisory Capacities", "EI · Executive Integration",
            ["one release-build round: A2 sprites, sound · A5 hit flash · A6 particles · A7 animation · A9 AI · "
             "A10 menus, save (d605695)",
             "from the pack listing I chose what ships: the A3 asset room and A5 brick materials (3D development "
             "scenes only) do not (67162a9)",
             "the A5 brick materials are NOT in the 2D game: I first wrote they were; corrected after film 1's fact check"],
            display="Executive integration. One round in the release build ran through every layer the game uses: "
                    "Assignment 2's sprites and sound, 5's hit flash, 6's particles, 7's animation, 9's AI, and 10's menus "
                    "and save. Reading the pack listing, I decided which coursework scenes ship. The Assignment 3 asset "
                    "room and the Assignment 5 brick materials live only in 3D development scenes, so they don't. To be "
                    "plain: the brick materials are not in the 2D game. I first wrote that they were, and I corrected it "
                    "after film one's fact check."),
    verdict("B24", "verdict · what the evidence does not show",
            "And what this evidence does not show: that the game is fun, that the export runs on another machine, or "
            "that a screen reader can use it.",
            "Verdict", "What the evidence does not show",
            ["Not shown: that the game is fun",
             "Not shown: that the export runs on another machine",
             "Not shown: that a screen reader can use it"]),
    base("B25", "your turn",
         "Your turn. Open G D D dot M D, and pick one row labelled implemented. Then write the test that would make "
         "it tested.",
         "Your turn. Open GDD.md, and pick one row labelled implemented. Then write the test that would make it tested.",
         lane="bookend", proof_gate="SHOW",
         qc={"sparse_by_design": True, "sparse_reason": "Your Turn composer: the Claude UI card is the subject."},
         shot={"type": "REMOTION", "source": "own",
               "remotion": {"pattern": "ClaudeComposerAsk", "props": {
                   "command": "Open GDD.md in walker-TANK and pick one row labelled implemented (for example the 0.8 s "
                              "reload or the 0.3 s double-hit rule). Write the headless test that would make it tested, "
                              "and make it fail first on a broken copy.",
                   "topic": "YOUR TURN · A10",
                   "segment": "implemented → tested",
                   "greeting": "Your turn.",
                   "runningText": "",
                   "output": ["Pick: one row labelled implemented in GDD.md",
                              "Write: the test that would make it tested"],
                   "folderLabel": "walker-TANK",
                   "modelLabel": "Claude Code", "effortLabel": "",
                   "largeText": True}}}),
    verdict("B26", "close · contributions",
            "Who did what. The stage I reached is export. Claude Code wrote the code, the tests, and both films. Claude "
            "chat drafted the brief revisions, the prompts, and the documents. I made the decisions, played the game, "
            "and checked and accepted every result. The disclosure is in SOURCES. Thanks for watching.",
            "Who did what", "Contributions · stage reached: Export",
            ["Claude Code: the code, the tests, both films",
             "Claude chat: drafts of the brief revisions, prompts and documents",
             "Me: the decisions, the playing, checking and accepting every result",
             "Disclosure: SOURCES.md, A10 labor-separation disclosure"]),

    base("BOUT", "outro",
         "Walker Tank: Why It Is Specified That Way. Yoon-chee Jahng. Revision " + R_SPOKEN + ".",
         f"{TITLE}. {ME}. Revision {REV}.",
         lane="manim", proof_gate="SHOW", kind="outro_voice", tail_silence_s=1.0,
         qc={"sparse_by_design": True, "sparse_reason": "Title card: title, name and revision on a cream stage."},
         shot={"type": "GRAPHIC", "source": "own", "visual_intent": "Title, my name, the revision shown; spoken, no music.",
               "manim": {"class": "BOUT_Title"},
               "remotion": {"props": {"title": TITLE, "handle": ME, "subline": ""}}},
         role_note="Own outro: ClaudeTitleOutro hardcodes another channel's handle, which the film prompt forbids. "
                   "Spoken, never scored: title, my name, the revision; 1.0 s silent tail."),
]

for b in BEATS:   # body beats need design_status (godot-gdd checker); the close beats are not BODY
    if b["beat_id"] in {f"B{i:02d}" for i in range(2, 19)}:
        b["beat_title"] = b["act"]
        b["act"] = "BODY"

meta = {
    "slug": SLUG, "title": TITLE, "topic": "CSYE 7270 · A10 · FINAL PROJECT · THE GDD DEFENCE", "skill": "godot-gdd",
    "style_preset": "claude",
    "builders": ["godot-gdd (walker modifier)"],
    "channel": ME, "channel_title": ME, "folderLabel": ME, "greeting": "Hello", "persona": f"{ME} (CSYE 7270 student)",
    "presenter": ME, "credit": ME, "voice": "am_onyx", "voice_kokoro": "am_onyx", "engine": "kokoro",
    "clock": "narration", "palette": "claude", "register": "Teardown", "fps": 30, "aspect_ratio": "16:9",
    "width": 3840, "height": 2160, "caption_policy": "none", "captions": False,
    "bookend_exempt": ["outro"],
    "bookend_exempt_reason": "The outro is the film's own spoken title card with my name and the revision (BOUT, "
                             "Manim): ClaudeTitleOutro hardcodes another channel's handle, which the film prompt "
                             "forbids (no instructor name, persona, channel or credit line).",
    "audience": "CSYE 7270 reviewers; anyone who wants to know why walker-TANK is specified the way it is",
    "source_doc": "walker-TANK GDD.md (at f4ac869; the game source shown is 8780c5d), PITCH-LEDGER.md, CHANGE-BRIEF.md "
                  "(section 3, R1-R6), TEST-REPORT.md, PERFORMANCE.md, FRICTIONAL.md (A10), SOURCES.md (A10), README.md, "
                  "evidence/a10/; film 1's captures of 8780c5d",
    "game": {"name": "walker-TANK", "path": "D:/CSYE7270/assignment2/walker-TANK", "revision": REV,
             "engine": "Godot 4.7.2.stable.official.ed1daf0bf"},
    "playlist": "", "chapter_number": 0, "tags": ["walker-TANK", "Godot", "CSYE 7270", "GDD"],
}


def main():
    sp = REEL / "beat_sheet.json"
    old = {}
    if sp.exists():
        for b in json.loads(sp.read_text(encoding="utf-8"))["beats"]:
            old[b["beat_id"]] = b
    for b in BEATS:
        b.pop("section_label", None)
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
