#!/usr/bin/env python3
"""TTS time-to-first-audio bench. Stub on Cloud; Piper on Homelab."""
from __future__ import annotations

import argparse
import subprocess
import sys
import tempfile
import time
from pathlib import Path

SAMPLE = "Here is a short coach reply. Focus on the outcome you owned."


def stub_ttfa(text: str) -> float:
    """Simulate chunked TTS: first audio after first sentence."""
    t0 = time.perf_counter()
    time.sleep(0.05)  # pretend encode first chunk
    _ = text.split(".")[0]
    return (time.perf_counter() - t0) * 1000


def piper_ttfa(piper: str, voice: str, text: str) -> float:
    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as f:
        out = Path(f.name)
    t0 = time.perf_counter()
    subprocess.run(
        [piper, "--model", voice, "--output_file", str(out)],
        input=text.encode(),
        check=True,
    )
    ms = (time.perf_counter() - t0) * 1000
    out.unlink(missing_ok=True)
    return ms


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("--stub", action="store_true")
    p.add_argument("--piper-bin")
    p.add_argument("--voice")
    p.add_argument("--text", default=SAMPLE)
    args = p.parse_args()
    if args.stub or not (args.piper_bin and args.voice):
        ms = stub_ttfa(args.text)
        print(f"mode=stub ttfa_ms={ms:.1f} (non-authoritative)")
        return 0
    try:
        ms = piper_ttfa(args.piper_bin, args.voice, args.text)
    except FileNotFoundError:
        print("piper binary missing", file=sys.stderr)
        return 2
    print(f"mode=piper ttfa_ms={ms:.1f}")
    print("NOTE: full-file Piper TTFA ≠ streaming TTFA; reshape if multi-second gap.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
