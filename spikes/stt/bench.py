#!/usr/bin/env python3
"""CPU STT latency harness (faster-whisper). Cloud timings non-authoritative."""
from __future__ import annotations

import argparse
import statistics
import sys
import time
from pathlib import Path

MODEL = "tiny.en"
PIN = "faster-whisper==1.1.0"


def transcribe(path: Path, model_size: str = MODEL) -> tuple[str, float, float]:
    try:
        from faster_whisper import WhisperModel
    except ImportError:
        print(f"Install pin: pip install '{PIN}'", file=sys.stderr)
        raise SystemExit(2)
    model = WhisperModel(model_size, device="cpu", compute_type="int8")
    audio_s = _wav_duration_s(path)
    t0 = time.perf_counter()
    segments, _info = model.transcribe(str(path), beam_size=1, language="en")
    text = " ".join(s.text.strip() for s in segments).strip()
    elapsed = time.perf_counter() - t0
    rtf = elapsed / audio_s if audio_s > 0 else float("inf")
    return text, elapsed, rtf


def _wav_duration_s(path: Path) -> float:
    import wave

    with wave.open(str(path), "rb") as w:
        return w.getnframes() / float(w.getframerate())


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("wav", type=Path)
    p.add_argument("--runs", type=int, default=1)
    p.add_argument("--model", default=MODEL)
    args = p.parse_args()
    if not args.wav.is_file():
        print(f"missing {args.wav}", file=sys.stderr)
        return 2
    times, rtfs, last = [], [], ""
    for i in range(args.runs):
        last, elapsed, rtf = transcribe(args.wav, args.model)
        times.append(elapsed)
        rtfs.append(rtf)
        print(f"run{i+1}: {elapsed:.3f}s rtf={rtf:.3f} text={last[:120]!r}")
    med = statistics.median(times)
    print(f"model={args.model} pin={PIN} median_s={med:.3f} median_rtf={statistics.median(rtfs):.3f}")
    print("NOTE: Cloud median is non-authoritative; Homelab fills pass/fail table.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
