# Adapted from the A8 reel's pad_audio.py (walker-tank-a8-pitch/scripts): adds per-beat "min_frames".
"""Silence-only padding of measured Kokoro narration (film tooling).
The untouched TTS is kept in mp3/raw/. Lead/tail silence is added and the total is rounded UP to whole
30 fps frames; actual_duration_s is set to that exact frame count / 30. Never trims or retimes speech.
B00: 0.6 s lead; BOUT: 1.0 s silent tail (spoken outro); others 0.25 s / 0.45 s.
A capture beat may carry "min_frames" (set by make_media.py from the action it shows): the tail silence is then
extended so the whole real action plays at normal speed (godot-waikthrough: conform narration to the action).
Run: python scripts/pad_audio.py [BEAT ...]
"""
import json, math, shutil, subprocess, sys
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
FPS = 30
LEAD = {"B00": 0.6, "BOUT": 0.0}
TAIL = {"BOUT": 1.0}


def probe(p):
    return float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(p)],
                                capture_output=True, text=True, check=True).stdout.strip())


def main(only):
    sp = REEL / "beat_sheet.json"
    sheet = json.loads(sp.read_text(encoding="utf-8"))
    (REEL / "mp3/raw").mkdir(parents=True, exist_ok=True)
    for b in sheet["beats"]:
        bid = b["beat_id"]
        if only and bid not in only:
            continue
        if not b.get("audio_file"):
            continue
        cur = REEL / b["audio_file"]
        raw = REEL / "mp3/raw" / cur.name
        if not (b.get("audio_pad") and raw.exists() and b["audio_pad"].get("tts_sha_src") == "raw"):
            shutil.copy2(cur, raw)  # first pad: keep the untouched TTS
        tts = probe(raw)
        lead = LEAD.get(bid, 0.25)
        tail = TAIL.get(bid, 0.45)
        frames = max(math.ceil((lead + tts + tail) * FPS - 1e-9), int(b.get("min_frames", 0)))
        total = frames / FPS
        tmp = cur.with_suffix(".pad.mp3")
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(raw), "-af",
                        f"adelay={int(round(lead * 1000))}:all=1,apad,atrim=0:{total:.6f}",
                        "-ar", "24000", "-ac", "1", "-c:a", "libmp3lame", "-b:a", "160k", str(tmp)], check=True)
        tmp.replace(cur)
        b["tts_duration_s"] = round(tts, 3)
        b["audio_pad"] = {"lead_s": lead, "tail_s": round(total - lead - tts, 3), "frames": frames,
                          "raw": f"mp3/raw/{cur.name}", "method": "ffmpeg adelay+apad+atrim (silence only)",
                          "tts_sha_src": "raw", "min_frames": int(b.get("min_frames", 0))}
        b["actual_duration_s"] = total
        b["render_duration_s"] = total
        print(f"{bid}: tts {tts:.3f}s -> {frames} frames ({total:.3f}s)")
    sp.write_text(json.dumps(sheet, ensure_ascii=False, indent=1), encoding="utf-8")


if __name__ == "__main__":
    main(set(sys.argv[1:]))
