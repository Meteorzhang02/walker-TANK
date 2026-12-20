"""Build media/<beat>.mp4 for the body beats of walker-tank-a10-gdd (film tooling).

BOARDS. Every body beat is a document board on the cream stage, rendered with PIL from the real files' text: the exact
GDD.md excerpt on the left (verbatim lines, Markdown as written, line numbers named), labelled evidence on the right,
the source path at the bottom. The four GDD labels each have their own colour AND their own word tag, so they are
never told apart by colour alone: TESTED (green), IMPLEMENTED · NOT TESTED (amber), PROPOSED · NOT BUILT (blue),
HUMAN DECISION PENDING (purple). Other boards (ledger, audit, save rules, export, price) carry a neutral dark chip
naming what they are. A row or card is lit (terracotta edge, warm fill) from the time its word is spoken
(cue_times, from scripts/cue_times.py).

CAPTURES. Gameplay comes only from film 1's two Godot Movie Maker takes of revision 8780c5d
(../walker-tank-a10-walkthrough/capture/round.avi and relaunch.avi; scripted input — not a playtest; see that film's
CAPTURE.md). A window plays its frames in order at normal speed, scaled into the board; it is never retimed. When the
narration outlasts the window, its last frame is held and the plaque says HELD LAST FRAME. The take's own sound for
the same frames is cut to mp3/game/<beat>.wav (silence on held frames) and mixed under the narration at 0.22.

STILLS. My own screenshots (evidence/a10/...) are shown whole inside the board, labelled
"my playtest screenshot / my editor screenshot, <date>".

Run: python scripts/make_media.py [B02 B03 ...]
"""
import json, math, subprocess, sys, textwrap
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

REEL = Path(__file__).resolve().parents[1]
REPO = REEL.parents[1]
FILM1 = REPO / "youtube/walker-tank-a10-walkthrough"
WORK = REEL / "_scratch/work"
WORK.mkdir(parents=True, exist_ok=True)
(REEL / "media").mkdir(exist_ok=True)
(REEL / "mp3/game").mkdir(parents=True, exist_ok=True)
FONTS = Path("D:/CSYE7270/brutalist.art/runtime/fonts")
LATO_B = str(FONTS / "Lato/static/Lato-Bold.ttf")
LATO = str(FONTS / "Lato/static/Lato-Regular.ttf")
SERIF = str(FONTS / "EB_Garamond/static/EBGaramond-Medium.ttf")
MONO = str(FONTS / "PT_Mono/PTMono-Regular.ttf")
W, H, FPS = 3840, 2160, 30
STAGE, INK, DIM = (242, 240, 233), (52, 45, 36), (86, 71, 57)
PAPER, RULE = (255, 253, 248), (207, 198, 181)
TERRA, LIT = (152, 80, 57), (242, 229, 216)
PANEL, PTXT, PDIM = (30, 27, 24), (250, 249, 245), (214, 208, 196)
NEUTRAL = (48, 61, 52)
STATUS = {"tested": ((46, 107, 63), "TESTED"),
          "implemented": ((138, 90, 0), "IMPLEMENTED · NOT TESTED"),
          "proposed": ((63, 82, 135), "PROPOSED · NOT BUILT"),
          "pending": ((116, 57, 122), "HUMAN DECISION PENDING")}
GAME_GAIN = 0.22
_F = {}


def font(path, size):
    k = (path, size)
    if k not in _F:
        _F[k] = ImageFont.truetype(path, size)
    return _F[k]


def sheet():
    return json.loads((REEL / "beat_sheet.json").read_text(encoding="utf-8"))


def ff(args):
    subprocess.run(["ffmpeg", "-v", "error", "-y"] + args, check=True)


def probe_frames(p):
    return int(subprocess.run(["ffprobe", "-v", "error", "-count_frames", "-select_streams", "v:0", "-show_entries",
                               "stream=nb_read_frames", "-of", "csv=p=0", str(p)], capture_output=True, text=True,
                              check=True).stdout.strip())


# ════════════════════════════════════════════════════════════════ drawing helpers

def wrap(d, text, f, maxw):
    """Wrap by pixel width; keeps explicit newlines; breaks over-long tokens."""
    out = []
    for para in text.split("\n"):
        words, line = para.split(" "), ""
        for w in words:
            t = (line + " " + w) if line else w
            if d.textlength(t, font=f) <= maxw:
                line = t
                continue
            if line:
                out.append(line)
            while d.textlength(w, font=f) > maxw:      # hard-break a long token
                k = len(w)
                while k > 1 and d.textlength(w[:k], font=f) > maxw:
                    k -= 1
                out.append(w[:k])
                w = w[k:]
            line = w
        out.append(line)
    return out


def text_block(d, xy, text, f, maxw, fill=INK, lh=1.3, max_lines=None):
    x, y = xy
    lines = wrap(d, text, f, maxw)
    if max_lines and len(lines) > max_lines:
        raise ValueError(f"text overflows {max_lines} lines: {text[:60]}")
    step = int(f.size * lh)
    for ln in lines:
        d.text((x, y), ln, font=f, fill=fill)
        y += step
    return y


