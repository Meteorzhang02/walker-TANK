"""Build media/<beat>.mp4 for walker-tank-a9-fsm (film tooling): gameplay captures, code excerpts, rendered logs.

CAPTURES. capture/<take>.avi are Godot 4.7.2 Movie Maker takes (native 3840x2160, 30 fps, MJPEG q0.95) of the real
scenes on git-archive scratch copies, driven by scripts/film_driver.gd (see CAPTURE.md). A beat uses one window of
one take (B12: two takes, in order): frames in order, at normal speed, never retimed, reordered or retouched. Every
frame carries a label plaque (REAL CAPTURE, input method, revision; REPLAY when a later beat re-uses a take; HELD
LAST FRAME if the narration outlasts the take). The window is chosen from the take's own event log
(capture/<take>-inputs.jsonl, frame = Engine.get_frames_drawn() = movie frame) so that the event a sentence names
is on screen when it is spoken. A window longer than its narration sets the beat's "min_frames": the narration is
padded with silence (pad_audio.py) so the whole action plays. Game audio muted; the narration is the only sound.

PANELS. Code excerpts are exact lines of scripts/ai/enemy_fsm.gd at bb15755 (read from the git-archive copy), and
log/terminal pages are the real text of logs/ files or of my own runs (evidence/terminal/). They are drawn by this
script (Pillow, PT Mono) on a dark panel, labelled SOURCE EXCERPT / RENDERED LOG / RENDERED TERMINAL LOG, never
presented as screenshots. Highlights move on the spoken phrase.

Run: python scripts/make_media.py [--plan] [B07 B12 ...]   (--plan: print windows + min_frames, write them to the sheet)
"""
import json, math, subprocess, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

REEL = Path(__file__).resolve().parents[1]
GAME = REEL / "_scratch/src-bb15755"
WORK = REEL / "_scratch/media_work"
WORK.mkdir(parents=True, exist_ok=True)
(REEL / "media").mkdir(exist_ok=True)
FONTS = Path("D:/CSYE7270/brutalist.art/runtime/fonts")
LATO_B = str(FONTS / "Lato/static/Lato-Bold.ttf")
LATO = str(FONTS / "Lato/static/Lato-Regular.ttf")
MONO = str(FONTS / "PT_Mono/PTMono-Regular.ttf")
W, H, FPS = 3840, 2160, 30
STAGE, INK, TERRA = (242, 240, 233), (61, 57, 41), (217, 119, 87)
PANEL, PANEL_HI = (30, 27, 24), (47, 44, 39)    # highlight band within Gate V's 28/channel ink tolerance
TXT, TXT_DIM, TXT_NUM = (250, 249, 245), (226, 222, 212), (206, 200, 188)
ADD_BG, DEL_BG = (32, 46, 33), (47, 30, 28)      # subtle: within the ink tolerance
REV = "bb15755"


def sheet():
    return json.loads((REEL / "beat_sheet.json").read_text(encoding="utf-8"))


def beat(bid):
    return next(b for b in sheet()["beats"] if b["beat_id"] == bid)


def nframes_audio(bid):
    b = beat(bid)
    return math.ceil((b["audio_pad"]["lead_s"] + b["tts_duration_s"] + 0.45) * FPS - 1e-9)


def phrase_t(bid, phrase):
    """Seconds into the padded beat at which `phrase` starts (character share of the measured TTS)."""
    b = beat(bid)
    n = b["narration_text"]
    return b["audio_pad"]["lead_s"] + b["tts_duration_s"] * n.index(phrase) / len(n)


def ff(args):
    subprocess.run(["ffmpeg", "-v", "error", "-y"] + args, check=True)


def probe_frames(p):
    return int(subprocess.run(["ffprobe", "-v", "error", "-count_frames", "-select_streams", "v:0", "-show_entries",
                               "stream=nb_read_frames", "-of", "csv=p=0", str(p)], capture_output=True, text=True,
                              check=True).stdout.strip())


