#!/usr/bin/env python3
"""Synthetic mono WAV (stdlib). No personal audio."""
from __future__ import annotations

import math
import struct
import wave
from pathlib import Path

OUT = Path(__file__).resolve().parent / "out" / "tone_440.wav"
RATE, DUR, FREQ, AMP = 16000, 1.0, 440.0, 0.2


def main() -> None:
    OUT.parent.mkdir(parents=True, exist_ok=True)
    n = int(RATE * DUR)
    with wave.open(str(OUT), "w") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        frames = bytearray()
        for i in range(n):
            s = AMP * math.sin(2 * math.pi * FREQ * (i / RATE))
            frames += struct.pack("<h", int(max(-1.0, min(1.0, s)) * 32767))
        w.writeframes(frames)
    print(f"wrote {OUT} ({n} @ {RATE} Hz)")


if __name__ == "__main__":
    main()
