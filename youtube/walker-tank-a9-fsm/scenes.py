"""scenes.py — walker-tank-a9-fsm drawn beats (Explain + outro) (show-tell kit pasted below, per the skill; not imported)."""
from manim import *
import numpy as np
import json as _json, os as _os

# ═════════════════════════════ ISO KIT (show-tell) ═════════════════════════════
STAGE = "#F2F0E9"; INK = "#3D3929"; TERRA = "#D97757"; DIM = "#8B8F96"; GHOST = "#D9D4C7"; CARD = "#FAF9F5"
BOX_TOP, BOX_L, BOX_R = "#F3E9D8", "#DCC9AA", "#C7AE86"          # kraft cardboard: top, left face, right face (deep enough for Gate V contrast)
BOX_IN1, BOX_IN2, BOX_FLOOR = "#CDB894", "#BFA67E", "#B39A72"     # inside walls + floor
DARK_TOP, DARK_L, DARK_R = "#3A3530", "#26221F", "#1E1B18"        # MCP / server blocks
PAGE_TOP, PAGE_L, PAGE_R = "#FFFFFF", "#ECE7DF", "#E2DCD2"         # skill pages
BAR1, BAR2, BAR3 = "#8B8F96", "#B4AFA6", "#D9D4C7"                # chart segments, dim to ghost
SERIF = "EB Garamond"
C30 = 0.8660254
config.background_color = STAGE


def T(s, size=36, color=INK, bold=False):
    return Text(s, font=SERIF, color=color, font_size=size, weight="BOLD" if bold else "NORMAL")


class Iso:
    """Isometric projection: x runs right-up, y runs left-up, z runs up. (ox, oy) is where (0,0,0) lands."""
    def __init__(self, ox=0.0, oy=0.0, s=1.0):
        self.ox, self.oy, self.s = ox, oy, s

    def p(self, x, y, z=0.0):
        return np.array([self.ox + (x - y) * C30 * self.s, self.oy + (x + y) * 0.5 * self.s + z * self.s, 0.0])

    def v(self, dx, dy, dz=0.0):
        return self.p(dx, dy, dz) - self.p(0, 0, 0)

    def quad(self, pts, fill, stroke=INK, sw=4):
        return Polygon(*[self.p(*q) for q in pts], fill_color=fill, fill_opacity=1, stroke_color=stroke, stroke_width=sw)

    def box(self, x0, y0, z0, w, d, h, top=BOX_TOP, left=BOX_L, right=BOX_R, sw=4):
        """Closed box: the two front faces (x = x0 and y = y0) plus the top."""
        x1, y1, z1 = x0 + w, y0 + d, z0 + h
        return VGroup(
            self.quad([(x0, y0, z0), (x0, y1, z0), (x0, y1, z1), (x0, y0, z1)], left, sw=sw),
            self.quad([(x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1)], right, sw=sw),
            self.quad([(x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)], top, sw=sw))

    def open_box(self, x0, y0, z0, w, d, h):
        """(back, front): floor + inner back walls, then the front walls. Put contents between them."""
        x1, y1, z1 = x0 + w, y0 + d, z0 + h
        back = VGroup(
            self.quad([(x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0)], BOX_FLOOR),
            self.quad([(x1, y0, z0), (x1, y1, z0), (x1, y1, z1), (x1, y0, z1)], BOX_IN1),
            self.quad([(x0, y1, z0), (x1, y1, z0), (x1, y1, z1), (x0, y1, z1)], BOX_IN2))
        front = VGroup(
            self.quad([(x0, y0, z0), (x0, y1, z0), (x0, y1, z1), (x0, y0, z1)], BOX_L),
            self.quad([(x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1)], BOX_R))
        back.set_z_index(0); front.set_z_index(2)
        return back, front

    def tape(self, x0, y0, z1, w, d, drop=0.35, t=0.22):
        """Terracotta tape across the top (along x) and down the left front face."""
        ym = y0 + d / 2
        return VGroup(
            self.quad([(x0, ym - t, z1), (x0 + w, ym - t, z1), (x0 + w, ym + t, z1), (x0, ym + t, z1)], TERRA, sw=0),
            self.quad([(x0, ym - t, z1), (x0, ym + t, z1), (x0, ym + t, z1 - drop), (x0, ym - t, z1 - drop)], TERRA, sw=0))

    def mcp(self, x0, y0, z0, w=1.3, d=1.3, h=0.7):
        """Dark MCP block with two light ports on its right front face."""
        body = self.box(x0, y0, z0, w, d, h, DARK_TOP, DARK_L, DARK_R)
        ports = VGroup(*[self.box(x0 + w * f, y0 - 0.18, z0 + h * 0.3, w * 0.16, 0.18, h * 0.3, GHOST, BOX_IN1, BOX_IN2, sw=1)
                         for f in (0.22, 0.58)])
        return VGroup(body, ports)

    def page(self, x0, y0, z0, w=1.1, d=1.4):
        """A skill page lying flat: white slab, three ghost text lines, one terracotta dot."""
        slab = self.box(x0, y0, z0, w, d, 0.06, PAGE_TOP, PAGE_L, PAGE_R, sw=1.5)
        zt = z0 + 0.06
        lines = VGroup(*[Line(self.p(x0 + 0.2, y0 + d * f, zt), self.p(x0 + w - 0.2, y0 + d * f, zt), color=GHOST, stroke_width=4)
                         for f in (0.3, 0.5, 0.7)])
        dot = Dot(self.p(x0 + 0.2, y0 + d * 0.86, zt), radius=0.06, color=TERRA)
        return VGroup(slab, lines, dot)

    def server(self, x0, y0, z0, w=1.4, d=1.4, slab=0.42, n=3):
        """A stack of dark server slabs; returns (stack, lights) — lights start ghost, turn terracotta."""
        stack = VGroup(*[self.box(x0, y0, z0 + i * (slab + 0.04), w, d, slab, DARK_TOP, DARK_L, DARK_R) for i in range(n)])
        lights = VGroup(*[Dot(self.p(x0 + 0.25, y0, z0 + i * (slab + 0.04) + slab / 2), radius=0.06, color=GHOST) for i in range(n)])
        return stack, lights