# ════════════════════════════════════════════════════════════════ captures

TAKE_LABEL = {
    "a8": ["REAL CAPTURE · scripted input", "tag a8 (13f70c2) · before the FSM"],
    "s1": ["REAL CAPTURE · scripted input", f"revision {REV} · scenes/main.tscn · F3 on"],
    "s2": ["REAL CAPTURE · scripted input", f"revision {REV} · ai_cover_yard.tscn · F3 on"],
    "stuck_before": ["REAL CAPTURE · no input after setup", "commit c1606ca · before the fix",
                     "start positions as test_ai_r11_unstick.gd"],
    "stuck_after": ["REAL CAPTURE · no input after setup", f"revision {REV} · after the fix",
                    "start positions as test_ai_r11_unstick.gd"],
    "hyst": ["REAL CAPTURE · scripted input", f"revision {REV} · F3 on",
             "start positions as test_ai_f2_hysteresis.gd"],
}


def events(take):
    p = REEL / f"capture/{take}-inputs.jsonl"
    return [json.loads(l) for l in p.read_text(encoding="utf-8").splitlines() if l.strip()]


def take_frames(take):
    return probe_frames(REEL / f"capture/{take}.avi")


def first(evs, **kw):
    for e in evs:
        if all(e.get(k) == v for k, v in kw.items()):
            return e
    raise KeyError(kw)


def plaque(lines, path, size=60):
    f = ImageFont.truetype(LATO_B, size)
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    lh = int(size * 1.3)
    bw = max(int(max(d.textlength(t, font=f) for t in lines)) + 2 * 44, int(W * 0.30) - 60)
    bh = lh * len(lines) + 2 * 26
    x, y = W - bw - 60, 60
    d.rounded_rectangle([x, y, x + bw, y + bh], radius=22, fill=(30, 27, 24, 230))
    for i, t in enumerate(lines):
        d.text((x + 44, y + 26 + i * lh), t, font=f, fill=(250, 249, 245, 255))
    im.save(path)
    return path


def window(take, start, n, out, lines, hold_lines=None):
    """Frames [start, start+n) of capture/<take>.avi with the plaque burned in. If the take ends first, its last
    frame is held, and from then on the plaque adds HELD LAST FRAME."""
    total = take_frames(take)
    avail = max(0, min(n, total - start))
    hold = n - avail
    lab = plaque(lines, WORK / f"{out.stem}_plaque.png")
    src = REEL / f"capture/{take}.avi"
    vf = f"select='between(n\\,{start}\\,{start + avail - 1})',setpts=N/{FPS}/TB"
    if hold:
        vf += f",tpad=stop_mode=clone:stop={hold}"
    chain = f"[0:v]{vf}[v0];[v0][1:v]overlay=0:0[v1]"
    inputs = ["-i", str(src), "-i", str(lab)]
    last = "v1"
    if hold:
        lab2 = plaque(lines + ["HELD LAST FRAME"], WORK / f"{out.stem}_plaque_hold.png")
        inputs += ["-i", str(lab2)]
        chain += f";[v1][2:v]overlay=0:0:enable='gte(n\\,{avail})'[v2]"
        last = "v2"
    ff(inputs + ["-filter_complex", chain, "-map", f"[{last}]", "-frames:v", str(n), "-an", "-r", str(FPS),
                 "-c:v", "libx264", "-crf", "12", "-preset", "medium", "-pix_fmt", "yuv420p", str(out)])
    return {"take": take, "start_frame": start, "frames": n, "held_frames": hold, "label": lines}


def concat(parts, out):
    lst = WORK / f"{out.stem}_concat.txt"
    lst.write_text("".join(f"file '{p.as_posix()}'\n" for p in parts), encoding="utf-8")
    ff(["-f", "concat", "-safe", "0", "-i", str(lst), "-c", "copy", str(out)])


