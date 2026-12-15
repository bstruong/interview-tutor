#!/usr/bin/env python3
"""Sentence-chunk Kokoro TTS for practice path. Default voice bf_isabella (CPU)."""
from __future__ import annotations

import argparse
import os
import re
from dataclasses import dataclass
from pathlib import Path

PIN = "kokoro-onnx==0.6.1"
LANG = "en-gb"
DEFAULT_VOICE = "bf_isabella"
ALT_VOICE = "bf_emma"
# Split on sentence enders; keep delimiter with the chunk.
_SENTENCE = re.compile(r"(?<=[.!?])\s+")


def split_sentences(text: str) -> list[str]:
    parts = [p.strip() for p in _SENTENCE.split(text.strip()) if p.strip()]
    return parts or ([text.strip()] if text.strip() else [])


@dataclass(frozen=True)
class ChunkAudio:
    text: str
    samples: list[float]
    sample_rate: int
    ttfa_ms: float


class StubKokoro:
    """CI/Cloud stub — no ONNX, never touches <gpu-lease-name>."""

    sample_rate = 24000

    def create(self, text: str, voice: str, speed: float = 1.0, lang: str = LANG):
        del voice, speed, lang
        # ~40 samples per character — plumbing only.
        n = max(40, 40 * len(text.split()))
        return [0.0] * n, self.sample_rate


class ChunkSynth:
    def __init__(self, engine, voice: str = DEFAULT_VOICE):
        if voice not in (DEFAULT_VOICE, ALT_VOICE):
            raise ValueError(f"practice voice must be {DEFAULT_VOICE} or {ALT_VOICE}")
        self.engine, self.voice = engine, voice

    def synthesize(self, text: str) -> list[ChunkAudio]:
        import time

        out: list[ChunkAudio] = []
        for sentence in split_sentences(text):
            t0 = time.perf_counter()
            samples, rate = self.engine.create(
                sentence, voice=self.voice, speed=1.0, lang=LANG
            )
            ms = (time.perf_counter() - t0) * 1000
            out.append(ChunkAudio(sentence, list(samples), int(rate), ms))
        return out


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--text", default="Lead with impact. Then quantify the result.")
    p.add_argument("--voice", default=DEFAULT_VOICE)
    p.add_argument("--stub", action="store_true")
    p.add_argument("--model", type=Path)
    p.add_argument("--voices", type=Path)
    args = p.parse_args()
    os.environ.setdefault("ONNX_PROVIDER", "CPUExecutionProvider")
    if args.stub or not (args.model and args.voices):
        synth = ChunkSynth(StubKokoro(), voice=args.voice)
        chunks = synth.synthesize(args.text)
        for i, c in enumerate(chunks):
            print(f"chunk{i}\t{c.ttfa_ms:.1f}ms\tn={len(c.samples)}\t{c.text!r}")
        print(f"mode=stub pin={PIN} voice={args.voice} lang={LANG}")
        return 0
    from kokoro_onnx import Kokoro  # type: ignore

    synth = ChunkSynth(Kokoro(str(args.model), str(args.voices)), voice=args.voice)
    for i, c in enumerate(synth.synthesize(args.text)):
        print(f"chunk{i}\t{c.ttfa_ms:.1f}ms\tn={len(c.samples)}\t{c.text!r}")
    print(f"mode=kokoro pin={PIN} voice={args.voice} lang={LANG}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
