"""PCM frames → VAD → STT → local PII scrub. Injectable STT for CI."""
from __future__ import annotations

import sys
from dataclasses import dataclass
from pathlib import Path

_SPIKES = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(_SPIKES / "vad"))
sys.path.insert(0, str(_SPIKES / "pii"))
from redact import redact  # noqa: E402
from vad import EnergyVad, VadConfig  # noqa: E402


@dataclass(frozen=True)
class StubStt:
    """Deterministic STT for Cloud/CI — never loads faster-whisper."""

    text: str = "I led the launch."

    def transcribe(self, pcm: bytes, *, sample_rate: int = 16000) -> str:
        del pcm, sample_rate
        return self.text


class UtterancePath:
    """Buffers frames; on utterance end runs STT then PII redact before LLM."""

    def __init__(self, stt: StubStt | object | None = None, vad: EnergyVad | None = None):
        self.stt = stt or StubStt()
        self.vad = vad or EnergyVad(VadConfig(hangover_ms=200, min_speech_ms=40))
        self._frames: list[bytes] = []

    def push_frame(self, frame: bytes) -> dict | None:
        self._frames.append(frame)
        ended = self.vad.push_frame(frame)
        if ended is None:
            return None
        pcm = b"".join(self._frames[ended.start_frame : ended.end_frame + 1])
        raw = self.stt.transcribe(pcm, sample_rate=self.vad.cfg.sample_rate)
        scrubbed = redact(raw)
        return {
            "event": "transcript_ready",
            "text": scrubbed.text,
            "kinds": list(scrubbed.kinds),
            "t_ms": ended.end_frame * self.vad.cfg.frame_ms,
            "pcm_bytes": len(pcm),
        }
