#!/usr/bin/env python3
"""Unit tests: frames → stub STT → PII scrub (stdlib unittest, no websockets)."""
from __future__ import annotations

import math
import struct
import unittest
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from utterance_path import StubStt, UtterancePath  # noqa: E402

RATE, FRAME = 16000, 320  # 20ms @ 16kHz


def tone(amp: float) -> bytes:
    out = bytearray()
    for i in range(FRAME):
        s = amp * math.sin(2 * math.pi * 440 * (i / RATE))
        out += struct.pack("<h", int(s * 32767))
    return bytes(out)


class UtterancePathTest(unittest.TestCase):
    def test_transcript_ready_scrubs_pii_before_llm(self):
        path = UtterancePath(StubStt("Call me at 555-010-9999 about Acme Corp."))
        ready = None
        for _ in range(15):
            ready = path.push_frame(tone(0.25)) or ready
        for _ in range(20):
            ready = path.push_frame(tone(0.0)) or ready
        self.assertIsNotNone(ready)
        self.assertEqual(ready["event"], "transcript_ready")
        self.assertIn("[PHONE]", ready["text"])
        self.assertIn("[COMPANY]", ready["text"])
        self.assertNotIn("555-010-9999", ready["text"])
        self.assertNotIn("Acme", ready["text"])
        self.assertIn("phone", ready["kinds"])
        self.assertIn("company", ready["kinds"])
        self.assertGreater(ready["pcm_bytes"], 0)

    def test_silence_only_yields_nothing(self):
        path = UtterancePath(StubStt("should not fire"))
        for _ in range(30):
            self.assertIsNone(path.push_frame(tone(0.0)))


if __name__ == "__main__":
    raise SystemExit(unittest.main())
