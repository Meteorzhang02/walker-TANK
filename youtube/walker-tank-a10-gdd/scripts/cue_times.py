"""Bind each board highlight to the narration's actual word timing (film tooling).

For every beat with "cues" ([[word, highlight index], ...]), transcribe the untouched TTS (mp3/raw/beat-<B>.mp3) with
faster-whisper (local, small.en, word timestamps) and find each cue word in order; its start time plus the padded
lead silence becomes cue_times [[t_seconds, index], ...] in the sheet. make_media.py lights a row/card at that time.
A cue word that cannot be found stops the script (exit 2): no guessed times.
Run after pad_audio.py: python scripts/cue_times.py [B02 ...]
"""
import json, re, sys
from pathlib import Path
from faster_whisper import WhisperModel

REEL = Path(__file__).resolve().parents[1]


def norm(w):
    return re.sub(r"[^a-z0-9]", "", w.lower())


def main(only):
    sp = REEL / "beat_sheet.json"
    S = json.loads(sp.read_text(encoding="utf-8"))
    model = WhisperModel("small.en", device="cpu", compute_type="int8")
    bad = 0
    for b in S["beats"]:
        if not b.get("cues") or (only and b["beat_id"] not in only):
            continue
        raw = REEL / b["audio_pad"]["raw"]
        segs, _ = model.transcribe(str(raw), word_timestamps=True, language="en", beam_size=5,
                                  condition_on_previous_text=False)
        words = [(norm(w.word), w.start) for s in segs for w in s.words]
        lead = b["audio_pad"]["lead_s"]
        out, i = [], 0
        for word, idx in b["cues"]:
            key = norm(word.split()[0])
            j = next((k for k in range(i, len(words)) if words[k][0].startswith(key[:6]) or key.startswith(words[k][0][:6]) and len(words[k][0]) >= 4), None)
            if j is None:
                print(f"{b['beat_id']}: cue '{word}' NOT FOUND after word {i}; heard: {' '.join(w for w, _ in words)}")
                bad += 1
                break
            out.append([round(words[j][1] + lead, 3), idx])
            i = j + 1
        b["cue_times"] = out
        b["cue_method"] = "faster-whisper small.en word timestamps on mp3/raw + padded lead"
        print(b["beat_id"], out)
    sp.write_text(json.dumps(S, ensure_ascii=False, indent=1), encoding="utf-8")
    if bad:
        sys.exit(2)


if __name__ == "__main__":
    main(set(sys.argv[1:]))