def ease_in(t):
    """Quadratic ease-in (things dropping into a box). Local: Gate A's stub has no ease_in_quad."""
    return t * t


def check(x, y, s=0.2, color=INK, w=7):
    return VGroup(Line([x - s, y, 0], [x - s * 0.3, y - s * 0.75, 0], color=color, stroke_width=w),
                  Line([x - s * 0.3, y - s * 0.75, 0], [x + s * 1.1, y + s * 0.85, 0], color=color, stroke_width=w))


def cursor(x, y, s=0.45):
    return Polygon([x, y, 0], [x, y - s, 0], [x + s * 0.28, y - s * 0.72, 0], [x + s * 0.62, y - s * 0.66, 0],
                   fill_color=INK, fill_opacity=1, stroke_color=CARD, stroke_width=2)


def pill(x, y, w, h=0.62, fill="#FFFFFF"):
    return RoundedRectangle(width=w, height=h, corner_radius=h / 2, fill_color=fill, fill_opacity=1, stroke_width=0).move_to([x, y, 0])


# ═════════════════════════════ pacing (narration is the clock) ═════════════════════════════
try:
    _SHEET = _json.load(open(_os.path.join(_os.path.dirname(_os.path.abspath(__file__)), "beat_sheet.json")))
    _TARGET = {b["beat_id"]: float(b.get("actual_duration_s") or b.get("estimated_duration_s") or 0) for b in _SHEET["beats"]}
    _NARR = {b["beat_id"]: b["narration_text"] for b in _SHEET["beats"]}
except Exception:
    _TARGET, _NARR = {}, {}


def _elapsed(self):
    rt = getattr(getattr(self, "renderer", None), "time", None)
    return float(rt) if isinstance(rt, (int, float)) else 0.0


def until(self, phrase, lead=0.25):
    """Wait until `phrase` is spoken (its character share of the narration × the measured audio)."""
    bid = type(self).__name__.split("_")[0]
    n, target = _NARR.get(bid, ""), _TARGET.get(bid, 0)
    if not n or not target or phrase not in n:
        return
    gap = target * n.index(phrase) / len(n) - lead - _elapsed(self)
    if gap > 0.05:
        self.wait(gap)


