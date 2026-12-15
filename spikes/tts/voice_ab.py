#!/usr/bin/env python3
"""Multi-voice Piper A/B: coach phrases → WAVs + TTFA (Homelab CPU)."""
from __future__ import annotations

import argparse
import re
import subprocess
import sys
import time
from pathlib import Path

PHRASES = [
    ("outcome", "Focus on the outcome you owned, not the team around you."),
    ("star", "Walk me through the situation, your action, and the result."),
    ("conflict", "How did you handle disagreement without escalating the room?"),
    ("tradeoff", "What tradeoff did you accept, and why was it the right call?"),
]

# Curated MIT-packaged voices (skip lessac FAIL; skip ryan NC, danny SA, libritts CC-BY).
VOICES = [
    ("en_US-amy-medium", "en_US-amy-medium.onnx"),
    ("en_US-joe-medium", "en_US-joe-medium.onnx"),
    ("en_US-bryce-medium", "en_US-bryce-medium.onnx"),
    ("en_US-ljspeech-medium", "en_US-ljspeech-medium.onnx"),
    ("en_US-sam-medium", "en_US-sam-medium.onnx"),
]

SAFE = re.compile(r"[^a-zA-Z0-9._-]+")


def synth(piper: str, model: Path, text: str, wav: Path) -> float:
    wav.parent.mkdir(parents=True, exist_ok=True)
    t0 = time.perf_counter()
    subprocess.run(
        [piper, "--model", str(model), "--output_file", str(wav)],
        input=text.encode(),
        check=True,
    )
    return (time.perf_counter() - t0) * 1000


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--stub", action="store_true")
    p.add_argument("--piper-bin", default="piper")
    p.add_argument("--voices-dir", type=Path)
    p.add_argument(
        "--out-dir",
        type=Path,
        default=Path(__file__).resolve().parent / "out" / "voice-ab",
    )
    args = p.parse_args()
    print("phrase_id\tvoice\tttfa_ms\tout_wav")
    if args.stub or not args.voices_dir:
        for pid, text in PHRASES:
            for vid, _ in VOICES:
                print(f"{pid}\t{vid}\t{50 + 5 * len(text.split()):.1f}\t(stub)")
        print("mode=stub (non-authoritative)")
        return 0
    if not args.voices_dir.is_dir():
        print(f"voices-dir missing: {args.voices_dir}", file=sys.stderr)
        return 2
    fails = 0
    for vid, rel in VOICES:
        model = args.voices_dir / rel
        if not model.is_file():
            print(f"SKIP\t{vid}\tmissing {model}", file=sys.stderr)
            fails += 1
            continue
        for pid, text in PHRASES:
            wav = args.out_dir / SAFE.sub("_", vid) / f"{pid}.wav"
            try:
                ms = synth(args.piper_bin, model, text, wav)
            except FileNotFoundError:
                print("piper binary missing", file=sys.stderr)
                return 2
            except subprocess.CalledProcessError as exc:
                print(f"FAIL\t{vid}\t{pid}\t{exc}", file=sys.stderr)
                fails += 1
                continue
            print(f"{pid}\t{vid}\t{ms:.1f}\t{wav}")
    print(f"mode=piper out_dir={args.out_dir}")
    return 1 if fails else 0


if __name__ == "__main__":
    raise SystemExit(main())
