"""Write gdd-evidence.json and GDD-COVERAGE.md for walker-tank-a10-gdd (godot-gdd evidence ledger, schema 1).

Sections: every top-level "## " heading of GDD.md, with the beats whose narration explains it, or a reasoned exclusion.
Excerpts: one exact line range per excerpt beat (beat_sheet gdd_excerpt), text read from GDD.md now.
Evidence: every file in evidence/ (copies of the repo's records at f4ac869, code/tests at 8780c5d, film 1 records),
hashed, with how it was obtained and what it supports.
Run: python scripts/make_ledger.py
"""
import hashlib, json
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
REPO = REEL.parents[1]
GDD = REPO / "GDD.md"


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


SECTIONS = {
    "1. Name of the game": (["B00"], "name, genre, platform, engine, single player, the player tank YunqiZ"),
    "2. Concept and pillars": (["B03"], "pillar 'cover is not permanent' (tested), shown with the wall breaking"),
    "3. Game flow": (["B04", "B05", "B12"], "pause (tested), title screen best time (tested), start menu and respawn"),
    "4. Game elements and assets": (["B08"], "proposed enemies, pickups, lives; the one built level"),
    "5. Main characters": (["B06"], "YunqiZ's independent turret, keyboard aim Q / E at 180°/s (tested)"),
    "6. Story": (["B08"], "the Grauwick story and five-stage route: proposed"),
    "7. Gameplay": (["B03", "B07", "B08", "B09"], "mechanics tested vs implemented, proposed levels and abilities, "
                    "the E key change"),
    "8. Graphics and styling": (["B07", "B23"], "camera shake (implemented); the A5 brick materials are not in the 2D game"),
    "10. Technical description": (["B11", "B14", "B15", "B16", "B17", "B18"],
                                  "the AI, save data, testing, export, platform and price"),
    "Known limitations (decided, not pending)": (["B02", "B13"], "why 0 pending; spawn camping and sprite overlap "
                                                 "measured and not fixed by my decision"),
}
EXCLUDE = {
    "9. Music and sound effects": "Not given its own beat: the film prompt fixes the beat list (beats 1-18) and its "
                                  "implemented-not-tested beat names four items, none of them sound. Film 1 showed the "
                                  "sound in play. The section's rows stay as GDD.md labels them (each sound once per "
                                  "event and the five SFX tested by test_sound_triggers.gd; music loop, music pause, "
                                  "death cut and M / N mute implemented; menu track and boss music proposed).",
}

METHOD = {
    "f4ac869__": ("copied byte-for-byte from the repository working tree at HEAD f4ac869 (documents only changed since "
                  "8780c5d)", None),
    "8780c5d__": ("git show 8780c5d:<path> (the game-source revision shown)", None),
    "film1__": ("copied from ../walker-tank-a10-walkthrough/ (film 1, same revision 8780c5d)", None),
}
SUPPORTS = {
    "f4ac869__GDD.md": "the four labels, the counts 36/22/27/0, every excerpt, A4-vs-build differences, known limitations",
    "f4ac869__PITCH-LEDGER.md": "B10: the five A8 items, 16 Dec predictions and outcomes",
    "f4ac869__CHANGE-BRIEF.md": "B12, B14: what 'finished' means for the FSM; save rules and the load table; R1-R6",
    "f4ac869__TEST-REPORT.md": "B03-B07, B13, B15: test counts, failed-first results, audit before/after, isolation, "
                               "not-tested list",
    "f4ac869__PERFORMANCE.md": "B18: AI cost 0.0161-0.0165 ms, budget 0.05, the A9 control run",
    "f4ac869__FRICTIONAL.md": "B19-B23: the five Supervisory Capacities and their commits; the A5 correction",
    "f4ac869__SOURCES.md": "B26: stage reached Export; the labor-separation disclosure",
    "appdata-backstop.txt": "B15: user:// with and without with-scratch.sh (evidence/a10/appdata-backstop.txt)",
    "07-build-sha256.txt": "B17: SHA-256 of walker-TANK.exe and .pck, source 67162a9",
    "EDITOR-VS-EXPORT.md": "B17, B23: the build played by me; brick materials corrected 19 Dec",
    "04-export-release-no-templates.log": "B16: export-release exit=1 naming the two missing templates",
    "06-export-release.log": "B17: export-release exit=0",
    "02-export-pack.log": "B16: export-pack exit=0",
    "03a-pack-listing-first.txt": "B16: first pack, 147 files, 13 scenes",
    "03b-pack-listing-final.txt": "B16: final pack, 121 files, 5 scenes",
    "01-preset-no-templates.png": "B16: my editor screenshot, no export templates (17 Dec)",
    "08-exported-menu-best.png": "B17: my screenshot of the exported build, Best: 46.32 s (17 Dec)",
    "8780c5d__tests_test_ai_r2_wall.gd": "B03: the test named for cover breaking after 4 hits",
    "8780c5d__tests_test_pause.gd": "B04: the pause test",
    "8780c5d__tests_test_save_store.gd": "B05: the save store test",
    "8780c5d__tests_test_keyboard_aim.gd": "B06: the keyboard aim test",
    "8780c5d__tests_test_respawn_rules.gd": "B12, B13: respawn rules test",
    "8780c5d__tests_test_respawn_message.gd": "B12, B13: respawn message test",
    "8780c5d__scripts_cover.gd": "B07: HITS_TO_CRACK := 2 (line 5), HITS_TO_BREAK := 4",
    "8780c5d__scripts_tank.gd": "B07: reload_time := 0.8 (line 29), invuln_left = 0.3 (line 253)",
    "8780c5d__scripts_main.gd": "B07: func shake() (line 287); music_set_paused",
    "8780c5d__scripts_ai_enemy_fsm.gd": "B11: DECISION_TICK := 0.1, LOSE_TIME := 2.0, four states",
    "film1__CAPTURE.md": "B03-B07, B11, B12: how film 1's takes of 8780c5d were made (scripted input, film-appdata)",
    "film1__round-inputs.jsonl": "B03-B07, B11, B12: event frames of the round take (wall hits, Q/E, F3, states, "
                                 "pause, respawn)",
    "film1__relaunch-inputs.jsonl": "B05: the relaunch take, Best: 50.35 s after a new process",
}


