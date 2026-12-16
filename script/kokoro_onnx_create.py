#!/usr/bin/env python3
"""CPU kokoro-onnx create for Voice::KokoroTts::OnnxEngine. Pin kokoro-onnx==0.6.1."""
import argparse, json, os, sys

PIN, ALLOWED = "kokoro-onnx==0.6.1", ("bf_isabella", "bf_emma")


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("--model", required=True)
    p.add_argument("--voices", required=True)
    p.add_argument("--voice", default="bf_isabella")
    p.add_argument("--lang", default="en-gb")
    p.add_argument("--speed", type=float, default=1.0)
    a = p.parse_args()
    if a.voice not in ALLOWED:
        print(f"practice voice must be one of {ALLOWED}", file=sys.stderr); return 2
    text = sys.stdin.read()
    if not text.strip():
        print(json.dumps({"samples": [], "sample_rate": 24000})); return 0
    os.environ.setdefault("ONNX_PROVIDER", "CPUExecutionProvider")
    try:
        from kokoro_onnx import Kokoro  # type: ignore
    except ImportError:
        print(f"Install pin {PIN} in Homelab venv", file=sys.stderr); return 1
    samples, rate = Kokoro(a.model, a.voices).create(text, voice=a.voice, speed=a.speed, lang=a.lang)
    print(json.dumps({"samples": [float(x) for x in samples], "sample_rate": int(rate)})); return 0


if __name__ == "__main__":
    raise SystemExit(main())
