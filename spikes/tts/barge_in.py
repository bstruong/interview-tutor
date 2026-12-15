"""Barge-in turn state machine (spike). Stops TTS on user speech."""
from __future__ import annotations

from dataclasses import dataclass, field
from enum import Enum


class Phase(Enum):
    IDLE = "idle"
    LISTENING = "listening"
    PLAYING = "playing"
    CANCELLED = "cancelled"


@dataclass
class TurnController:
    phase: Phase = Phase.IDLE
    events: list[str] = field(default_factory=list)

    def start_listen(self) -> None:
        self.phase = Phase.LISTENING
        self.events.append("listen")

    def start_playback(self) -> None:
        if self.phase not in (Phase.LISTENING, Phase.IDLE, Phase.CANCELLED):
            raise RuntimeError(f"bad phase {self.phase}")
        self.phase = Phase.PLAYING
        self.events.append("play")

    def on_user_speech(self) -> bool:
        """Return True if playback was cancelled (barge-in)."""
        if self.phase == Phase.PLAYING:
            self.phase = Phase.CANCELLED
            self.events.append("barge_in_cancel")
            self.start_listen()
            return True
        if self.phase != Phase.LISTENING:
            self.start_listen()
        return False

    def playback_done(self) -> None:
        if self.phase == Phase.PLAYING:
            self.phase = Phase.IDLE
            self.events.append("play_done")
