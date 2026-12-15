#!/usr/bin/env python3
from __future__ import annotations

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from barge_in import Phase, TurnController  # noqa: E402


def main() -> None:
    c = TurnController()
    c.start_listen()
    c.start_playback()
    assert c.on_user_speech() is True
    assert c.phase == Phase.LISTENING
    assert "barge_in_cancel" in c.events
    c.start_playback()
    c.playback_done()
    assert c.phase == Phase.IDLE
    assert c.on_user_speech() is False
    print("PASS barge-in cancel + new turn")


if __name__ == "__main__":
    main()
