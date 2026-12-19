"""Build media/<beat>.mp4 (and the game-audio stems) for walker-tank-a10-walkthrough (film tooling).

CAPTURES. capture/round.avi and capture/relaunch.avi are Godot 4.7.2 Movie Maker takes (native 3840x2160, 30 fps,
MJPEG q0.9, PCM audio) of the real game at 8780c5d on a git-archive scratch copy, driven by scripts/film_driver.gd
(keyboard and mouse events only; see CAPTURE.md). A beat uses one window of one take: frames in order, at normal
speed, never retimed, reordered or retouched. Every frame carries a label plaque (REAL CAPTURE, scripted input — not
a playtest, revision 8780c5d; "take continues" after a cut; EXCERPT for the layer beats, which re-use frames of the
same take; HELD LAST FRAME if the narration outlasts the window and the take). Windows come from the take's own event
log (scripts/facts.py), so the event a sentence names is on screen when it is spoken. A window longer than its
narration sets the beat's "min_frames": the narration is padded with silence (pad_audio.py) so the whole action plays.

GAME AUDIO. The take's own sound for exactly the same frames is cut to mp3/game/<beat>.wav (silence on held frames);
scripts/mix_audio.py lays it under the narration at a low level. Nothing else is added: no music, no effects.

STILLS. My own screenshots (evidence/a10/...) are shown whole on the cream stage, labelled "my playtest screenshot,
<date>"; the save file is rendered from its real bytes on a dark panel, labelled RENDERED FILE.

Run: python scripts/make_media.py [--plan] [B02 B10 ...]   (--plan: windows + min_frames into the sheet, no render)
"""
import json, math, subprocess, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, str(Path(__file__).resolve().parent))
from facts import facts, events  # noqa: E402

REEL = Path(__file__).resolve().parents[1]
REPO = REEL.parents[1]
WORK = REEL / "_scratch/media_work"
WORK.mkdir(parents=True, exist_ok=True)
(REEL / "media").mkdir(exist_ok=True)
(REEL / "mp3/game").mkdir(parents=True, exist_ok=True)
FONTS = Path("D:/CSYE7270/brutalist.art/runtime/fonts")
LATO_B = str(FONTS / "Lato/static/Lato-Bold.ttf")
MONO = str(FONTS / "PT_Mono/PTMono-Regular.ttf")
W, H, FPS = 3840, 2160, 30
STAGE, INK, TERRA = (242, 240, 233), (61, 57, 41), (217, 119, 87)
PANEL, TXT, TXT_DIM = (30, 27, 24), (250, 249, 245), (226, 222, 212)
REV = "8780c5d"
L1 = "REAL CAPTURE · scripted input — not a playtest"
TAKE_LINE = {"round": f"revision {REV} · from launch, empty save folder",
             "relaunch": f"revision {REV} · new process, same save folder"}


def sheet():
    return json.loads((REEL / "beat_sheet.json").read_text(encoding="utf-8"))


def beat(bid):
    return next(b for b in sheet()["beats"] if b["beat_id"] == bid)


def nframes_audio(bid):
    """Frames the padded narration needs (lead + TTS + 0.45 s tail), before any min_frames."""
    b = beat(bid)
    return math.ceil((b["audio_pad"]["lead_s"] + b["tts_duration_s"] + 0.45) * FPS - 1e-9)


def ff(args):
    subprocess.run(["ffmpeg", "-v", "error", "-y"] + args, check=True)


def probe_frames(p):
    return int(subprocess.run(["ffprobe", "-v", "error", "-count_frames", "-select_streams", "v:0", "-show_entries",
                               "stream=nb_read_frames", "-of", "csv=p=0", str(p)], capture_output=True, text=True,
                              check=True).stdout.strip())


_TF = {}


def take_frames(take):
    if take not in _TF:
        _TF[take] = probe_frames(REEL / f"capture/{take}.avi")
    return _TF[take]


# ════════════════════════════════════════════════════════════════ plan