def finish(self):
    target = _TARGET.get(type(self).__name__.split("_")[0], 0)
    self.wait(max(0.3, target - 0.06 - _elapsed(self)) if target else 2.0)  # A8: 0.06 s slack for 24 fps rounding


# ═════════════════════════════ film helpers (A9, from the A8 reel) ═════════════════════════════
DRAWING = "drawing"
DRAWING_NOART = "drawing · no art from the game"
TANK_D, TANK_M = "#4A4F3C", "#5E6449"     # drawn tank hull / turret (dark olive, own drawing)
BRICK, BRICK_D = "#B5654A", "#8E4E39"     # drawn brick (own drawing)
MID_GUARD = 0.24
FLAG = "#E8A88C"                           # pale terracotta: decor, kept off the accent-text colour (GATE T)


def _mid(self):
    return _TARGET.get(type(self).__name__.split("_")[0], 0) / 2.0


def P(self, *anims, run_time=1.0, **kw):
    """play() that never spans the clip midpoint (GATE T / Gate V sample there)."""
    m = _mid(self)
    t0 = _elapsed(self)
    if m and t0 < m + MID_GUARD and t0 + run_time > m - MID_GUARD:
        self.wait(m + MID_GUARD - t0)
    self.play(*anims, run_time=run_time, **kw)


def U(self, phrase, lead=0.25):
    until(self, phrase, lead)


def head_label(text):
    t = T(text, 34)
    t.move_to([-6.1 + t.width / 2, 3.15, 0])
    return t


def lab(text, x, y, size=36):
    return T(text, size).move_to([x, y, 0])


def screen(x, y, w=2.6, h=1.7):
    """A drawn screen: card face, grey outline (GATE T: a dark outline around a dark icon reads as stacked
    labels), grey title band."""
    face = RoundedRectangle(width=w, height=h, corner_radius=0.12, fill_color=CARD, fill_opacity=1,
                            stroke_color=DIM, stroke_width=5).move_to([x, y, 0])
    band = Rectangle(width=w - 0.16, height=0.22, fill_color=BAR2, fill_opacity=1, stroke_width=0)
    band.move_to([x, y + h / 2 - 0.2, 0])
    return VGroup(face, band)


def tank(x, y, s=1.0, hull=TANK_D, top=TANK_M, barrel_dir=1):
    """A small top-down tank of my own drawing: hull, two tracks, turret, barrel."""
    tracks = VGroup(*[Rectangle(width=1.0 * s, height=0.16 * s, fill_color=DARK_L, fill_opacity=1, stroke_width=0)
                      .move_to([x, y + dy * s, 0]) for dy in (0.3, -0.3)])
    body = Rectangle(width=0.9 * s, height=0.5 * s, fill_color=hull, fill_opacity=1, stroke_width=0).move_to([x, y, 0])
    tur = Circle(radius=0.2 * s, fill_color=top, fill_opacity=1, stroke_width=0).move_to([x, y, 0])
    bar = Rectangle(width=0.55 * s, height=0.09 * s, fill_color=top, fill_opacity=1, stroke_width=0)
    bar.move_to([x + barrel_dir * 0.42 * s, y, 0])
    return VGroup(tracks, body, bar, tur)


def wall(x, y, cols=3, rows=2, bw=0.5, bh=0.26):
    bricks = VGroup()
    for r in range(rows):
        off = (bw / 2) if r % 2 else 0
        for c in range(cols):
            bricks.add(Rectangle(width=bw - 0.04, height=bh - 0.04, fill_color=BRICK, fill_opacity=1,
                                 stroke_color=BRICK_D, stroke_width=2)
                       .move_to([x + (c - (cols - 1) / 2) * bw + off - bw / 4, y + (r - (rows - 1) / 2) * bh, 0]))
    return bricks


