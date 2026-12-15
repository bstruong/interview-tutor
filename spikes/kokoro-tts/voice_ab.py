#!/usr/bin/env python3
"""Kokoro British-female A/B: coach phrases → WAVs + TTFA/RTF (CPU)."""
from __future__ import annotations

import argparse
import os
import re
import sys
import time
from pathlib import Path

PIN = "kokoro-onnx==0.6.1"
LANG = "en-gb"
# Official UK female presets only; never clone trademarked likeness / film audio.
VOICES = ("bf_alice", "bf_emma", "bf_isabella", "bf_lily")
PHRASES = [
    ("outcome", "Focus on the outcome you owned, not the team around you."),
    ("star", "Walk me through the situation, your action, and the result."),
    ("conflict", "How did you handle disagreement without escalating the room?"),
    ("tradeoff", "What tradeoff did you accept, and why was it the right call?"),
]
SAFE = re.compile(r"[^a-zA-Z0-9._-]+")


def synth(kokoro, voice: str, text: str, wav: Path) -> tuple[float, float]:
    import soundfile as sf

    wav.parent.mkdir(parents=True, exist_ok=True)
    t0 = time.perf_counter()
    samples, rate = kokoro.create(text, voice=voice, speed=1.0, lang=LANG)
    ms = (time.perf_counter() - t0) * 1000
    sf.write(str(wav), samples, rate)
    dur = float(len(samples)) / float(rate) if rate else 0.0
    rtf = (ms / 1000.0) / dur if dur > 0 else float("inf")
    return ms, rtf


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--stub", action="store_true")
    p.add_argument("--model", type=Path, help="kokoro-v1.0.onnx")
    p.add_argument("--voices", type=Path, help="voices-v1.0.bin")
    p.add_argument(
        "--out-dir",
        type=Path,
        default=Path(__file__).resolve().parent / "out" / "voice-ab",
    )
    args = p.parse_args()
    os.environ.setdefault("ONNX_PROVIDER", "CPUExecutionProvider")
    print("phrase_id\tvoice\tttfa_ms\trtf\tout_wav")
    if args.stub or not (args.model and args.voices):
        for pid, text in PHRASES:
            for voice in VOICES:
                print(f"{pid}\t{voice}\t{80 + 8 * len(text.split()):.1f}\t0.40\t(stub)")
        print(f"mode=stub pin={PIN} lang={LANG} (non-authoritative)")
        return 0
    if not args.model.is_file() or not args.voices.is_file():
        print("missing --model onnx and/or --voices bin", file=sys.stderr)
        return 2
    try:
        from kokoro_onnx import Kokoro
    except ImportError:
        print("Install: pip install -r spikes/kokoro-tts/requirements.txt", file=sys.stderr)
        return 2
    kokoro = Kokoro(str(args.model), str(args.voices))
    fails = 0
    for voice in VOICES:
        for pid, text in PHRASES:
            wav = args.out_dir / SAFE.sub("_", voice) / f"{pid}.wav"
            try:
                ms, rtf = synth(kokoro, voice, text, wav)
            except Exception as exc:  # noqa: BLE001 — spike surfaces synth failures
                print(f"FAIL\t{voice}\t{pid}\t{exc}", file=sys.stderr)
                fails += 1
                continue
            print(f"{pid}\t{voice}\t{ms:.1f}\t{rtf:.3f}\t{wav}")
    print(f"mode=kokoro pin={PIN} lang={LANG} out_dir={args.out_dir}")
    print("NOTE: full-file TTFA ≠ streaming; Homelab subjective is authoritative.")
    return 1 if fails else 0


if __name__ == "__main__":
    raise SystemExit(main())