def chip(d, x, y, text, color, size=54, right=False):
    f = font(LATO_B, size)
    tw = d.textlength(text, font=f)
    w, h = int(tw + 2 * 34), int(size * 1.75)
    if right:
        x = x - w
    d.rounded_rectangle([x, y, x + w, y + h], radius=14, fill=color)
    d.text((x + 34, y + (h - size) // 2 - 4), text, font=f, fill=(255, 255, 255))
    return x, x + w, y + h


def lit_box(d, box, lit, radius=16, base=PAPER):
    x0, y0, x1, y1 = box
    d.rounded_rectangle(box, radius=radius, fill=LIT if lit else base, outline=TERRA if lit else RULE, width=5 if lit else 3)
    d.rectangle([x0, y0 + radius, x0 + (12 if lit else 6), y1 - radius], fill=TERRA if lit else RULE)


def frame_base(spec, status_key=None, chip_text=None):
    im = Image.new("RGB", (W, H), STAGE)
    d = ImageDraw.Draw(im)
    # title-safe inset at 4K (Gate V): x 192..3648, y 108..2052
    d.text((200, 112), spec["title"], font=font(SERIF, 104), fill=INK)
    if status_key in STATUS:
        col, tag = STATUS[status_key]
        chip(d, W - 200, 128, tag, col, size=54, right=True)
    elif chip_text:
        chip(d, W - 200, 128, chip_text, NEUTRAL, size=50, right=True)
    src = spec.get("source", "")
    if src:                                   # one line, the largest size that fits
        for size in (44, 40, 36, 33):
            if d.textlength(src, font=font(LATO, size)) <= W - 400:
                break
        else:
            raise ValueError(f"source line too long: {src}")
        d.text((200, 1986), src, font=font(LATO, size), fill=DIM)
    return im, d


def excerpt_panel(d, spec, excerpt, box=(200, 290, 1560, 1960)):
    x0, y0, x1, y1 = box
    d.rounded_rectangle(box, radius=20, fill=PAPER, outline=RULE, width=3)
    d.text((x0 + 56, y0 + 48), "GDD.md · EXACT EXCERPT", font=font(LATO_B, 42), fill=DIM)
    y = text_block(d, (x0 + 56, y0 + 120), spec["section"], font(SERIF, 64), x1 - x0 - 112, fill=INK, lh=1.12)
    y += 34
    for size in (56, 52, 48, 44, 40):          # the largest size that fits the panel
        fm = font(MONO, size)
        lines = wrap(d, excerpt, fm, x1 - x0 - 112 - 40)
        step = int(fm.size * 1.36)
        if y + step * len(lines) <= y1 - 150:
            break
    else:
        raise ValueError(f"excerpt overflows the panel ({len(lines)} lines)")
    d.rectangle([x0 + 56, y - 6, x0 + 64, y + step * len(lines) - 10], fill=TERRA)
    for ln in lines:
        d.text((x0 + 96, y), ln, font=fm, fill=INK)
        y += step
    d.text((x0 + 56, y1 - 110), "Reconstructed reading view: the exact", font=font(LATO, 38), fill=DIM)
    d.text((x0 + 56, y1 - 62), "source lines, Markdown as written.", font=font(LATO, 38), fill=DIM)


def fit_image(path, maxw, maxh):
    im = Image.open(path).convert("RGB")
    k = min(maxw / im.width, maxh / im.height)
    return im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)


def plaque_png(lines, box, path):
    """Transparent full frame with a dark label plaque in `box` (x0, y0, x1)."""
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    x0, y0, x1 = box
    f = font(LATO_B, 46)
    lh = int(46 * 1.32)
    for t in lines:
        assert d.textlength(t, font=f) <= x1 - x0 - 60, f"plaque line too long: {t}"
    d.rounded_rectangle([x0, y0, x1, y0 + lh * len(lines) + 40], radius=14, fill=(30, 27, 24, 240))
    for i, t in enumerate(lines):
        d.text((x0 + 30, y0 + 20 + i * lh), t, font=f, fill=(250, 249, 245, 255))
    im.save(path)
    return lh * len(lines) + 40


# ════════════════════════════════════════════════════════════════ board kinds
# each returns (draw_fn(lit_index) -> PIL image, video_region or None)

RIGHT_X0, RIGHT_X1 = 1640, 3640


def k_labels(b, spec, ex):
    rows = [("tested", "in the game, and an automated test checks it (the test file is named)", "36"),
            ("implemented", "in the game and seen by me in a window, but no automated test checks it", "22"),
            ("proposed", "designed in A4, not built", "27"),
            ("pending", "built or not, but waiting on a decision of mine", "0")]

    def draw(lit):
        im, d = frame_base(spec, chip_text="GDD.md · RENDERED FILE")
        excerpt_panel(d, spec, ex)
        y = 300
        for i, (k, meaning, n) in enumerate(rows):
            col, tag = STATUS[k]
            box = (RIGHT_X0, y, RIGHT_X1, y + 290)
            lit_box(d, box, lit == i or lit == 4)
            chip(d, RIGHT_X0 + 50, y + 34, tag, col, size=50)
            text_block(d, (RIGHT_X0 + 50, y + 140), meaning, font(LATO, 50), 1500, lh=1.22, max_lines=2)
            fN = font(SERIF, 170)
            d.text((RIGHT_X1 - 60 - d.textlength(n, font=fN), y + 40), n, font=fN, fill=col)
            y += 320
        box = (RIGHT_X0, y + 10, RIGHT_X1, 1960)
        lit_box(d, box, lit == 5)
        text_block(d, (RIGHT_X0 + 50, y + 40), spec["note"], font(LATO, 46), RIGHT_X1 - RIGHT_X0 - 100, lh=1.25,
                   max_lines=4)
        return im
    return draw, None


def capture_layout(spec, video_box, plaque_y):
    return {"video_box": video_box, "plaque_y": plaque_y}


def k_capture(b, spec, ex):
    """Excerpt left; plaque + video + 'tested by' box right."""
    vb = (RIGHT_X0, 560, RIGHT_X1, 560 + 1125)

    def draw(lit):
        im, d = frame_base(spec, status_key=spec.get("status"))
        if ex:
            excerpt_panel(d, spec, ex)
        else:
            d.rounded_rectangle((200, 290, 1560, 1960), radius=20, fill=PAPER, outline=RULE, width=3)
            d.text((256, 338), "SOURCE", font=font(LATO_B, 42), fill=DIM)
            text_block(d, (256, 410), spec["section"], font(SERIF, 64), 1250, lh=1.12)
            y = 700
            for t in ["Enemies do not think while the start menu is up.",
                      "Pause freezes the decision clock and LOSE_TIME.",
                      "YunqiZ respawns after 2.0 s of game time, never while paused (run 3 fix)."]:
                y = text_block(d, (256, y), "· " + t, font(LATO, 50), 1250, lh=1.28) + 30
        d.rectangle([vb[0] - 6, vb[1] - 6, vb[2] + 5, vb[3] + 5], fill=INK)
        ev = spec.get("evidence", [])
        if ev:
            y0 = vb[3] + 40
            d.rounded_rectangle((RIGHT_X0, y0, RIGHT_X1, 1960), radius=16, fill=PAPER, outline=RULE, width=3)
            label = "TESTED BY" if spec.get("status") == "tested" else "EVIDENCE"
            d.text((RIGHT_X0 + 40, y0 + 26), label, font=font(LATO_B, 40), fill=STATUS["tested"][0])
            y = y0 + 84
            for t in ev:
                y = text_block(d, (RIGHT_X0 + 40, y), t, font(MONO, 42), RIGHT_X1 - RIGHT_X0 - 80, lh=1.25) + 4
            if y > 1960:
                raise ValueError(f"{b['beat_id']}: evidence box overflows")
        return im
    return draw, {"box": vb, "plaque": (RIGHT_X0, 300, RIGHT_X1)}


def k_capture_cards(b, spec, ex):
    vb = (RIGHT_X0, 540, RIGHT_X0 + 1440, 540 + 810)

    def draw(lit):
        im, d = frame_base(spec, status_key="implemented")
        excerpt_panel(d, spec, ex)
        d.rectangle([vb[0] - 6, vb[1] - 6, vb[2] + 5, vb[3] + 5], fill=INK)
        # the four implemented items: 2 x 2 grid under the video
        cw, ch = (RIGHT_X1 - RIGHT_X0 - 30) // 2, 270
        for i, (lab, code) in enumerate(spec["cards"]):
            cx = RIGHT_X0 + (i % 2) * (cw + 30)
            cy = 1400 + (i // 2) * (ch + 24)
            lit_box(d, (cx, cy, cx + cw, cy + ch), lit == i)
            text_block(d, (cx + 46, cy + 30), lab, font(LATO_B, 52), cw - 80, lh=1.15, max_lines=2)
            text_block(d, (cx + 46, cy + 160), code, font(MONO, 38), cw - 80, fill=DIM, lh=1.2, max_lines=2)
        # side note to the right of the video
        nx = vb[2] + 40
        text_block(d, (nx, vb[1] + 10), "In the code and in play.", font(LATO_B, 48), RIGHT_X1 - nx, lh=1.2)
        text_block(d, (nx, vb[1] + 200), "No test reads them (TEST-REPORT section 11).", font(LATO, 46),
                   RIGHT_X1 - nx, lh=1.25)
        return im
    return draw, {"box": vb, "plaque": (RIGHT_X0, 300, RIGHT_X1)}


def k_proposed(b, spec, ex):
    col = STATUS["proposed"][0]
    tcol = STATUS["tested"][0]
    levels = [("1", "Outskirts", "tutorial"), ("2", "Brick Quarter", "BUILT · tested"), ("3", "Rail Yard", ""),
              ("4", "River Bridge", ""), ("5", "Factory Ruins", "Iron Warden")]
    groups = [("Enemies", "light scout · heavy Bulwark · boss Iron Warden (two turrets, artillery, three phases)"),
              ("Pickups, lives, stars", "repair kit, AP shells, smoke, engine boost, armor plate · 3 lives and "
                                        "'Mission failed' · 1–3 stars per level"),
              ("Story", "the river town of Grauwick, briefing cards, a five-stage route")]

    def dashed_rect(d, box, color, w=5, dash=26):
        x0, y0, x1, y1 = box
        for x in range(x0, x1, dash * 2):
            d.line([(x, y0), (min(x + dash, x1), y0)], fill=color, width=w)
            d.line([(x, y1), (min(x + dash, x1), y1)], fill=color, width=w)
        for y in range(y0, y1, dash * 2):
            d.line([(x0, y), (x0, min(y + dash, y1))], fill=color, width=w)
            d.line([(x1, y), (x1, min(y + dash, y1))], fill=color, width=w)

    def draw(lit):
        im, d = frame_base(spec, status_key="proposed")
        excerpt_panel(d, spec, ex)
        d.text((RIGHT_X0, 300), "PROPOSED DIAGRAM · not gameplay, not a map", font=font(LATO_B, 46), fill=col)
        bw, gap, y0 = 360, 50, 400
        for i, (n, name, sub) in enumerate(levels):
            x = RIGHT_X0 + i * (bw + gap)
            box = (x, y0, x + bw, y0 + 330)
            built = n == "2"
            hl = (lit == 0 and not built) or (lit == 3 and built)
            if built:
                d.rounded_rectangle(box, radius=16, fill=LIT if hl else PAPER, outline=tcol, width=8)
            else:
                d.rounded_rectangle(box, radius=16, fill=LIT if hl else STAGE)
                dashed_rect(d, box, TERRA if hl else col)
            d.text((x + 30, y0 + 24), n, font=font(SERIF, 90), fill=tcol if built else col)
            text_block(d, (x + 30, y0 + 140), name, font(LATO_B, 48), bw - 50, lh=1.1, max_lines=2)
            if sub:
                d.text((x + 30, y0 + 262), sub, font=font(LATO_B if built else LATO, 36), fill=tcol if built else DIM)
            if i < 4:
                ax = x + bw + 6
                d.line([(ax, y0 + 165), (ax + gap - 14, y0 + 165)], fill=INK, width=5)
                d.polygon([(ax + gap - 10, y0 + 165), (ax + gap - 26, y0 + 153), (ax + gap - 26, y0 + 177)], fill=INK)
        y = 800
        for i, (g, t) in enumerate(groups):
            box = (RIGHT_X0, y, RIGHT_X1, y + 300)
            hl = lit in (1,) and i == 0 or lit == 2 and i in (1, 2)
            d.rounded_rectangle(box, radius=16, fill=LIT if hl else STAGE)
            dashed_rect(d, box, TERRA if hl else col)
            chip(d, RIGHT_X0 + 40, y + 30, "PROPOSED · NOT BUILT", col, size=38)
            d.text((RIGHT_X0 + 600, y + 34), g, font=font(LATO_B, 54), fill=INK)
            text_block(d, (RIGHT_X0 + 40, y + 140), t, font(LATO, 46), RIGHT_X1 - RIGHT_X0 - 80, lh=1.25, max_lines=2)
            y += 340
        d.text((RIGHT_X0, 1860), "Built: one level (Brick Quarter, 3 medium tanks). Dashed = proposed.",
               font=font(LATO_B, 46), fill=INK)
        return im
    return draw, None


def table(d, x0, y0, x1, header, rows, widths, lit, row_h=200, fs=46, hs=40, tags=None, lit_rows=None):
    """Rows with a lit state. widths: fractions. tags: {col_index: fn(value)->(color, text) for a chip}."""
    cols, x = [], x0 + 40
    for wfr in widths:
        cols.append(x)
        x += int((x1 - x0 - 80) * wfr)
    cols.append(x1 - 40)
    for j, h in enumerate(header):
        d.text((cols[j], y0), h, font=font(LATO_B, hs), fill=DIM)
    y = y0 + int(hs * 1.7)
    for i, r in enumerate(rows):
        hl = (lit == i) if lit_rows is None else (lit in lit_rows.get(i, ()))
        lit_box(d, (x0, y, x1, y + row_h), hl)
        for j, v in enumerate(r):
            cw = cols[j + 1] - cols[j] - 30
            if tags and j in tags:
                c, t = tags[j](v)
                chip(d, cols[j], y + 30, t, c, size=38)
            else:
                fnt = font(LATO_B if j == 0 else LATO, fs)
                text_block(d, (cols[j] + (14 if j == 0 else 0), y + 28), v, fnt, cw - (14 if j == 0 else 0), lh=1.2,
                           max_lines=max(1, (row_h - 30) // int(fs * 1.2)))
        y += row_h + 18
    return y


def k_diff(b, spec, ex):
    def draw(lit):
        im, d = frame_base(spec, chip_text="A4 DESIGN vs THE BUILD")
        excerpt_panel(d, spec, ex)
        table(d, RIGHT_X0, 320, RIGHT_X1, ["", "A4 design", "the build (a10)", "GDD"], spec["rows"],
              [0.22, 0.27, 0.36, 0.15], lit, row_h=420, fs=50)
        return im
    return draw, None


def k_ledger(b, spec, ex):
    def tag(v):          # one neutral colour: the word carries the meaning (not a GDD label colour)
        return INK, v.upper()

    def draw(lit):
        im, d = frame_base(spec, chip_text="PITCH-LEDGER.md · RENDERED FILE")
        table(d, 200, 320, W - 200, ["#", "A8 \"will exist\"", "predicted 16 Dec", "outcome", "what happened"],
              spec["rows"], [0.05, 0.33, 0.14, 0.16, 0.32], lit, row_h=250, fs=52, hs=44, tags={3: tag})
        d.text((200, 1890), "Outcome chips are the ledger's words, not GDD labels.", font=font(LATO, 44), fill=DIM)
        return im
    return draw, None


def k_audit(b, spec, ex):
    def draw(lit):
        im, d = frame_base(spec, chip_text="TEST-REPORT.md · RENDERED FILE")
        excerpt_panel(d, spec, ex)
        table(d, RIGHT_X0, 320, RIGHT_X1, ["measure", "before the fix", "after"], spec["rows"], [0.3, 0.35, 0.35], lit,
              row_h=330, fs=48)
        return im
    return draw, None


def k_loadtable(b, spec, ex):
    def draw(lit):
        im, d = frame_base(spec, chip_text="CHANGE-BRIEF.md §3 · RENDERED FILE")
        excerpt_panel(d, spec, ex)
        y = table(d, RIGHT_X0, 300, RIGHT_X1, ["case", "what happens", "live state", "writes"], spec["rows"],
                  [0.33, 0.27, 0.18, 0.22], lit, row_h=200, fs=46, hs=40)
        y += 10
        cw = (RIGHT_X1 - RIGHT_X0 - 24) // 2
        for i, t in enumerate(spec["rules"]):
            cx = RIGHT_X0 + (i % 2) * (cw + 24)
            cy = y + (i // 2) * 190
            lit_box(d, (cx, cy, cx + cw, cy + 170), lit == 5 + i)
            text_block(d, (cx + 40, cy + 30), t, font(LATO_B, 46), cw - 70, lh=1.2, max_lines=2)
        if y + 2 * 190 > 1975:
            raise ValueError("load table overflows")
        return im
    return draw, None


def k_isolation(b, spec, ex):
    txt = (REEL / "evidence/appdata-backstop.txt").read_text(encoding="utf-8").splitlines()

    def draw(lit):
        im, d = frame_base(spec, chip_text="RENDERED FILES")
        excerpt_panel(d, spec, ex)
        x0, y0, x1, y1 = RIGHT_X0, 300, RIGHT_X1, 1380
        d.rounded_rectangle((x0, y0, x1, y1), radius=20, fill=PANEL)
        d.text((x0 + 50, y0 + 36), "evidence/a10/appdata-backstop.txt", font=font(MONO, 42), fill=PDIM)
        y = y0 + 120
        fm = font(MONO, 40)
        w_at = next(i for i, ln in enumerate(txt) if "with-scratch" in ln)
        for i, ln in enumerate(txt):
            hl = (lit == 0 and i >= w_at) or (lit == 1 and ln.startswith("USER_DATA_DIR"))
            for part in wrap(d, ln, fm, x1 - x0 - 100):
                if hl:
                    d.rectangle([x0 + 30, y - 6, x1 - 30, y + 52], fill=(92, 58, 40))
                d.text((x0 + 50, y), part, font=fm, fill=PTXT)
                y += 58
        box = (RIGHT_X0, 1420, RIGHT_X1, 1960)
        lit_box(d, box, lit == 2)
        d.text((RIGHT_X0 + 50, 1450), "TEST-REPORT.md section 4 · against the real folder", font=font(LATO_B, 42), fill=DIM)
        text_block(d, (RIGHT_X0 + 50, 1530), "test_save_isolation.gd run without the wrapper, then "
                   "scripts/check-real-save.sh <snapshot>:", font(LATO, 46), RIGHT_X1 - RIGHT_X0 - 100, lh=1.25)
        d.text((RIGHT_X0 + 50, 1700), "REAL SAVE FOLDER UNCHANGED", font=font(MONO, 64), fill=STATUS["tested"][0])
        d.text((RIGHT_X0 + 50, 1810), "after runs 1, 2, 2b and 3 (logs/, shader_cache/, vulkan/ ignored)",
               font=font(LATO, 42), fill=DIM)
        return im
    return draw, None


def k_export1(b, spec, ex):
    shot = fit_image(REPO / "evidence/a10/export/01-preset-no-templates.png", RIGHT_X1 - RIGHT_X0, 820)
    logs = [("02-export-pack.log", "export-pack exit=0", 0),
            ("04-export-release-no-templates.log", 'ERROR: Cannot export project with preset "Windows Desktop" due '
             "to configuration errors: … export_templates/4.7.2.stable/windows_debug_x86_64.exe … "
             "windows_release_x86_64.exe · export-release exit=1", 1),
            ("03a / 03b pack listings", "first: 147 files, 13 scenes (8 development scenes) → final: 121 files, "
             "5 scenes (menu, main, ai_cover_yard, two effects)", 2)]

    def draw(lit):
        im, d = frame_base(spec, status_key="implemented")
        excerpt_panel(d, spec, ex)
        d.text((RIGHT_X0, 290), "my editor screenshot, 17 Dec 2026 · no export templates", font=font(LATO_B, 44), fill=INK)
        sx, sy = RIGHT_X0, 360
        d.rectangle([sx - 5, sy - 5, sx + shot.width + 4, sy + shot.height + 4], fill=INK)
        im.paste(shot, (sx, sy))
        y = sy + shot.height + 36
        for path, line, idx in logs:
            hl = lit == idx or (idx == 2 and lit == 3)
            h = 250 if idx == 1 else 190
            lit_box(d, (RIGHT_X0, y, RIGHT_X1, y + h), hl, base=PAPER)
            d.text((RIGHT_X0 + 40, y + 18), "RENDERED FILE · " + path, font=font(LATO_B, 36), fill=DIM)
            text_block(d, (RIGHT_X0 + 40, y + 70), line, font(MONO, 38), RIGHT_X1 - RIGHT_X0 - 80, lh=1.22,
                       max_lines=3 if idx == 1 else 2)
            y += h + 16
        if y > 1990:
            raise ValueError(f"export1 overflows: {y}")
        return im
    return draw, None


def k_export2(b, spec, ex):
    shot = fit_image(REPO / "evidence/a10/export/08-exported-menu-best.png", 1820, 1060)
    sha = (REEL / "evidence/07-build-sha256.txt").read_text(encoding="utf-8").splitlines()

    def draw(lit):
        im, d = frame_base(spec, status_key="implemented")
        x0, y0, x1, y1 = 200, 290, 1820, 1200
        d.rounded_rectangle((x0, y0, x1, y1), radius=20, fill=PANEL, outline=TERRA if lit == 0 else PANEL, width=8)
        d.text((x0 + 50, y0 + 34), "RENDERED FILE · evidence/a10/export/07-build-sha256.txt", font=font(LATO_B, 38),
               fill=PDIM)
        y = y0 + 110
        fm = font(MONO, 40)
        fh = font(MONO, 37)
        for ln in sha:
            if " *" in ln:                      # "<hash> *<file>": the file name, then its hash on one line
                h_, name = ln.split(" *", 1)
                d.text((x0 + 50, y), name, font=font(LATO_B, 44), fill=PTXT)
                d.text((x0 + 50, y + 62), h_, font=fh, fill=PTXT)
                y += 140
            else:
                d.text((x0 + 50, y), ln, font=fm, fill=PTXT)
                y += 70
        d.text((x0 + 50, y + 20), "06-export-release.log: export-release exit=0", font=fm, fill=PTXT)
        d.text((x0 + 50, y + 100), "source 67162a9: git diff to 8780c5d changes", font=font(LATO, 40), fill=PDIM)
        d.text((x0 + 50, y + 150), "no game file (scripts, scenes, assets, project)", font=font(LATO, 40), fill=PDIM)
        box = (200, 1240, 1820, 1960)
        lit_box(d, box, lit == 2)
        d.text((260, 1280), "MY CLAIM", font=font(LATO_B, 44), fill=STATUS["implemented"][0])
        text_block(d, (260, 1350), "Export-ready on my machine only.", font(SERIF, 84), 1500, lh=1.1)
        text_block(d, (260, 1560), "Not run on a second machine. GDD.md line 206 labels the export implemented, "
                   "not tested.", font(LATO, 46), 1500, lh=1.25, max_lines=3)
        sx = RIGHT_X1 - shot.width
        d.text((sx, 290), "my playtest screenshot, 17 Dec 2026", font=font(LATO_B, 44), fill=INK)
        d.text((sx, 350), "the exported release build · Best: 46.32 s", font=font(LATO_B, 44), fill=INK)
        sy = 430
        d.rectangle([sx - 6, sy - 6, sx + shot.width + 5, sy + shot.height + 5], fill=TERRA if lit == 1 else INK)
        im.paste(shot, (sx, sy))
        text_block(d, (sx, sy + shot.height + 40), "Played by me: no (DEBUG) in the title; every layer worked; a new "
                   "best, 46.32 s (EDITOR-VS-EXPORT.md).", font(LATO, 46), shot.width, lh=1.25, max_lines=3)
        return im
    return draw, None


def k_price(b, spec, ex):
    def draw(lit):
        im, d = frame_base(spec, chip_text="PERFORMANCE.md · RENDERED FILE")
        excerpt_panel(d, spec, ex)
        d.text((RIGHT_X0, 310), "ms per enemy per physics tick · worst case · 12 enemies, 3000 ticks, 3 runs",
               font=font(LATO_B, 42), fill=DIM)
        y = table(d, RIGHT_X0, 400, RIGHT_X1, ["build", "three fresh-process runs"], spec["rows"], [0.45, 0.55], 2,
                  row_h=150, fs=50)
        lit_box(d, (RIGHT_X0, y + 20, RIGHT_X1, y + 290), False)
        d.text((RIGHT_X0 + 50, y + 50), "budget 0.05 ms · PASS (33 % of the budget)", font=font(LATO_B, 56),
               fill=STATUS["tested"][0])
        d.text((RIGHT_X0 + 50, y + 150), "A9 control, same day: most of the change since A9 is the machine;",
               font=font(LATO, 46), fill=INK)
        d.text((RIGHT_X0 + 50, y + 212), "A10 adds about 5 %.", font=font(LATO, 46), fill=INK)
        return im
    return draw, None


KINDS = {"labels": k_labels, "capture": k_capture, "capture_cards": k_capture_cards, "proposed": k_proposed,
         "diff": k_diff, "ledger": k_ledger, "audit": k_audit, "loadtable": k_loadtable, "isolation": k_isolation,
         "export1": k_export1, "export2": k_export2, "price": k_price}


# ════════════════════════════════════════════════════════════════ assembly

def states_video(b, draw, n):
    """Board PNG per highlight state, switched at cue times; returns a concat list path."""
    bid = b["beat_id"]
    cues = [(-1.0, -1)] + [(t, i) for t, i in b.get("cue_times", [])]
    entries = []
    for k, (t, idx) in enumerate(cues):
        start = max(0, round(t * FPS)) if k else 0
        end = round(cues[k + 1][0] * FPS) if k + 1 < len(cues) else n
        if end <= start:
            continue
        png = WORK / f"{bid}_s{k}.png"
        draw(idx).save(png)
        entries.append((png, end - start))
    lst = WORK / f"{bid}_states.txt"
    with lst.open("w", encoding="utf-8") as f:
        for png, frames in entries:
            f.write(f"file '{png.as_posix()}'\nduration {frames / FPS:.6f}\n")
        f.write(f"file '{entries[-1][0].as_posix()}'\n")
    return lst, [str(e[0]) for e in entries]


def build(b):
    bid = b["beat_id"]
    spec = b["shot"]["board"]
    n = b["audio_pad"]["frames"]
    ex = None
    if b.get("gdd_excerpt"):
        ex = b["shot"]["remotion"]["props"]["excerpt"]
    draw, video = KINDS[spec["kind"]](b, spec, ex)
    lst, pngs = states_video(b, draw, n)
    out = REEL / f"media/{bid}.mp4"
    info = {"kind": spec["kind"], "frames": n, "states": len(pngs), "cue_times": b.get("cue_times", [])}
    if not video:
        ff(["-f", "concat", "-safe", "0", "-i", str(lst), "-frames:v", str(n), "-r", str(FPS), "-vf",
            "format=yuv420p", "-c:v", "libx264", "-crf", "14", "-preset", "medium", "-tune", "stillimage", str(out)])
        return info
    # capture windows from film 1's takes, scaled into the box, plaques per segment, HELD LAST FRAME after the window
    x0, y0, x1, y1 = video["box"]
    vw, vh = x1 - x0, y1 - y0
    segs = spec["segments"]
    inputs = ["-f", "concat", "-safe", "0", "-i", str(lst)]
    chain, labels, t_frames, audio_parts = [], [], 0, []
    for i, sg in enumerate(segs):
        src = FILM1 / f"capture/{sg['take']}.avi"
        nf = sg["end"] - sg["start"]
        inputs += ["-ss", f"{sg['start'] / FPS:.6f}", "-i", str(src)]
        chain.append(f"[{i + 1}:v]trim=end_frame={nf},setpts=PTS-STARTPTS,fps={FPS},scale={vw}:{vh}:flags=lanczos[c{i}]")
        labels.append((t_frames, t_frames + nf, sg))
        audio_parts.append((src, sg["start"], nf))
        t_frames += nf
    avail = min(t_frames, n)
    hold = n - avail
    cat = "".join(f"[c{i}]" for i in range(len(segs)))
    chain.append(f"{cat}concat=n={len(segs)}:v=1:a=0[cv]" if len(segs) > 1 else "[c0]null[cv]")
    chain.append(f"[cv]trim=end_frame={avail},tpad=stop_mode=clone:stop={hold}[cvh]" if hold else
                 f"[cv]trim=end_frame={avail}[cvh]")
    chain.append(f"[0:v]fps={FPS},trim=end_frame={n}[bg]")      # the stills stream at 30 fps, n frames
    chain.append(f"[bg][cvh]overlay={x0}:{y0}:shortest=0:eof_action=pass[v0]")
    last, k = "v0", len(segs) + 1
    take_line = CAP_LINE = None
    for i, (a, e, sg) in enumerate(labels):
        head = ("film 1 take '%s' · REAL CAPTURE" % sg["take"])
        lines = [head + " · revision 8780c5d", "scripted input — not a playtest", sg["label"]]
        if i:
            lines[0] = head + " · take continues · 8780c5d"
        png = WORK / f"{bid}_plq{i}.png"
        plaque_png(lines, video["plaque"], png)
        end = min(e, avail) if i < len(labels) - 1 or not hold else avail
        inputs += ["-i", str(png)]
        chain.append(f"[{last}][{k}:v]overlay=0:0:enable='between(t\\,{a / FPS:.4f}\\,{(end - 0.5) / FPS:.4f})'[v{k}]")
        last, k = f"v{k}", k + 1
    if hold:
        a, e, sg = labels[-1]
        lines = [("film 1 take '%s' · REAL CAPTURE · revision 8780c5d" % sg["take"]),
                 "scripted input — not a playtest", "HELD LAST FRAME"]
        png = WORK / f"{bid}_plq_hold.png"
        plaque_png(lines, video["plaque"], png)
        inputs += ["-i", str(png)]
        chain.append(f"[{last}][{k}:v]overlay=0:0:enable='gte(t\\,{(avail - 0.5) / FPS:.4f})'[v{k}]")
        last, k = f"v{k}", k + 1
    ff(inputs + ["-filter_complex", ";".join(chain), "-map", f"[{last}]", "-frames:v", str(n), "-an", "-r", str(FPS),
                 "-c:v", "libx264", "-crf", "14", "-preset", "medium", "-pix_fmt", "yuv420p", str(out)])
    # the takes' own sound for the same frames, silence on the hold
    if b.get("game_audio_wanted"):
        ain, achain = [], []
        for i, (src, st, nf) in enumerate(audio_parts):
            ain += ["-ss", f"{st / FPS:.6f}", "-i", str(src)]
            achain.append(f"[{i}:a]atrim=duration={nf / FPS:.6f},asetpts=PTS-STARTPTS,aresample=48000[a{i}]")
        cat = "".join(f"[a{i}]" for i in range(len(audio_parts)))
        achain.append(f"{cat}concat=n={len(audio_parts)}:v=0:a=1,atrim=duration={avail / FPS:.6f},"
                      f"apad=whole_dur={n / FPS:.6f}[ga]")
        ff(ain + ["-filter_complex", ";".join(achain), "-map", "[ga]", "-ac", "2", "-c:a", "pcm_s16le",
                  str(REEL / f"mp3/game/{bid}.wav")])
    info.update({"segments": segs, "held_frames": hold, "window_frames": avail,
                 "plaques": "film 1 take · REAL CAPTURE · revision 8780c5d · scripted input — not a playtest"
                            + (" · HELD LAST FRAME on the hold" if hold else "")})
    return info


def mix(b):
    """Padded narration (from the untouched TTS) + the take's own sound for the same frames at GAME_GAIN."""
    bid = b["beat_id"]
    g = REEL / f"mp3/game/{bid}.wav"
    if not b.get("game_audio_wanted") or not g.exists():
        return None
    pad = b["audio_pad"]
    total = pad["frames"] / FPS
    out = REEL / b["audio_file"]
    tmp = out.with_suffix(".mix.mp3")
    ff(["-i", str(REEL / pad["raw"]), "-i", str(g), "-filter_complex",
        f"[0:a]aresample=48000,adelay={int(round(pad['lead_s'] * 1000))}:all=1,apad,atrim=0:{total:.6f}[n];"
        f"[1:a]aresample=48000,volume={GAME_GAIN},atrim=0:{total:.6f}[g];"
        f"[n][g]amix=inputs=2:duration=first:normalize=0,atrim=0:{total:.6f}[m]",
        "-map", "[m]", "-ar", "48000", "-ac", "2", "-c:a", "libmp3lame", "-b:a", "192k", str(tmp)])
    tmp.replace(out)
    return {"stem": f"mp3/game/{bid}.wav", "gain": GAME_GAIN,
            "method": "ffmpeg amix (normalize=0) of the padded TTS and the take's own audio for the same frames"}


def main(argv):
    only = set(argv)
    sp = REEL / "beat_sheet.json"
    S = sheet()
    cp = REEL / "clips.json"
    clips = json.loads(cp.read_text(encoding="utf-8")) if cp.exists() else {}
    for b in S["beats"]:
        if b.get("kind") != "board" or (only and b["beat_id"] not in only):
            continue
        info = build(b)
        got = probe_frames(REEL / f"media/{b['beat_id']}.mp4")
        ok = got == b["audio_pad"]["frames"]
        print(f"{b['beat_id']}: {info['kind']} {got} frames (want {b['audio_pad']['frames']})", "OK" if ok else "MISMATCH")
        if not ok:
            sys.exit(2)
        ga = mix(b)
        if ga:
            b["game_audio"] = ga
        clips[b["beat_id"]] = info
    sp.write_text(json.dumps(S, ensure_ascii=False, indent=1), encoding="utf-8")
    cp.write_text(json.dumps(clips, indent=1, ensure_ascii=False), encoding="utf-8")


if __name__ == "__main__":
    main(sys.argv[1:])