def page_card(x, y, w=1.3, h=1.7):
    face = Rectangle(width=w, height=h, fill_color=PAGE_TOP, fill_opacity=1, stroke_color=DIM, stroke_width=3).move_to([x, y, 0])
    lines = VGroup(*[Line([x - w / 2 + w * 0.15, y + h * (0.3 - i * 0.2), 0], [x + w / 2 - w * 0.15, y + h * (0.3 - i * 0.2), 0],
                          color=GHOST, stroke_width=6) for i in range(4)])
    return VGroup(face, lines)


def plinth(x, y, w, h=0.22):
    return Rectangle(width=w, height=h, fill_color=DARK_L, fill_opacity=1, stroke_width=0).move_to([x, y, 0])


def state_block(iso_x, iso_y, s=0.5, top=BOX_TOP, left=BOX_L, right=BOX_R):
    """One state as a kraft block (isometric), centred on screen point (iso_x, iso_y)."""
    iso = Iso(iso_x, iso_y, s)
    return iso.box(-1, -1, 0, 2, 2, 1, top, left, right), iso


def dial(x, y, r=0.85):
    face = Circle(radius=r, fill_color=CARD, fill_opacity=1, stroke_color=INK, stroke_width=5).move_to([x, y, 0])
    pin = Dot([x, y, 0], radius=0.07, color=INK)
    return VGroup(face, pin)


def hand(x, y, r=0.85, ang=PI / 2):
    return Line([x, y, 0], [x + 0.62 * r * np.cos(ang), y + 0.62 * r * np.sin(ang), 0], color=INK, stroke_width=7)


def xmark(x, y, s=0.22, color=INK, w=7):
    return VGroup(Line([x - s, y - s, 0], [x + s, y + s, 0], color=color, stroke_width=w),
                  Line([x - s, y + s, 0], [x + s, y - s, 0], color=color, stroke_width=w))


def src_line(*lines):
    g = VGroup(*[T(t, 32) for t in lines]).arrange(DOWN, buff=0.12, aligned_edge=LEFT)
    g.move_to([-6.0 + g.width / 2, -3.05 + g.height / 2, 0])
    return g


# ═════════════════════════════ scenes ═════════════════════════════
class B02_FourStates(Scene):
    def construct(self):
        self.add(head_label(DRAWING))
        names = ["take cover", "attack", "chase", "patrol"]
        xs = [-4.5, -1.5, 1.5, 4.5]
        y0 = 0.25
        blocks, tops, labs = VGroup(), [], VGroup()
        for i, (x, n) in enumerate(zip(xs, names)):
            b, iso = state_block(x, y0, 0.55)
            blocks.add(b)
            tops.append(iso.p(0, 0, 1))
            labs.add(T(f"{i + 1}  {n}", 38).move_to([x, y0 - 1.05, 0]))
        self.play(FadeIn(blocks, shift=UP * 0.2), FadeIn(labs), run_time=0.8)
        U(self, "exactly one")
        tok = tank(tops[3][0], tops[3][1] + 0.25, 0.8)
        ring = Circle(radius=0.62, stroke_color=TERRA, stroke_width=6).move_to(tok.get_center())
        P(self, FadeIn(tok, shift=DOWN * 0.3), Create(ring), run_time=0.6)
        U(self, "On a fixed decision tick")
        cx, cy = 4.9, -2.3
        d = dial(cx, cy, 0.7)
        h = hand(cx, cy, 0.7, PI / 2)
        dl = T("0.1 s", 38).move_to([cx - 1.45, cy, 0])
        P(self, FadeIn(d), Create(h), FadeIn(dl), run_time=0.6)
        P(self, Rotate(h, angle=-TAU / 6, about_point=np.array([cx, cy, 0])), run_time=0.5)
        U(self, "reads a priority table")
        scan = Line([xs[0] - 1.3, y0 - 1.75, 0], [xs[0] + 1.3, y0 - 1.75, 0], color=TERRA, stroke_width=8)
        P(self, Create(scan), run_time=0.4)
        for i in range(2):
            mk = xmark(xs[i], y0 + 1.8, 0.2)
            P(self, scan.animate.move_to([xs[i], y0 - 1.75, 0]), FadeIn(mk), run_time=0.45)
        U(self, "first rule that holds")
        ok = check(xs[2], y0 + 1.8, 0.24)
        P(self, scan.animate.move_to([xs[2], y0 - 1.75, 0]), Create(ok), run_time=0.5)
        P(self, VGroup(tok, ring).animate.move_to([tops[2][0], tops[2][1] + 0.25, 0]),
          Rotate(h, angle=-TAU / 6, about_point=np.array([cx, cy, 0])), run_time=0.7)
        finish(self)


