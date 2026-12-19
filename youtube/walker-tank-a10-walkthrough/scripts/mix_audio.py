"""Lay the game's own sound under the narration of each gameplay beat (film tooling).

For a capture beat with game_audio_wanted, mp3/beat-<B>.mp3 = the untouched TTS (mp3/raw/) with the same lead
silence and length as pad_audio.py gives it, mixed with mp3/game/<B>.wav (the take's audio for exactly the beat's
frames, cut by make_media.py) at GAME_GAIN. The narration is never retimed or trimmed; nothing else is added.
Beats without game audio keep pad_audio.py's narration-only file. The outro (BOUT) never gets game audio.
Run after pad_audio.py and make_media.py: python scripts/mix_audio.py [B02 ...]
"""
import json, subprocess, sys
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
GAME_GAIN = 0.22   # about -13 dB: the game is heard, the voice stays clear


def main(only):
    sp = REEL / "beat_sheet.json"
    S = json.loads(sp.read_text(encoding="utf-8"))
    for b in S["beats"]:
        bid = b["beat_id"]
        if only and bid not in only:
            continue
        g = REEL / f"mp3/game/{bid}.wav"
        if not b.get("game_audio_wanted") or bid == "BOUT" or not g.exists():
            b.pop("game_audio", None)
            continue
        pad = b["audio_pad"]
        total = pad["frames"] / 30
        raw = REEL / pad["raw"]
        out = REEL / b["audio_file"]
        tmp = out.with_suffix(".mix.mp3")
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(raw), "-i", str(g), "-filter_complex",
                        f"[0:a]aresample=48000,adelay={int(round(pad['lead_s'] * 1000))}:all=1,apad,atrim=0:{total:.6f}[n];"
                        f"[1:a]aresample=48000,volume={GAME_GAIN},atrim=0:{total:.6f}[g];"
                        f"[n][g]amix=inputs=2:duration=first:normalize=0,atrim=0:{total:.6f}[m]",
                        "-map", "[m]", "-ar", "48000", "-ac", "2", "-c:a", "libmp3lame", "-b:a", "192k", str(tmp)], check=True)
        tmp.replace(out)
        b["game_audio"] = {"stem": f"mp3/game/{bid}.wav", "gain": GAME_GAIN,
                           "method": "ffmpeg amix (normalize=0) of the padded TTS and the take's own audio for the same frames"}
        print(f"{bid}: narration + game audio ({total:.3f} s)")
    sp.write_text(json.dumps(S, ensure_ascii=False, indent=1), encoding="utf-8")


if __name__ == "__main__":
    main(set(sys.argv[1:]))