def main():
    sheet = json.loads((REEL / "beat_sheet.json").read_text(encoding="utf-8"))
    lines = GDD.read_text(encoding="utf-8").splitlines()
    heads = [l[3:].strip() for l in lines if l.startswith("## ")]
    secs = []
    for h in heads:
        if h in SECTIONS:
            secs.append({"heading": h, "beat_ids": SECTIONS[h][0], "how": SECTIONS[h][1]})
        else:
            secs.append({"heading": h, "exclusion": EXCLUDE[h]})
    exc = []
    for b in sheet["beats"]:
        g = b.get("gdd_excerpt")
        if g:
            exc.append({"beat_id": b["beat_id"], "start_line": g["start_line"], "end_line": g["end_line"],
                        "text": "\n".join(lines[g["start_line"] - 1:g["end_line"]])})
    ev = []
    for p in sorted((REEL / "evidence").iterdir()):
        name = p.name
        m = next((v[0] for k, v in METHOD.items() if name.startswith(k)), "copied byte-for-byte from "
                 "evidence/a10/ in the repository (export/ or the folder root)")
        ev.append({"path": f"evidence/{name}", "sha256": sha(p), "method": m, "supports": SUPPORTS[name]})
    led = {"schema_version": 1,
           "document": {"path": "GDD.md (repository root)", "sha256": sha(GDD), "repo_head": "f4ac869",
                        "game_source_shown": "8780c5d",
                        "note": "GDD.md changed after 8780c5d only by the 19 Dec A5 correction (3f1175e); quoted at HEAD"},
           "sections": secs, "excerpts": exc, "evidence": ev}
    (REEL / "gdd-evidence.json").write_text(json.dumps(led, ensure_ascii=False, indent=1), encoding="utf-8")
    md = ["# GDD-COVERAGE — walker-tank-a10-gdd", "",
          f"GDD.md SHA-256 `{sha(GDD)}` (repository HEAD f4ac869; game source shown 8780c5d). Generated by "
          "`scripts/make_ledger.py`; checked by `./art godot-gdd --check`.", "",
          "| GDD section | Beats | What the narration explains / exclusion |", "|---|---|---|"]
    for s in secs:
        md.append(f"| {s['heading']} | {', '.join(s.get('beat_ids', [])) or '—'} | {s.get('how') or 'EXCLUDED: ' + s['exclusion']} |")
    md += ["", "## Exact excerpts", "", "| Beat | GDD.md lines |", "|---|---|"]
    for e in exc:
        md.append(f"| {e['beat_id']} | {e['start_line']}–{e['end_line']} |")
    md += ["", "## Design status per body beat", "", "| Beat | design_status | board label(s) |", "|---|---|---|"]
    for b in sheet["beats"]:
        if b.get("act") == "BODY":
            spec = b["shot"]["board"]
            lab = spec.get("status") or {"labels": "all four labels, each with its colour and word",
                                         "proposed": "PROPOSED · NOT BUILT", "diff": "A4 DESIGN vs THE BUILD"}.get(
                spec["kind"], "neutral chip: " + spec["kind"])
            md.append(f"| {b['beat_id']} | {b['design_status']} | {lab} |")
    (REEL / "GDD-COVERAGE.md").write_text("\n".join(md) + "\n", encoding="utf-8")
    print(len(secs), "sections;", len(exc), "excerpts;", len(ev), "evidence files")


if __name__ == "__main__":
    main()