def plan():
    """{beat: (take, start, action_end, extra plaque lines)}: the window must cover [start, action_end); the
    narration may make it longer (the take continues). The main walkthrough is one chain: a beat never starts
    before the previous chained beat ends (no frame shown twice except in EXCERPT beats)."""
    F = facts()
    R = F["round_start"]
    P = {}
    P["B02"] = ("round", 0, F["tap_enter1"]["frame"] + 20, [])
    P["B03"] = ("round", R, F["qe_end"]["frame"] + 6, ["take continues"])
    P["B04"] = ("round", F["wall_pick"]["frame"], F["wall_break"]["frame"] + 18, ["take continues"])
    k1 = F["kills"][0]["frame"]
    P["B05"] = ("round", F["fight1"], k1 + 24, ["take continues"])
    # layer excerpts (frames of the same take, shown again, labelled EXCERPT)
    hit = F["player_hits"][0]["frame"]
    fired_moving = F["qe_start"]["frame"]
    P["B06"] = ("round", F["fight1"], F["fight1"] + 150, ["EXCERPT of this round · A2 sprites and sound"])
    P["B07"] = ("round", hit - 20, hit + 40, ["EXCERPT of this round · A5 hit-flash shader"])
    P["B08"] = ("round", F["wall_first_hit"]["frame"] - 10, F["wall_break"]["frame"] + 30,
                ["EXCERPT of this round · A6 cover-hit burst, damage smoke"])
    P["B09"] = ("round", R + 15, R + 75, ["EXCERPT of this round · A7 track dust, recoil"])
    # the A9 scene: from just before F3, chained
    P["B10"] = ("round", F["f3_on"]["frame"] - 10, F["notice"]["frame"] - 30, ["take continues · F3 debug view on"])
    P["B11"] = ("round", F["notice"]["frame"] - 30, F["hide"], ["take continues · F3 debug view on"])
    P["B12"] = ("round", F["hide"], F["cover_hit"], ["take continues · F3 debug view on"])
    P["B13"] = ("round", F["cover_hit"], F["cover_arrived"]["frame"] + 45, ["take continues · F3 debug view on"])
    P["B14"] = ("round", F["death"]["frame"] - 60, F["resume_press"]["frame"], ["take continues"])
    P["B15"] = ("round", F["resume_press"]["frame"], F["respawned"]["frame"] + 45, ["take continues"])
    P["B17"] = ("round", F["kills"][-1]["frame"] - 75, F["won_taps"][0]["frame"], ["take continues"])
    P["B18"] = ("round", F["won_taps"][0]["frame"], take_frames("round"), ["take continues"])
    P["B19"] = ("relaunch", 0, take_frames("relaunch"), [])
    return P


CHAIN = ["B02", "B03", "B04", "B05", "B10", "B11", "B12", "B13", "B14", "B15", "B17", "B18"]


SPILL = 0   # a chained beat may run live up to this many frames into the next beat's planned start


def windows(only_plan=False):
    """Resolve each beat's (start, n frames, held) from the plan and the narration length.
    Chained beats stay in sync with their action: a beat starts at its planned start (or where the previous
    chained beat's live footage stopped, if later), plays its whole action live at normal speed, keeps playing
    live while the narration needs it up to the next beat's planned start (+SPILL), and only then holds its
    last live frame (labelled HELD LAST FRAME while held). No frame of the chain is shown twice."""
    P = plan()
    out = {}
    prev_live_end = {"round": 0, "relaunch": 0}
    order = [b for b in P if b in CHAIN] + [b for b in P if b not in CHAIN]
    for bid in order:
        take, start, aend, extra = P[bid]
        need = nframes_audio(bid)
        if bid in CHAIN:
            if start < prev_live_end[take]:
                print(f"  {bid}: start moved {start} -> {prev_live_end[take]} (previous beat's live footage)")
                start = prev_live_end[take]
            i = CHAIN.index(bid)
            nxt = next((P[c][1] for c in CHAIN[i + 1:] if P[c][0] == take), take_frames(take))
            live = max(aend - start, min(need, nxt + SPILL - start))
        else:
            live = max(aend - start, need)
        live = max(1, min(live, take_frames(take) - start))
        n = max(live, need)
        out[bid] = dict(take=take, start=start, frames=n, held=n - live, action_end=aend,
                        label=[L1, TAKE_LINE[take]] + extra, narration_frames=need)
        if bid in CHAIN:
            prev_live_end[take] = start + live
    for bid in order:
        w = out[bid]
        if w["held"]:
            print(f"  note: {bid} holds its last live frame for {w['held']} frames ({w['held'] / FPS:.1f} s)")
    return out