def take_ok(take):
    try:
        return any(e["ev"] == "assert_end" and e.get("ok") for e in events(take))
    except FileNotFoundError:
        return False


def plan_captures():
    P = _plan_captures()
    need = {"B07": ["a8"], "B08": ["s1"], "B09": ["s1"], "B10": ["s2"], "B11": ["s2"], "B12": ["stuck_before", "stuck_after"],
            "B15": ["s2"], "B21": ["s2"], "B23": ["stuck_after"], "B17": ["hyst"]}
    return {k: v for k, v in P.items() if all(take_ok(t) for t in need[k])}


def _safe(fn):
    try:
        return fn()
    except (StopIteration, KeyError, FileNotFoundError, subprocess.CalledProcessError, ValueError):
        return None


def _plan_captures():
    """{beat: [(take, start, length, extra label lines)]} from the takes' event logs. A window covers the action the
    sentence names, starts so the named event is on screen as it is spoken, and is at least as long as the narration
    (pad_audio.py pads the narration with silence when the action is longer)."""
    P = {}
    A = nframes_audio
    if take_ok("a8"):
        # window = the take's last A frames: the turret-through-the-wall moments (a8_aim, los false) are late in it
        n7 = take_frames("a8")
        P["B07"] = [("a8", max(0, n7 - A("B07")), min(n7, A("B07")), [])]
    if take_ok("s1"):
        _plan_s1(P, A)
    _plan_rest(P, A)
    return P


def _plan_s1(P, A):
    ev = events("s1")
    star = first(ev, ev="notice")["enemy"]
    notice = first(ev, ev="notice")["frame"]
    hide = first(ev, ev="phase_start", phase="hide")["frame"]
    patrol = next(e["frame"] for e in ev if e["ev"] == "state" and e.get("enemy") == star and e["state"] == "PATROL"
                  and e["frame"] > hide)
    end1 = take_frames("s1")
    s = max(0, notice - round((phrase_t("B08", "patrol becomes") - 0.6) * FPS))
    P["B08"] = [("s1", s, max(hide - s, A("B08")), [])]
    b08_end = s + P["B08"][0][2]
    P["B09"] = [("s1", b08_end, max(A("B09"), min(end1, patrol + 2 * FPS) - b08_end), ["take continues from B08"])]


def _plan_rest(P, A):
    ev = events("s2")
    hits = [e for e in ev if e["ev"] == "enemy_health" and e["hp"] < 75]
    tc = next(e for e in ev if e["ev"] == "state" and e["state"] == "TAKE_COVER")["frame"]
    brk = first(ev, ev="phase_start", phase="break")["frame"]
    broken = first(ev, ev="cover_stage", stage=2)["frame"]
    end2 = take_frames("s2")
    s = max(0, hits[0]["frame"] - round((phrase_t("B10", "hits the tank") - 0.4) * FPS))
    P["B10"] = [("s2", s, max(brk - s, A("B10")), [])]
    b10_end = s + P["B10"][0][2]
    P["B11"] = [("s2", b10_end, max(A("B11"), min(end2, broken + 3 * FPS) - b10_end), ["take continues from B10"])]
    # B12: c1606ca stuck, then bb15755 detour, each from its take's start; split at "After the fix", before the old
    # take's own shells break the wall (cover_stage 2), after which that tank is free.
    cut = round((phrase_t("B12", "After the fix") - 0.3) * FPS)
    freed = first(events("stuck_before"), ev="cover_stage", stage=2)["frame"]
    if cut >= freed:
        raise SystemExit(f"B12: cut {cut} >= wall broken at {freed}; shorten the first half")
    evA = events("stuck_after")
    att = next(e["frame"] for e in evA if e["ev"] == "state" and e["state"] == "ATTACK")
    P["B12"] = [("stuck_before", 0, cut, []), ("stuck_after", 0, max(A("B12") - cut, att + 2 * FPS), [])]
    # replays
    P["B15"] = [("s2", max(0, tc - FPS), A("B15") + FPS, ["REPLAY of B10's take"])]
    arr = first(ev, ev="arrived")["frame"]
    P["B21"] = [("s2", max(0, arr - 2 * FPS), A("B21") + FPS, ["REPLAY of B10's take"])]
    P["B23"] = [("stuck_after", 0, max(A("B23"), att + FPS), ["REPLAY of B12's take"])]
    P["B17"] = [("hyst", 0, max(A("B17"), min(take_frames("hyst"), A("B17") + FPS)), [])]


