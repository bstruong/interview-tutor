#!/usr/bin/env python3
"""Minimal inference-sidecar WS: PCM frames → transcript_ready (STT + PII scrub)."""
from __future__ import annotations

import argparse
import asyncio
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from utterance_path import StubStt, UtterancePath  # noqa: E402

try:
    import websockets
except ImportError:
    print("pip install 'websockets==14.1'", file=sys.stderr)
    raise SystemExit(2)


async def handler(ws):
    # StubStt in Cloud/CI; Homelab may swap a real STT later — never GPU lease.
    path = UtterancePath(StubStt())
    async for message in ws:
        if isinstance(message, bytes):
            ready = path.push_frame(message)
            if ready:
                await ws.send(json.dumps(ready))
        elif message == "ping":
            await ws.send("pong")


async def main(host: str, port: int) -> None:
    async with websockets.serve(handler, host, port, max_size=2**20):
        print(f"sidecar ws://{host}:{port}/", flush=True)
        await asyncio.Future()


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("--host", default="127.0.0.1")
    p.add_argument("--port", type=int, default=8766)
    asyncio.run(main(**vars(p.parse_args())))
