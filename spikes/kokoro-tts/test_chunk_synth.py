#!/usr/bin/env python3
"""Unit tests for sentence-chunk Kokoro path (stdlib, stub engine)."""
from __future__ import annotations

import unittest
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from chunk_synth import (  # noqa: E402
    ALT_VOICE,
    DEFAULT_VOICE,
    ChunkSynth,
    StubKokoro,
    split_sentences,
)


class ChunkSynthTest(unittest.TestCase):
    def test_split_sentences(self):
        self.assertEqual(
            split_sentences("Lead with impact. Then quantify the result!"),
            ["Lead with impact.", "Then quantify the result!"],
        )

    def test_stub_chunks_default_voice(self):
        chunks = ChunkSynth(StubKokoro()).synthesize(
            "Lead with impact. Then quantify the result."
        )
        self.assertEqual(len(chunks), 2)
        self.assertEqual(chunks[0].text, "Lead with impact.")
        self.assertGreater(len(chunks[0].samples), 0)
        self.assertEqual(chunks[0].sample_rate, 24000)

    def test_rejects_non_practice_voice(self):
        with self.assertRaises(ValueError):
            ChunkSynth(StubKokoro(), voice="bf_alice")

    def test_alt_voice_allowed(self):
        self.assertEqual(ChunkSynth(StubKokoro(), voice=ALT_VOICE).voice, ALT_VOICE)
        self.assertEqual(DEFAULT_VOICE, "bf_isabella")


if __name__ == "__main__":
    raise SystemExit(unittest.main())