def build_capture(bid, spec, clips):
    out = REEL / f"media/{bid}.mp4"
    parts, rec = [], []
    for i, (take, start, n, extra) in enumerate(spec):
        lines = TAKE_LABEL[take] + extra
        p = WORK / f"{bid}_{i}.mp4" if len(spec) > 1 else out
        rec.append(window(take, start, n, p, lines))
        parts.append(p)
    if len(spec) > 1:
        concat(parts, out)
    clips[bid] = rec


# ════════════════════════════════════════════════════════════════ panels

def src_lines(path, ranges):
    """[(number or None, text)] from the git-archive copy; None = a gap marker."""
    text = (GAME / path).read_text(encoding="utf-8").splitlines()
    out = []
    for k, (a, b) in enumerate(ranges):
        if k:
            out.append((None, "…"))
        for n in range(a, b + 1):
            out.append((n, text[n - 1].replace("\t", "    ")))
    return out


def file_lines(path, keep=None, drop_prefix=("exit=",)):
    rows = []
    for t in (REEL / path).read_text(encoding="utf-8").splitlines():
        if any(t.startswith(p) for p in drop_prefix):
            continue
        if keep and not keep(t):
            continue
        rows.append((None, t.replace("\t", "    ")))
    return rows


def wrap(t, maxc):
    if len(t) <= maxc:
        return [t]
    out, cur = [], t
    ind = len(t) - len(t.lstrip(" ")) + 4
    while len(cur) > maxc:
        cut = cur.rfind(" ", int(maxc * 0.5), maxc)
        if cut <= 0:
            cut = maxc
        out.append(cur[:cut])
        cur = " " * ind + cur[cut:].lstrip(" ")
    out.append(cur)
    return out


def render_panel(label, rows, hi, path, size=50, kinds=None, numbers=True):
    """rows: [(lineno|None, text)]; hi: set of row indexes highlighted; kinds: {row: 'add'|'del'|'head'}."""
    im = Image.new("RGB", (W, H), STAGE)
    d = ImageDraw.Draw(im)
    fl = ImageFont.truetype(LATO_B, 62)
    d.text((240, 150), label, font=fl, fill=INK)
    x0, y0, x1, y1 = 230, 330, W - 230, H - 190
    d.rounded_rectangle([x0, y0, x1, y1], radius=30, fill=PANEL)
    fm = ImageFont.truetype(MONO, size)
    cw = d.textlength("M", font=fm)
    lh = int(size * 1.42)
    gut = int(cw * 5) if numbers else 0
    maxc = int((x1 - x0 - 120 - gut) / cw)
    y = y0 + 60
    kinds = kinds or {}
    for i, (n, t) in enumerate(rows):
        segs = wrap(t, maxc)
        hgt = lh * len(segs)
        k = kinds.get(i)
        if k in ("add", "del"):
            d.rectangle([x0 + 20, y - 8, x1 - 20, y + hgt - 8], fill=ADD_BG if k == "add" else DEL_BG)
        if i in hi:
            d.rectangle([x0 + 20, y - 8, x1 - 20, y + hgt - 8], fill=PANEL_HI if k not in ("add", "del") else
                        (ADD_BG if k == "add" else DEL_BG))
            d.rectangle([x0 + 20, y - 8, x0 + 34, y + hgt - 8], fill=TERRA)
        if numbers and n is not None:
            s = str(n)
            d.text((x0 + 60 + gut - cw - d.textlength(s, font=fm), y), s, font=fm, fill=TXT_NUM, stroke_width=1, stroke_fill=TXT_NUM)
        col = TXT if (i in hi or k == "head") else TXT_DIM
        for j, sg in enumerate(segs):
            d.text((x0 + 60 + gut, y + j * lh), sg, font=fm, fill=col, stroke_width=1, stroke_fill=col)
        y += hgt
        if y > y1 - lh:
            raise SystemExit(f"panel overflow: {path.name} ({label})")
    im.save(path)