class B03_PerceiveDecide(Scene):
    def construct(self):
        self.add(head_label(DRAWING))
        px = -4.3
        me = tank(px - 0.9, 0.9, 0.8)
        yz = tank(px + 1.0, -0.2, 0.7, hull="#5C6B3A", top="#728247", barrel_dir=-1)
        ray = Line([px - 0.55, 0.75, 0], [px + 0.65, -0.05, 0], color=INK, stroke_width=5)
        bar_bg = Rectangle(width=1.6, height=0.26, fill_color=GHOST, fill_opacity=1, stroke_color=INK, stroke_width=3).move_to([px, -1.3, 0])
        bar = Rectangle(width=0.6, height=0.26, fill_color=DIM, fill_opacity=1, stroke_width=0).move_to([px - 0.5, -1.3, 0])
        wl = wall(px + 0.2, 1.75, cols=3, rows=2)
        l1 = T("perception", 40).move_to([px, -2.1, 0])
        U(self, "Perception")
        P(self, FadeIn(me), FadeIn(yz), FadeIn(l1), run_time=0.5)
        P(self, Create(ray), run_time=0.4)
        P(self, FadeIn(bar_bg), FadeIn(bar), FadeIn(wl), run_time=0.5)
        U(self, "Decision")
        dx = 0.0
        rungs = VGroup(*[RoundedRectangle(width=2.4, height=0.42, corner_radius=0.08, fill_color=c, fill_opacity=1,
                                          stroke_width=0).move_to([dx, 1.25 - i * 0.72, 0])
                         for i, c in enumerate([BAR1, BAR2, BAR1, BAR2])])
        nums = VGroup(*[T(str(i + 1), 34).move_to([dx - 1.6, 1.25 - i * 0.72, 0]) for i in range(4)])
        l2 = T("decision", 40).move_to([dx, -2.1, 0])
        P(self, FadeIn(rungs, shift=DOWN * 0.2), FadeIn(nums), FadeIn(l2), run_time=0.6)
        ok = check(dx + 1.55, 1.25, 0.22)
        P(self, Create(ok), run_time=0.4)
        U(self, "And the clock")
        cx = 4.4
        d = dial(cx, 1.0, 0.75)
        h = hand(cx, 1.0, 0.75, PI / 2)
        l3 = T("clock", 40).move_to([cx, -2.1, 0])
        P(self, FadeIn(d), Create(h), FadeIn(l3), run_time=0.5)
        fast = VGroup(*[Line([cx - 1.5 + i * 0.25, -0.55, 0], [cx - 1.5 + i * 0.25, -0.85, 0], color=DIM, stroke_width=5) for i in range(13)])
        slow = VGroup(*[Rectangle(width=0.16, height=0.42, fill_color=INK, fill_opacity=1, stroke_width=0)
                        .move_to([cx - 1.5 + i * 1.5, -1.35, 0]) for i in range(3)])
        U(self, "while steering")
        P(self, Create(fast), FadeIn(slow), Rotate(h, angle=-TAU / 4, about_point=np.array([cx, 1.0, 0])), run_time=0.8)
        finish(self)


