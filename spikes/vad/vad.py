"""Energy VAD with hangover. Stdlib only."""
from __future__ import annotations

import math
import struct
from dataclasses import dataclass, field


@dataclass(frozen=True)
class VadConfig:
    sample_rate: int = 16000
    frame_ms: int = 20
    start_db: float = -35.0
    end_db: float = -45.0
    hangover_ms: int = 400
    min_speech_ms: int = 120

    @property
    def frame_samples(self) -> int:
        return self.sample_rate * self.frame_ms // 1000

    @property
    def hangover_frames(self) -> int:
        return max(1, self.hangover_ms // self.frame_ms)

    @property
    def min_speech_frames(self) -> int:
        return max(1, self.min_speech_ms // self.frame_ms)


def rms_dbfs(frame: bytes) -> float:
    n = len(frame) // 2
    if n == 0:
        return -120.0
    samples = struct.unpack(f"<{n}h", frame)
    acc = sum(s * s for s in samples) / n
    if acc <= 1e-12:
        return -120.0
    return 20.0 * math.log10(math.sqrt(acc) / 32768.0)


@dataclass
class Utterance:
    start_frame: int
    end_frame: int


@dataclass
class EnergyVad:
    cfg: VadConfig = field(default_factory=VadConfig)
    utterances: list[Utterance] = field(default_factory=list)
    _in_speech: bool = False
    _speech_frames: int = 0
    _silence_frames: int = 0
    _start_frame: int = 0
    _frame_i: int = 0

    def reset(self) -> None:
        self._in_speech = False
        self._speech_frames = self._silence_frames = 0
        self._start_frame = self._frame_i = 0
        self.utterances.clear()

    def push_frame(self, pcm_s16le: bytes) -> Utterance | None:
        db, cfg, i = rms_dbfs(pcm_s16le), self.cfg, self._frame_i
        self._frame_i += 1
        if not self._in_speech:
            if db >= cfg.start_db:
                self._in_speech = True
                self._start_frame = i
                self._speech_frames = 1
                self._silence_frames = 0
            return None
        if db >= cfg.end_db:
            self._speech_frames += 1
            self._silence_frames = 0
            return None
        self._silence_frames += 1
        if self._silence_frames < cfg.hangover_frames:
            return None
        ended = None
        if self._speech_frames >= cfg.min_speech_frames:
            ended = Utterance(self._start_frame, i - cfg.hangover_frames)
            self.utterances.append(ended)
        self._in_speech = False
        self._speech_frames = self._silence_frames = 0
        return ended