def build_panel(bid, label, rows, steps, size=50, kinds=None, numbers=True, reveal=None):
    """steps: [(phrase or None, set(rows highlighted))]; reveal: [(phrase or None, rows visible count)]"""
    n = nframes_audio(bid)
    b = beat(bid)
    if b.get("audio_pad"):
        n = b["audio_pad"]["frames"]
    marks = sorted({0} | {round(max(0.0, phrase_t(bid, ph) - 0.25) * FPS) for ph, _ in steps if ph} |
                   {round(max(0.0, phrase_t(bid, ph) - 0.25) * FPS) for ph, _ in (reveal or []) if ph})
    marks = [m for m in marks if m < n]
    lst, prev = [], None
    for i, m in enumerate(marks):
        t = m / FPS
        hi = set()
        for ph, rs in steps:
            if ph is None or phrase_t(bid, ph) - 0.25 <= t + 0.6 / FPS:
                hi = set(rs)
        vis = len(rows)
        if reveal:
            vis = 0
            for ph, k in reveal:
                if ph is None or phrase_t(bid, ph) - 0.25 <= t + 0.6 / FPS:
                    vis = k
        png = WORK / f"{bid}_{i}.png"
        render_panel(label, rows[:vis], {h for h in hi if h < vis}, png, size, kinds, numbers)
        end = marks[i + 1] if i + 1 < len(marks) else n
        lst.append((png, end - m))
    txt = WORK / f"{bid}_panel.txt"
    body = "".join(f"file '{p.as_posix()}'\nduration {k / FPS:.6f}\n" for p, k in lst) + f"file '{lst[-1][0].as_posix()}'\n"
    txt.write_text(body, encoding="utf-8")
    ff(["-f", "concat", "-safe", "0", "-i", str(txt), "-vf", f"fps={FPS},format=yuv420p", "-frames:v", str(n),
        "-c:v", "libx264", "-crf", "14", "-preset", "medium", "-tune", "stillimage", str(REEL / f"media/{bid}.mp4")])
    return {"panel": label, "steps": [[ph, sorted(rs)] for ph, rs in steps], "frames": n}


FSM = "scripts/ai/enemy_fsm.gd"


