"""Facts read from the takes' own event logs (capture/<take>-inputs.jsonl; frame = movie frame at 30 fps).
Every number the narration states about the captured round comes from here, not from a pilot.
Run: python scripts/facts.py   (prints the facts)
"""
import json
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
FPS = 30


def events(take):
    p = REEL / f"capture/{take}-inputs.jsonl"
    return [json.loads(l) for l in p.read_text(encoding="utf-8").splitlines() if l.strip()]


def first(evs, after=-1, **kw):
    for e in evs:
        if e["frame"] >= after and all(e.get(k) == v for k, v in kw.items()):
            return e
    raise KeyError(kw)


def last(evs, **kw):
    out = None
    for e in evs:
        if all(e.get(k) == v for k, v in kw.items()):
            out = e
    if out is None:
        raise KeyError(kw)
    return out


def facts():
    ev = events("round")
    F = {}
    F["menu_shown"] = first(ev, ev="menu_shown")
    taps = [e for e in ev if e["ev"] == "key_tap"]
    F["tap_down1"] = taps[0]
    F["tap_up1"] = taps[1]
    F["tap_enter1"] = taps[2]
    F["round_start"] = first(ev, ev="phase_start", phase="drive")["frame"]
    F["qe_start"] = first(ev, ev="qe_start")
    F["qe_mid"] = first(ev, ev="qe_mid")
    F["qe_end"] = first(ev, ev="qe_end")
    F["wall_pick"] = first(ev, ev="wall_pick")
    wc = F["wall_pick"]["cover"]
    F["wall_events"] = [e for e in ev if e["ev"] == "cover" and e["cover"] == wc]
    F["wall_crack"] = next(e for e in F["wall_events"] if e["stage"] == 1)
    F["wall_break"] = next(e for e in F["wall_events"] if e["stage"] == 2)
    F["wall_first_hit"] = F["wall_events"][0]
    F["fight1"] = first(ev, ev="phase_start", phase="fight1")["frame"]
    kills = [e for e in ev if e["ev"] == "enemy_destroyed"]
    F["kills"] = kills
    F["f3_on"] = next(e for e in taps if e["key"] == "F3")
    F["ai_calm"] = first(ev, ev="phase_start", phase="ai_calm")["frame"]
    F["ai_approach"] = first(ev, ev="phase_start", phase="ai_approach")["frame"]
    F["notice"] = first(ev, ev="notice")
    star = F["notice"]["enemy"]
    F["star"] = star
    sts = [e for e in ev if e["ev"] == "state" and e.get("enemy") == star]
    F["star_chase"] = next(e for e in sts if e["state"] == "CHASE" and e["frame"] >= F["ai_approach"])
    F["star_attack"] = next(e for e in sts if e["state"] == "ATTACK" and e["frame"] >= F["star_chase"]["frame"])
    F["star_fire"] = next(e for e in ev if e["ev"] == "enemy_fired" and e.get("enemy") == star
                          and e["frame"] >= F["star_chase"]["frame"])
    F["hide"] = first(ev, ev="phase_start", phase="ai_hide")["frame"]
    F["hidden"] = first(ev, ev="phase_start", phase="ai_hidden")["frame"]
    F["star_lost"] = next(e for e in ev if e["ev"] == "sees" and e.get("enemy") == star and not e["sees"] and e["frame"] >= F["hide"])
    F["star_patrol"] = next(e for e in sts if e["state"] == "PATROL" and e["frame"] >= F["hide"])
    F["cover_hit"] = first(ev, ev="phase_start", phase="cover_hit")["frame"]
    hp = [e for e in ev if e["ev"] == "enemy_health" and e.get("enemy") == star and e["frame"] >= F["cover_hit"]]
    F["star_hits"] = hp
    F["star_tc"] = next(e for e in sts if e["state"] == "TAKE_COVER")
    F["cover_arrived"] = first(ev, ev="cover_arrived")
    F["kill1"] = first(ev, ev="phase_start", phase="kill1")["frame"]
    F["death"] = first(ev, ev="player_destroyed")
    F["before_pause"] = first(ev, ev="before_pause")
    F["paused"] = first(ev, ev="phase_start", phase="dead_paused")["frame"]
    F["resume_press"] = first(ev, ev="resume_press")
    F["respawned"] = first(ev, ev="respawned")
    F["victory"] = first(ev, ev="victory")
    F["victory_focus"] = first(ev, ev="victory_focus")
    F["won_taps"] = [e for e in taps if e["frame"] > F["victory"]["frame"]]
    F["menu2"] = first(ev, ev="phase_start", phase="menu2")["frame"]
    F["menu2_best"] = first(ev, ev="assert_menu_best")
    F["quit"] = first(ev, ev="DONE")
    F["player_hits"] = [e for e in ev if e["ev"] == "player_damaged"]
    F["deaths"] = [e for e in ev if e["ev"] == "player_destroyed"]
    F["player_fired"] = [e for e in ev if e["ev"] == "player_fired"]
    F["round_time"] = F["victory"]["round_time_s"]
    try:
        rl = events("relaunch")
        F["re_menu"] = first(rl, ev="menu_shown")
        F["re_best"] = first(rl, ev="assert_menu_best")
        F["re_quit"] = first(rl, ev="DONE")
        F["re_start"] = first(rl, ev="driver_start")
    except FileNotFoundError:
        pass
    return F


def s(frame):
    return frame / FPS


if __name__ == "__main__":
    F = facts()
    for k, v in F.items():
        if isinstance(v, list):
            print(k, len(v), [x.get("frame") for x in v][:12])
        else:
            print(k, v if not isinstance(v, dict) else {kk: v[kk] for kk in v if kk not in ("tick",)})
