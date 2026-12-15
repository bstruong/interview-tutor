#!/usr/bin/env python3
"""Send synthetic PCM frames; expect transcript_ready. Requires sidecar + websockets."""
from __future__ import annotations

import asyncio
import json
import math
import struct
import sys

try:
    import websockets
except ImportError:
    print("pip install 'websockets==14.1'", file=sys.stderr)
    raise SystemExit(2)

RATE, FRAME = 16000, 320  # 20ms


def frame(amp: float) -> bytes:
    out = bytearray()
    for i in range(FRAME):
        s = amp * math.sin(2 * math.pi * 440 * (i / RATE))
        out += struct.pack("<h", int(s * 32767))
    return bytes(out)


async def run(url: str) -> None:
    async with websockets.connect(url) as ws:
        await ws.send("ping")
        assert await ws.recv() == "pong"
        for _ in range(15):
            await ws.send(frame(0.25))
        for _ in range(20):
            await ws.send(frame(0.0))
        msg = await asyncio.wait_for(ws.recv(), timeout=2)
        data = json.loads(msg)
        assert data.get("event") == "transcript_ready"
        assert "text" in data
        print(f"PASS transport transcript_ready t_ms={data.get('t_ms')} text={data.get('text')!r}")


if __name__ == "__main__":
    asyncio.run(run(sys.argv[1] if len(sys.argv) > 1 else "ws://127.0.0.1:8766/"))
