"""Write coverage.json + capture/source-manifest.txt for walker-tank-a9-fsm (godot-waikthrough contract).

build_id = SHA-256 of capture/source-manifest.txt: sorted "sha256  path" lines of every file in `git archive bb15755`
(read from the scratch copy _scratch/src-bb15755, file list from `git ls-tree -r --name-only bb15755`).
Only the takes of bb15755 are in the contract (the checker requires one build). The two comparison takes of other
revisions (a8: tag a8 = 13f70c2; stuck_before: c1606ca) are recorded in CAPTURE.md with their own hashes; they are
'before' evidence by design, not features of this build.
Times are seconds into each take (frame / 30), read from the take's event log.
Run: python scripts/make_coverage.py
"""
import hashlib, json, subprocess
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
REPO = REEL.parents[1]
SRC = REEL / "_scratch/src-bb15755"
FPS = 30


def sha(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""):
            h.update(b)
    return h.hexdigest()


def events(t):
    return [json.loads(l) for l in (REEL / f"capture/{t}-inputs.jsonl").read_text(encoding="utf-8").splitlines() if l.strip()]


def fr(e):
    return round(e["frame"] / FPS, 3)


def main():
    names = subprocess.run(["git", "-C", str(REPO), "ls-tree", "-r", "--name-only", "bb15755"], capture_output=True,
                           text=True, check=True).stdout.splitlines()
    lines = sorted(f"{sha(SRC / n)}  {n}" for n in names)
    man = REEL / "capture/source-manifest.txt"
    man.write_text("\n".join(lines) + "\n", encoding="utf-8")
    build = sha(man)
    caps = {}
    for t in ("s1", "s2", "stuck_after", "hyst"):
        caps[t] = {"path": f"capture/{t}.avi", "sha256": sha(REEL / f"capture/{t}.avi"), "build_id": build,
                   "method": "scripted-input", "input_log": f"capture/{t}-inputs.jsonl"}
    e1, e2, ea, eh = events("s1"), events("s2"), events("stuck_after"), events("hyst")
    star = next(e for e in e1 if e["ev"] == "notice")["enemy"]
    st1 = [e for e in e1 if e["ev"] == "state" and e.get("enemy") == star]
    chase = next(e for e in st1 if e["state"] == "CHASE")
    attack = next(e for e in st1 if e["state"] == "ATTACK")
    fire = next(e for e in e1 if e["ev"] == "enemy_fired" and e.get("enemy") == star and e["state"] == "ATTACK")
    lost = next(e for e in st1 if e["state"] == "CHASE" and e["frame"] > attack["frame"])
    patrol = next(e for e in st1 if e["state"] == "PATROL" and e["frame"] > lost["frame"])
    f3 = next(e for e in e1 if e["ev"] == "key_tap")
    hits = [e for e in e2 if e["ev"] == "enemy_health" and e["hp"] < 75]
    tc = next(e for e in e2 if e["ev"] == "state" and e["state"] == "TAKE_COVER")
    arr = next(e for e in e2 if e["ev"] == "arrived")
    brk = next(e for e in e2 if e["ev"] == "cover_stage" and e["stage"] == 2)
    endt = lambda t: round(int(subprocess.run(["ffprobe", "-v", "error", "-count_frames", "-select_streams", "v:0",
                                               "-show_entries", "stream=nb_read_frames", "-of", "csv=p=0",
                                               str(REEL / f"capture/{t}.avi")], capture_output=True, text=True,
                                              check=True).stdout) / FPS - 0.05, 3)
    att_a = next(e for e in ea if e["ev"] == "state" and e["state"] == "ATTACK")
    park = next(e for e in eh if e["ev"] == "parked")

    def ev(cap, beat, a, b, c, obs, riff):
        return {"capture": cap, "beat_id": beat, "start_s": a, "action_s": b, "end_s": c, "observation": obs, "riff": riff}

    feats = [
        {"id": "debug-view-f3", "status": "implemented", "evidence": [ev("s1", "B08", 0.0, max(0.034, fr(f3)), 2.0,
            "F3 tapped through the game's own debug_ai action; state names, 420/300 px circles and the sight line appear.",
            "The view only reads the FSM; it is what makes each decision visible on screen.")]},
        {"id": "patrol", "status": "implemented", "evidence": [ev("s1", "B08", 0.5, 2.0, fr(chase),
            "All three tanks show PATROL and wander; their lines to YunqiZ are red (not seen).",
            "PATROL never fires; it is the state the table falls to when nothing else holds.")]},
        {"id": "notice-chase", "status": "implemented", "evidence": [ev("s1", "B08", fr(chase) - 1.0, fr(chase), fr(chase) + 1.0,
            f"Tank {star}: PATROL -> CHASE at {chase['dist']:.0f} px with the line green.",
            "Sight = range check, then one ray; inside 420 px with a clear ray it chases.")]},
        {"id": "attack-and-fire", "status": "implemented", "evidence": [ev("s1", "B08", fr(attack) - 0.5, fr(fire), fr(fire) + 0.5,
            f"CHASE -> ATTACK at {attack['dist']:.0f} px; the tank stops and fires while in ATTACK.",
            "ATTACK sets move_dir to zero; the kept fire rule decides when the shell leaves.")]},
        {"id": "lose-sight-back-to-patrol", "status": "implemented", "evidence": [ev("s1", "B09", fr(lost) - 0.5, fr(lost), fr(patrol) + 0.5,
            f"YunqiZ behind a wall: line red, ATTACK -> CHASE, then PATROL {(patrol['frame'] - lost['frame']) / FPS:.1f} s later.",
            "LOSE_TIME 2 s runs from the last decision tick he was seen on.")]},
        {"id": "take-cover-when-hurt", "status": "implemented", "evidence": [ev("s2", "B10", fr(hits[0]) - 0.5, fr(tc), fr(arr) + 0.5,
            "Two hits (75 -> 50 -> 25); ATTACK -> TAKE_COVER; the tank drives to the cross on the far side of the nearest wall.",
            "Cover is checked before attack, so a hurt tank runs before it fires.")]},
        {"id": "wall-loss-next-cover", "status": "implemented", "evidence": [ev("s2", "B11", fr(brk) - 1.5, fr(brk), min(fr(brk) + 3.0, endt("s2")),
            "The wall goes to rubble (stage 2); the cross jumps to the next standing wall; the tank drives there.",
            "Cover is re-picked on every decision tick among walls with stage < 2.")]},
        {"id": "blocked-detour-r11", "status": "implemented", "evidence": [ev("stuck_after", "B12", 0.0, 1.0, fr(att_a) + 0.5,
            f"Same start as the c1606ca take; the tank slides round the wall's end and reaches ATTACK at {fr(att_a):.1f} s; longest blocked run 2 ticks.",
            "Blocked = wants to move, moved < 2 px in 0.5 s; then the detour past the nearer end.")]},
        {"id": "attack-hysteresis", "status": "implemented", "evidence": [ev("hyst", "B17", fr(park) - 1.0, fr(park), endt("hyst"),
            f"YunqiZ parks at {park['dist']:.1f} px (between 300 and 340); the tank stays in ATTACK to the end of the take.",
            "Enter at 300, leave beyond 340: no flicker at the boundary.")]},
        {"id": "title-and-win-lose-screens", "status": "planned", "evidence": [],
         "reason": "A8 pitch item, not part of A9; named in the film as the next step after a learner tryout."},
    ]
    cov = {"schema_version": 1, "game": {"name": "walker-TANK", "build_id": build, "revision": "bb15755",
                                         "hash_method": "sha256 of capture/source-manifest.txt"},
           "captures": caps, "features": feats,
           "comparison_takes_outside_contract": {
               "a8": {"path": "capture/a8.avi", "sha256": sha(REEL / "capture/a8.avi"), "revision": "tag a8 = 13f70c2",
                      "input_log": "capture/a8-inputs.jsonl", "beat": "B07"},
               "stuck_before": {"path": "capture/stuck_before.avi", "sha256": sha(REEL / "capture/stuck_before.avi"),
                                "revision": "c1606ca", "input_log": "capture/stuck_before-inputs.jsonl", "beat": "B12"}}}
    (REEL / "coverage.json").write_text(json.dumps(cov, indent=1, ensure_ascii=False), encoding="utf-8")
    print("build_id", build, "|", len(lines), "files")


if __name__ == "__main__":
    main()