# ════════════════════════════════════════════════════════════════ captures

def plaque(lines, path, size=56):
    f = ImageFont.truetype(LATO_B, size)
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    lh = int(size * 1.3)
    # fixed box (x 2200..3780, y from 60) so Gate V's declared region [0.58,0.035,0.98,0.11] lies inside it
    bw = max(int(max(d.textlength(t, font=f) for t in lines)) + 2 * 44, 3780 - 2200)
    assert bw == 3780 - 2200, "plaque text wider than the fixed box"
    bh = lh * len(lines) + 2 * 24
    x, y = W - bw - 60, 60
    d.rounded_rectangle([x, y, x + bw, y + bh], radius=22, fill=(30, 27, 24, 235))
    for i, t in enumerate(lines):
        d.text((x + 44, y + 24 + i * lh), t, font=f, fill=(250, 249, 245, 255))
    im.save(path)
    return path


def build_capture(bid, w):
    take, start, n, hold = w["take"], w["start"], w["frames"], w["held"]
    avail = n - hold
    out = REEL / f"media/{bid}.mp4"
    lab = plaque(w["label"], WORK / f"{bid}_plaque.png")
    src = REEL / f"capture/{take}.avi"
    vf = f"select='between(n\\,{start}\\,{start + avail - 1})',setpts=N/{FPS}/TB"
    if hold:
        vf += f",tpad=stop_mode=clone:stop={hold}"
    chain = f"[0:v]{vf}[v0];[v0][1:v]overlay=0:0[v1]"
    inputs = ["-i", str(src), "-i", str(lab)]
    last = "v1"
    if hold:
        lab2 = plaque(w["label"] + ["HELD LAST FRAME"], WORK / f"{bid}_plaque_hold.png")
        inputs += ["-i", str(lab2)]
        chain += f";[v1][2:v]overlay=0:0:enable='gte(n\\,{avail})'[v2]"
        last = "v2"
    ff(inputs + ["-filter_complex", chain, "-map", f"[{last}]", "-frames:v", str(n), "-an", "-r", str(FPS),
                 "-c:v", "libx264", "-crf", "12", "-preset", "medium", "-pix_fmt", "yuv420p", str(out)])
    # the game's own audio for the same frames (sample-exact from the frame times), silence on held frames
    t0, dur = start / FPS, n / FPS
    ff(["-i", str(src), "-vn", "-af", f"atrim=start={t0:.6f}:duration={avail / FPS:.6f},asetpts=PTS-STARTPTS,"
        f"apad=whole_dur={dur:.6f}", "-ar", "48000", "-ac", "2", "-c:a", "pcm_s16le", str(REEL / f"mp3/game/{bid}.wav")])
    return {"take": take, "start_frame": start, "frames": n, "held_frames": hold, "action_end_frame": w["action_end"],
            "label": w["label"], "game_audio": f"mp3/game/{bid}.wav"}


# ════════════════════════════════════════════════════════════════ stills