def panels():
    P = {}
    rows = src_lines(FSM, [(120, 132)])
    idx = {n: i for i, (n, _) in enumerate(rows)}
    P["B14"] = dict(label=f"SOURCE EXCERPT · {FSM} · lines 120–132 · revision {REV}", rows=rows, size=56,
                    steps=[(None, {idx[120]}), ("Hurt, with", {idx[123], idx[124]}), ("Seen, and in", {idx[125], idx[126]}),
                           ("Seen, or lost", {idx[129], idx[130]}), ("Otherwise", {idx[131], idx[132]})])
    rows = src_lines(FSM, [(21, 24), (112, 113), (121, 121)])
    idx = {n: i for i, (n, _) in enumerate(rows) if n}
    P["B16"] = dict(label=f"SOURCE EXCERPT · {FSM} · lines 21–24, 112–113, 121 · revision {REV}", rows=rows, size=58,
                    steps=[(None, set()), ("enters attack", {idx[21]}), ("leaves only", {idx[22], idx[121]}),
                           ("Sight works", {idx[23], idx[24], idx[113]})])
    rows = src_lines(FSM, [(92, 101)])
    idx = {n: i for i, (n, _) in enumerate(rows)}
    P["B18"] = dict(label=f"SOURCE EXCERPT · {FSM} · lines 92–101 · revision {REV}", rows=rows, size=58,
                    steps=[(None, set()), ("add the physics", {idx[97]}), ("while a tenth", {idx[98]}),
                           ("subtract it", {idx[99]}), ("and decide", {idx[100]}), ("Subtracting keeps", {idx[99]})])
    rows = src_lines(FSM, [(158, 170)])
    idx = {n: i for i, (n, _) in enumerate(rows)}
    P["B20"] = dict(label=f"SOURCE EXCERPT · {FSM} · lines 158–170 · revision {REV}", rows=rows, size=58,
                    steps=[(None, set()), ("is one line", {idx[170]})])
    rows = src_lines(FSM, [(199, 204), (140, 152)])
    idx = {n: i for i, (n, _) in enumerate(rows) if n}
    P["B22"] = dict(label=f"SOURCE EXCERPT · {FSM} · lines 199–204, 140–152 · revision {REV}", rows=rows, size=46,
                    steps=[(None, set()), ("A tank is blocked", {idx[n] for n in range(199, 205)}),
                           ("Blocked in chase", {idx[n] for n in range(144, 148)}),
                           ("Blocked in patrol", {idx[151], idx[152]})])
    # B13: the R11 logs
    before = [t for t in (REEL / "../../logs/r11_before_fix_60fps.log").resolve().read_text(encoding="utf-8").splitlines()
              if t.startswith("FAIL  R11 yard CHASE: R11") or t.startswith("RESULT")]
    after = [t for t in (REEL / "../../logs/game_test_ai_r11_unstick_60fps.log").resolve().read_text(encoding="utf-8").splitlines()
             if t.startswith("PASS  R11 yard CHASE: R11") or t.startswith("RESULT")]
    rows = ([(None, "# before the fix (c1606ca code) · logs/r11_before_fix_60fps.log")] + [(None, t) for t in before] +
            [(None, ""), (None, "# after the fix (bb15755) · logs/game_test_ai_r11_unstick_60fps.log")] + [(None, t) for t in after])
    P["B13"] = dict(label="RENDERED LOG · tests/test_ai_r11_unstick.gd at 60 fps · real log text, not a screenshot",
                    rows=rows, numbers=False, size=46, kinds={0: "head", 4: "head"},
                    steps=[(None, set()), ("it failed", {1}), ("After the fix", {5})],
                    reveal=[(None, 3), ("After the fix", len(rows))])
    # Try
    setup = file_lines("evidence/terminal/setup.txt")
    fail = file_lines("evidence/terminal/e1_starter_fail.txt", keep=lambda t: t.strip() != "")
    cmd = [(None, "$ GODOT_PROJECT=teach/starter bash scripts/run-test.sh check_e1_can_see.gd 60")]
    rows = setup + cmd + fail
    k_fail = next(i for i, (_, t) in enumerate(rows) if t.startswith("FAIL"))
    P["B24"] = dict(label=f"RENDERED TERMINAL LOG · my run, 2026-12-10 · git-archive copy of {REV} (not a clone)",
                    rows=rows, numbers=False, size=44,
                    steps=[(None, set()), ("Then run E1", {len(setup)}), ("It fails", {k_fail, len(rows) - 1}),
                           ("the message tells", {k_fail + 1})],
                    reveal=[(None, len(setup)), ("Then run E1", len(setup) + 1), ("It fails", len(rows))])
    drows, kinds = [], {}
    for t in (REEL / "evidence/terminal/e1_fix.diff").read_text(encoding="utf-8").splitlines():
        t = t.replace("\t", "    ")
        if t.startswith("+") and not t.startswith("+++"):
            kinds[len(drows)] = "add"
        elif t.startswith("-") and not t.startswith("---"):
            kinds[len(drows)] = "del"
        drows.append((None, t))
    adds = [i for i, k in kinds.items() if k == "add"]
    P["B25"] = dict(label="MY EDIT · teach/starter/scripts/enemy_teach.gd · diff of the scratch copy, before and after",
                    rows=drows, numbers=False, size=42, kinds=kinds,
                    steps=[(None, set()), ("Distance first", {adds[0], adds[1]}), ("Then one ray", {adds[2], adds[3]}),
                           ("Then compare", {adds[4]})])
    rows = cmd + file_lines("evidence/terminal/e1_fixed_pass.txt", keep=lambda t: t.strip() != "")
    k_res = len(rows) - 1
    P["B26"] = dict(label="RENDERED TERMINAL LOG · my run after the edit, 2026-12-10", rows=rows, numbers=False, size=46,
                    steps=[(None, set()), ("Result: pass", {k_res}), ("Seen in the open", {k_res - 4, k_res - 2, k_res - 1})],
                    reveal=[(None, 1), ("Result: pass", len(rows))])
    rows = file_lines("evidence/terminal/challenge.txt", keep=lambda t: t.strip() != "")
    k17 = next(i for i, (_, t) in enumerate(rows) if "mean interval" in t)
    P["B27"] = dict(label=f"RENDERED TERMINAL LOG · my run of the Challenge, 2026-12-10 · teach/solution at {REV}",
                    rows=rows, numbers=False, size=46,
                    steps=[(None, set()), ("it prints", {k17}), ("Change it to", {k17})],
                    reveal=[(None, 1), ("it prints", len(rows))])
    return P


