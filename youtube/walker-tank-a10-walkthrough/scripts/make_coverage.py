"""Write coverage.json + capture/source-manifest.txt for walker-tank-a10-walkthrough (godot-waikthrough contract).

build_id = SHA-256 of capture/source-manifest.txt: sorted "sha256  path" lines of every file in `git archive 8780c5d`
(read from the scratch copy _scratch/src-8780c5d, file list from `git ls-tree -r --name-only 8780c5d`).
Times are seconds into each take (frame / 30), read from the take's event log (scripts/facts.py).
Features the film prompt does not ask for and the film does not show are listed under
implemented_not_shown_in_this_film (not under features), so this film never claims a complete walkthrough.
Run: python scripts/make_coverage.py
"""
import hashlib, json, subprocess, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from facts import facts  # noqa: E402

REEL = Path(__file__).resolve().parents[1]
REPO = REEL.parents[1]
SRC = REEL / "_scratch/src-8780c5d"
FPS = 30


def sha(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""):
            h.update(b)
    return h.hexdigest()


def t(frame):
    return round(frame / FPS, 3)


def main():
    names = subprocess.run(["git", "-C", str(REPO), "ls-tree", "-r", "--name-only", "8780c5d"], capture_output=True,
                           text=True, check=True).stdout.splitlines()
    lines = sorted(f"{sha(SRC / n)}  {n}" for n in names)
    man = REEL / "capture/source-manifest.txt"
    man.write_text("\n".join(lines) + "\n", encoding="utf-8")
    build = sha(man)
    caps = {}
    for k in ("round", "relaunch"):
        caps[k] = {"path": f"capture/{k}.avi", "sha256": sha(REEL / f"capture/{k}.avi"), "build_id": build,
                   "method": "scripted-input", "input_log": f"capture/{k}-inputs.jsonl"}
    F = facts()
    clips = json.loads((REEL / "clips.json").read_text(encoding="utf-8"))

    def ev(cap, beat, a, b, c, obs, riff):
        return {"capture": cap, "beat_id": beat, "start_s": t(a), "action_s": t(b), "end_s": t(c), "observation": obs,
                "riff": riff}

    w = lambda bid: (clips[bid]["start_frame"], clips[bid]["start_frame"] + clips[bid]["frames"] - clips[bid]["held_frames"])
    k1 = F["kills"][0]["frame"]
    hit = F["player_hits"][0]["frame"]
    feats = [
        {"id": "start-menu-best-none-yet", "status": "implemented", "evidence": [ev("round", "B02", 0, 1, F["tap_down1"]["frame"],
            "From launch with an empty film-appdata the start menu reads 'Best: none yet', focus on Start.",
            "The menu only loads the save; with no file it shows none yet.")]},
        {"id": "menu-keyboard-focus", "status": "implemented", "evidence": [ev("round", "B02", F["tap_down1"]["frame"] - 5,
            F["tap_down1"]["frame"], F["tap_enter1"]["frame"] + 2,
            "Down moves the focus box to Quit, Up back to Start, Enter starts the round (main.tscn loads).",
            "Default ui_up / ui_down / ui_accept on focusable buttons; no mouse needed.")]},
        {"id": "wasd-drive-mouse-aim", "status": "implemented", "evidence": [ev("round", "B03", F["round_start"], F["round_start"] + 20,
            F["qe_start"]["frame"], "YunqiZ drives right, up, down, right with W A S D; the turret sweeps after the mouse.",
            "Hull faces the movement, turret faces the aim: two separate inputs.")]},
        {"id": "keyboard-aim-q-e", "status": "implemented", "evidence": [ev("round", "B03", F["qe_start"]["frame"] - 3,
            F["qe_start"]["frame"] + 1, F["qe_end"]["frame"] + 3,
            f"E turns the turret {abs(F['qe_mid']['aim'] - F['qe_start']['aim']) * 57.2958:.0f} degrees, then Q turns it back; aim_by_keys true.",
            "180 degrees per second from the physics delta; last input wins between keys and mouse.")]},
        {"id": "fire-and-brick-cover-stages", "status": "implemented", "evidence": [ev("round", "B04", F["wall_pick"]["frame"],
            F["wall_crack"]["frame"], F["wall_break"]["frame"] + 15,
            "Four Space shots at the wall at (620, 610): cracked at hit 2, rubble at hit 4.",
            "Stage from the hit count; broken cover disables its collision shape.")]},
        {"id": "enemy-destroyed-counter", "status": "implemented", "evidence": [ev("round", "B05", k1 - 60, k1, k1 + 20,
            "The first enemy takes three hits and is destroyed; 'Enemy tanks left: 2'.",
            "Enemies have 75 health and shells do 25.")]},
        {"id": "a5-hit-flash", "status": "implemented", "evidence": [ev("round", "B07", hit - 15, hit, hit + 20,
            "YunqiZ is hit; hull and turret flash red and fade.", "The A5 shader on YunqiZ only, driven by the damaged signal.")]},
        {"id": "a6-cover-hit-burst", "status": "implemented", "evidence": [ev("round", "B08", F["wall_first_hit"]["frame"] - 5,
            F["wall_first_hit"]["frame"], F["wall_break"]["frame"] + 10,
            "A burst at the shell's contact point on every wall hit.", "A new burst instance per hit, never reused.")]},
        {"id": "debug-view-f3", "status": "implemented", "evidence": [ev("round", "B10", F["f3_on"]["frame"] - 5,
            F["f3_on"]["frame"] + 2, F["f3_on"]["frame"] + 60,
            "F3 (the game's debug_ai action): state names, sight and attack circles, lines to YunqiZ.",
            "The view only reads the FSM.")]},
        {"id": "fsm-notice-chase-attack-fire", "status": "implemented", "evidence": [ev("round", "B11", F["star_chase"]["frame"] - 20,
            F["star_chase"]["frame"], F["star_fire"]["frame"] + 10,
            f"Tank {F['star']}: PATROL -> CHASE at {F['star_chase']['dist']:.0f} px, ATTACK at {F['star_attack']['dist']:.0f} px, stops and fires.",
            "Sight within 420 px with a clear ray; attack inside 300 px.")]},
        {"id": "fsm-lose-sight-patrol", "status": "implemented", "evidence": [ev("round", "B12", F["hide"],
            F["star_lost"]["frame"], F["star_patrol"]["frame"] + 15,
            f"YunqiZ behind a wall; the tank loses sight and is PATROL {(F['star_patrol']['frame'] - F['star_lost']['frame']) / FPS:.1f} s later.",
            "LOSE_TIME 2 s from the last decision tick he was seen on.")]},
        {"id": "fsm-take-cover", "status": "implemented", "evidence": [ev("round", "B13", F["cover_hit"], F["star_tc"]["frame"],
            F["cover_arrived"]["frame"] + 15,
            "Two hits (75 -> 25); TAKE_COVER; the tank drives to its cover point on the far side of a wall.",
            "Cover is checked before attack in the priority table.")]},
        {"id": "a6-damage-smoke", "status": "implemented", "evidence": [ev("round", "B13", F["star_tc"]["frame"] - 5,
            F["star_tc"]["frame"], F["cover_arrived"]["frame"] + 15,
            "The damaged tank smokes while it drives to cover.", "Smoke follows health from 60 % down.")]},
        {"id": "respawn-message-pause-no-respawn", "status": "implemented", "evidence": [ev("round", "B14", F["death"]["frame"] - 30,
            F["death"]["frame"], F["resume_press"]["frame"],
            f"YunqiZ destroyed; 'YunqiZ destroyed - respawning'; Esc {(F['paused'] - F['death']['frame']) / FPS:.1f} s later: "
            f"only PAUSED and the pause menu, still a wreck for {F['respawned']['paused_s']:.1f} s.",
            "The respawn wait counts unpaused physics ticks only; the message is hidden under PAUSED.")]},
        {"id": "resume-respawn", "status": "implemented", "evidence": [ev("round", "B15", F["resume_press"]["frame"],
            F["respawned"]["frame"], F["respawned"]["frame"] + 30,
            f"Enter on Resume; YunqiZ respawns {F['respawned']['after_resume_s']:.2f} s later at the spawn point.",
            "2.0 s of unpaused game time after the death.")]},
        {"id": "victory-time-best-new-best", "status": "implemented", "evidence": [ev("round", "B17", F["kills"][-1]["frame"] - 30,
            F["victory"]["frame"], F["won_taps"][0]["frame"],
            f"VICTORY: 3 / 3, Time {F['round_time']:.2f} s, Best {F['round_time']:.2f} s NEW BEST!; focus on Play again.",
            "The best is offered once per won round and saved.")]},
        {"id": "main-menu-and-quit", "status": "implemented", "evidence": [ev("round", "B18", F["won_taps"][0]["frame"],
            F["menu2"], F["quit"]["frame"] + 1,
            f"Down, Enter: Main menu shows '{F['menu2_best']['best_label']}'; Down, Enter on Quit ends the process.",
            "The menu reads the file it just wrote.")]},
        {"id": "best-persists-across-restart", "status": "implemented", "evidence": [ev("relaunch", "B19", 0,
            F["re_menu"]["frame"], F["re_best"]["frame"],
            f"A new process with the same film-appdata: '{F['re_best']['best_label']}'.",
            "user://save.json, version read first, validated before use.")]},
        {"id": "more-levels-enemy-types-story", "status": "planned", "evidence": [],
         "reason": "GDD.md: proposed (one level, one enemy type at a10); not built."},
    ]
    cov = {"schema_version": 1, "game": {"name": "walker-TANK", "build_id": build, "revision": "8780c5d",
                                         "hash_method": "sha256 of capture/source-manifest.txt"},
           "captures": caps, "features": feats,
           "implemented_not_shown_in_this_film": [
               "pause menu Restart and Main menu buttons", "VICTORY Play again (focus shown, not pressed)",
               "R to play again after VICTORY", "M / N mute music and sound (buttons visible, not pressed)",
               "fire with the left mouse button", "Esc / P to resume (Resume button used)",
               "A7 track dust and recoil are shown (B09) but not in a coverage interval of their own",
               "save rules (CORRUPT / NEWER / UNREADABLE) — only stated (B20), from CHANGE-BRIEF section 3 and save_store.gd"],
           "note": "Scope set by prompts/a10/film-1-walkthrough-prompt.md (beats 1-13): a walkthrough of what the "
                   "finished game does, not a complete feature walkthrough."}
    (REEL / "coverage.json").write_text(json.dumps(cov, indent=1, ensure_ascii=False), encoding="utf-8")
    print("build_id", build, "|", len(lines), "files")


if __name__ == "__main__":
    main()
