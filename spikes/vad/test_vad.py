#!/usr/bin/env python3
"""Synthetic PCM tests for EnergyVad hangover."""
from __future__ import annotations

import math
import struct
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from vad import EnergyVad, VadConfig, rms_dbfs  # noqa: E402


def frame(n: int, amp: float, freq: float = 440.0, rate: int = 16000) -> bytes:
    if amp <= 0:
        return b"\x00\x00" * n
    out = bytearray()
    for i in range(n):
        s = amp * math.sin(2 * math.pi * freq * (i / rate))
        out += struct.pack("<h", int(max(-1.0, min(1.0, s)) * 32767))
    return bytes(out)


def main() -> None:
    cfg = VadConfig(hangover_ms=100, min_speech_ms=40)
    vad, fs = EnergyVad(cfg), cfg.frame_samples
    assert rms_dbfs(frame(fs, 0)) < -60
    assert rms_dbfs(frame(fs, 0.3)) > -20
    for _ in range(5):
        assert vad.push_frame(frame(fs, 0.25)) is None
    for _ in range(2):  # 40ms < hangover
        assert vad.push_frame(frame(fs, 0)) is None
    for _ in range(5):
        assert vad.push_frame(frame(fs, 0.25)) is None
    ended = None
    for _ in range(10):
        ended = vad.push_frame(frame(fs, 0)) or ended
    assert ended and ended.end_frame > ended.start_frame
    assert len(vad.utterances) == 1
    vad.reset()
    vad.push_frame(frame(fs, 0.25))
    for _ in range(10):
        vad.push_frame(frame(fs, 0))
    assert vad.utterances == []
    print("PASS vad hangover + min_speech")


if __name__ == "__main__":
    main()
