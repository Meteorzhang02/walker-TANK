"""scenes.py — walker-tank-a10-walkthrough: the film's own outro card (BOUT).

ClaudeTitleOutro hardcodes another channel's handle, which the film prompt forbids, so the outro is this Manim card:
the episode title, my name and the revision shown, on the cream stage. Spoken, never scored (no music).
The pacing helpers are copied from the A9 reel's scenes.py (walker-tank-a9-fsm), unchanged.
"""
from manim import *
import json as _json, os as _os

STAGE = "#F2F0E9"; INK = "#3D3929"; TERRA = "#D97757"
SERIF = "EB Garamond"
config.background_color = STAGE


def T(s, size=36, color=INK, bold=False):
    return Text(s, font=SERIF, color=color, font_size=size, weight="BOLD" if bold else "NORMAL")


# ═════════════════════════════ pacing (narration is the clock) ═════════════════════════════
try:
    _SHEET = _json.load(open(_os.path.join(_os.path.dirname(_os.path.abspath(__file__)), "beat_sheet.json"), encoding="utf-8"))
    _TARGET = {b["beat_id"]: float(b.get("actual_duration_s") or b.get("estimated_duration_s") or 0) for b in _SHEET["beats"]}
except Exception:
    _TARGET = {}


def _elapsed(self):
    rt = getattr(getattr(self, "renderer", None), "time", None)
    return float(rt) if isinstance(rt, (int, float)) else 0.0


def finish(self):
    target = _TARGET.get(type(self).__name__.split("_")[0], 0)
    self.wait(max(0.3, target - 0.06 - _elapsed(self)) if target else 2.0)


class BOUT_Title(Scene):
    def construct(self):
        t = VGroup(T("walker-TANK:", 70, bold=True), T("What the Finished Game Does", 70, bold=True)).arrange(DOWN, buff=0.25)
        if t.width > 11.0:  # EB Garamond is not installed here; the fallback sans is wider (layout audit, 2026-12-18)
            t.scale_to_fit_width(11.0)
        t.move_to([0, 1.1, 0])
        self.play(FadeIn(t), run_time=0.5)
        rule = Line([-3.0, -0.55, 0], [3.0, -0.55, 0], color=INK, stroke_width=5)
        n = T("Yunqi Zhang", 54).move_to([0, -1.3, 0])
        r = T("walker-TANK · revision 8780c5d", 44).move_to([0, -2.2, 0])
        self.play(Create(rule), FadeIn(n), FadeIn(r), run_time=0.6)
        finish(self)