def label_bar(d, text, size=60):
    f = ImageFont.truetype(LATO_B, size)
    d.text((W // 2 - d.textlength(text, font=f) / 2, 90), text, font=f, fill=INK)


def screenshot_still(bid, src, label, out_png):
    im = Image.new("RGB", (W, H), STAGE)
    d = ImageDraw.Draw(im)
    label_bar(d, label)
    shot = Image.open(src).convert("RGB")
    maxw, maxh = W - 400, H - 420
    k = min(maxw / shot.width, maxh / shot.height)
    shot = shot.resize((round(shot.width * k), round(shot.height * k)), Image.LANCZOS)
    x, y = (W - shot.width) // 2, 260 + (maxh - shot.height) // 2
    d.rectangle([x - 6, y - 6, x + shot.width + 5, y + shot.height + 5], fill=INK)
    im.paste(shot, (x, y))
    im.save(out_png)
    return {"source": str(Path(src).relative_to(REPO)).replace("\\", "/"), "scale": round(k, 4), "label": label}


def file_still(bid, rel_label, text_lines, label, out_png):
    im = Image.new("RGB", (W, H), STAGE)
    d = ImageDraw.Draw(im)
    label_bar(d, label)
    x0, y0, x1, y1 = 260, 420, W - 260, H - 420
    d.rounded_rectangle([x0, y0, x1, y1], radius=30, fill=PANEL)
    fm = ImageFont.truetype(MONO, 64)
    fs = ImageFont.truetype(MONO, 50)
    d.text((x0 + 80, y0 + 80), rel_label, font=fs, fill=TXT_DIM, stroke_width=1, stroke_fill=TXT_DIM)
    y = y0 + 260
    for t in text_lines:
        d.text((x0 + 80, y), t, font=fm, fill=TXT, stroke_width=1, stroke_fill=TXT)
        y += 100
    im.save(out_png)
    return {"label": label, "lines": text_lines}


def still_to_mp4(bid, png, n):
    ff(["-loop", "1", "-i", str(png), "-frames:v", str(n), "-r", str(FPS), "-vf", "format=yuv420p", "-c:v", "libx264",
        "-crf", "14", "-preset", "medium", "-tune", "stillimage", str(REEL / f"media/{bid}.mp4")])


def stills():
    S = {}
    S["B16"] = lambda png: screenshot_still("B16", REPO / "evidence/a10/human-check/07-pause-no-respawn-message-overlap.png",
                                            "BEFORE THE FIX · my playtest screenshot, 17 Dec 2026 (editor run)", png)
    S["B21"] = lambda png: screenshot_still("B21", REPO / "evidence/a10/export/08-exported-menu-best.png",
                                            "my playtest screenshot, 17 Dec 2026 · the exported release build", png)

    def save_file(png):
        raw = (REEL / "evidence/save.json-after-round").read_bytes()
        return file_still("B20", "film-appdata/Godot/app_userdata/walker-TANK/save.json", [raw.decode("utf-8")],
                          "RENDERED FILE · the real save.json after the round take · its text, not a screenshot", png)
    S["B20"] = save_file
    return S


# ════════════════════════════════════════════════════════════════ main

def main(argv):
    only = {a for a in argv if not a.startswith("--")}
    cp = REEL / "clips.json"
    clips = json.loads(cp.read_text(encoding="utf-8")) if cp.exists() else {}
    Wn = windows()
    if "--plan" in argv:
        sp = REEL / "beat_sheet.json"
        S = json.loads(sp.read_text(encoding="utf-8"))
        for b in S["beats"]:
            if b["beat_id"] in Wn:
                w = Wn[b["beat_id"]]
                b["min_frames"] = w["action_end"] - w["start"] if w["action_end"] - w["start"] > w["narration_frames"] else 0
                print(b["beat_id"], {k: w[k] for k in ("take", "start", "frames", "held", "action_end", "narration_frames")},
                      "min_frames", b["min_frames"])
        sp.write_text(json.dumps(S, ensure_ascii=False, indent=1), encoding="utf-8")
        return
    for bid, w in Wn.items():
        if only and bid not in only:
            continue
        want = beat(bid)["audio_pad"]["frames"]
        if w["frames"] != want:
            # the narration was padded to min_frames; a window shorter than the audio is extended (held if the take ends)
            w["frames"] = want
            w["held"] = max(0, want - max(0, min(want, take_frames(w["take"]) - w["start"])))
        clips[bid] = build_capture(bid, w)
        got = probe_frames(REEL / f"media/{bid}.mp4")
        print(f"{bid}: {got} frames (want {want}) held {w['held']}", "OK" if got == want else "MISMATCH")
        if got != want:
            sys.exit(2)
    for bid, fn in stills().items():
        if only and bid not in only:
            continue
        png = WORK / f"{bid}_still.png"
        info = fn(png)
        n = beat(bid)["audio_pad"]["frames"]
        still_to_mp4(bid, png, n)
        info["frames"] = n
        clips[bid] = info
        print(f"{bid}: still, {probe_frames(REEL / f'media/{bid}.mp4')} frames (want {n})")
    clips["_note"] = "capture windows: take frame numbers (30 fps movie frames); stills: label and source"
    cp.write_text(json.dumps(clips, indent=1, ensure_ascii=False), encoding="utf-8")


if __name__ == "__main__":
    main(sys.argv[1:])
