#!/usr/bin/env python3
"""Minimal inference-sidecar WS: PCM frames in → utterance_end JSON out."""
from __future__ import annotations

import argparse
import asyncio
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "vad"))
from vad import EnergyVad, VadConfig  # noqa: E402

try:
    import websockets
except ImportError:
    print("pip install 'websockets==14.1'", file=sys.stderr)
    raise SystemExit(2)


async def handler(ws):
    vad = EnergyVad(VadConfig(hangover_ms=200, min_speech_ms=40))
    async for message in ws:
        if isinstance(message, bytes):
            ended = vad.push_frame(message)
            if ended:
                await ws.send(json.dumps({"event": "utterance_end", "t_ms": ended.end_frame * vad.cfg.frame_ms}))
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