def main(argv):
    only = {a for a in argv if not a.startswith("--")}
    cp = REEL / "clips.json"
    clips = json.loads(cp.read_text(encoding="utf-8")) if cp.exists() else {}
    if "--plan" in argv:
        plan = plan_captures()
        sp = REEL / "beat_sheet.json"
        S = json.loads(sp.read_text(encoding="utf-8"))
        for b in S["beats"]:
            if b["beat_id"] in plan:
                b["min_frames"] = sum(n for _, _, n, _ in plan[b["beat_id"]])
                print(b["beat_id"], plan[b["beat_id"]], "min_frames", b["min_frames"], "narration", nframes_audio(b["beat_id"]))
        sp.write_text(json.dumps(S, ensure_ascii=False, indent=1), encoding="utf-8")
        return
    CAP = {"B07", "B08", "B09", "B10", "B11", "B12", "B15", "B17", "B21", "B23"}
    plan = plan_captures() if (not only or only & CAP) else {}
    for bid, spec in plan.items():
        if only and bid not in only:
            continue
        want = beat(bid)["audio_pad"]["frames"]
        tot = sum(n for _, _, n, _ in spec)
        if tot != want:
            # the audio was padded to min_frames; a window shorter than the audio is extended (held if the take ends)
            take, start, n, extra = spec[-1]
            spec[-1] = (take, start, n + want - tot, extra)
        build_capture(bid, spec, clips)
        got = probe_frames(REEL / f"media/{bid}.mp4")
        print(f"{bid}: {got} frames (want {want})", "OK" if got == want else "MISMATCH")
        if got != want:
            sys.exit(2)
    for bid, spec in panels().items():
        if only and bid not in only:
            continue
        clips[bid] = build_panel(bid, spec["label"], spec["rows"], spec["steps"], spec.get("size", 50),
                                 spec.get("kinds"), spec.get("numbers", True), spec.get("reveal"))
        want = beat(bid)["audio_pad"]["frames"]
        got = probe_frames(REEL / f"media/{bid}.mp4")
        print(f"{bid}: {got} frames (want {want})", "OK" if got == want else "MISMATCH")
        if got != want:
            sys.exit(2)
    clips["_note"] = "capture windows: take frame numbers (30 fps movie frames); panels: highlight steps by phrase"
    cp.write_text(json.dumps(clips, indent=1, ensure_ascii=False), encoding="utf-8")


if __name__ == "__main__":
    main(sys.argv[1:])