class B04_Fear(Scene):
    def construct(self):
        self.add(head_label(DRAWING_NOART))
        names = ["Goto", "Animate", "UseSmartObject"]
        xs = [-4.0, -0.6, 2.8]
        y0 = 0.1
        blocks, labs, tops = VGroup(), VGroup(), []
        for x, n in zip(xs, names):
            b, iso = state_block(x, y0, 0.5)
            blocks.add(b)
            tops.append(iso.p(0, 0, 1))
            labs.add(T(n, 36).move_to([x, y0 - 1.0, 0]))
        self.play(FadeIn(blocks, shift=UP * 0.2), run_time=0.6)
        # fix 1 (2026-12-10): the MIT URL is 404; show the GDC Vault page and the UW-Madison mirror instead.
        # Four lines, so this card is placed on its own (src_line is shared with B05 and stays as it was).
        src = VGroup(T("Source: Jeff Orkin, Three States and a Plan:", 32),
                     T("The A.I. of F.E.A.R., GDC 2006 · GDC Vault and a mirror:", 32),
                     T("gdcvault.com/play/1013394/Three-States-and-a-Plan", 28),
                     T("pages.cs.wisc.edu/~dyer/cs540/handouts/gdc2006_orkin_jeff_fear.pdf", 28)
                     ).arrange(DOWN, buff=0.1, aligned_edge=LEFT)
        src.move_to([-6.0 + src.width / 2, -3.3 + src.height / 2, 0])
        self.play(FadeIn(src), run_time=0.4)
        U(self, "only three states")
        P(self, FadeIn(labs), run_time=0.4)
        dot = Dot(tops[0], radius=0.14, color=TERRA)
        P(self, FadeIn(dot), run_time=0.3)
        for t in tops[1:]:
            P(self, dot.animate.move_to(t), run_time=0.4)
        U(self, "plans their actions")
        plan = Iso(5.0, 1.6, 0.42).box(-1, -1, 0, 2, 2, 1, DARK_TOP, DARK_L, DARK_R)
        pl = T("A* plan", 36).move_to([5.0, 0.55, 0])
        P(self, FadeIn(plan, shift=DOWN * 0.3), FadeIn(pl), run_time=0.5)
        cards = VGroup(*[page_card(-3.6 + i * 1.5, 2.15, 0.8, 0.55) for i in range(5)])
        for c in cards:
            P(self, FadeIn(c, shift=RIGHT * 0.3), run_time=0.25)
        finish(self)


class B05_PacMan(Scene):
    def construct(self):
        self.add(head_label(DRAWING_NOART))
        names = ["chase", "scatter", "frightened"]
        xs = [-4.0, -0.6, 2.8]
        y0 = 0.2
        blocks, labs, tops = VGroup(), VGroup(), []
        for x, n in zip(xs, names):
            b, iso = state_block(x, y0, 0.5)
            blocks.add(b)
            tops.append(iso.p(0, 0, 1))
            labs.add(T(n, 38).move_to([x, y0 - 1.0, 0]))
        src = src_line("Source: Jamey Pittman, The Pac-Man Dossier", "pacman.holenet.info")
        self.play(FadeIn(blocks, shift=UP * 0.2), FadeIn(src), run_time=0.6)
        U(self, "three modes")
        P(self, FadeIn(labs), run_time=0.4)
        dot = Dot(tops[1], radius=0.14, color=TERRA)
        P(self, FadeIn(dot), run_time=0.3)
        U(self, "fixed timer")
        cx, cy = 5.1, 1.7
        d = dial(cx, cy, 0.75)
        h = hand(cx, cy, 0.75, PI / 2)
        tl = T("timer", 38).move_to([cx, cy - 1.15, 0])
        P(self, FadeIn(d), Create(h), FadeIn(tl), run_time=0.5)
        for tgt in (tops[0], tops[1], tops[0]):
            P(self, Rotate(h, angle=-TAU, about_point=np.array([cx, cy, 0])), run_time=0.8)
            P(self, dot.animate.move_to(tgt), run_time=0.3)
        finish(self)


class BOUT_Title(Scene):
    def construct(self):
        t = VGroup(T("Walker-TANK:", 70, bold=True), T("Enemy Tanks That Decide", 70, bold=True)).arrange(DOWN, buff=0.25).move_to([0, 1.1, 0])
        self.play(FadeIn(t), run_time=0.5)
        rule = Line([-3.0, -0.55, 0], [3.0, -0.55, 0], color=INK, stroke_width=5)
        n = T("Yunqi Zhang", 54).move_to([0, -1.3, 0])
        r = T("walker-TANK · revision bb15755", 44).move_to([0, -2.2, 0])
        self.play(Create(rule), FadeIn(n), FadeIn(r), run_time=0.6)
        finish(self)
