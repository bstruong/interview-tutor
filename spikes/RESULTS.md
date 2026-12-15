# Bet A results (Cloud vs Homelab)

| Spike | Cloud | Homelab |
| --- | --- | --- |
| Mic + playback | harness ready | pending HTTPS/mic |
| VAD + hangover | PASS unit | — |
| CPU STT | harness only | pending authoritative |
| CPU TTS | stub TTFA + Piper A/B harness | Piper FAIL (not practice path) |
| Kokoro British TTS | TTFA~650–700ms RTF~0.2 (CPU) | GO: default `bf_isabella`; alt `bf_emma`; pin `kokoro-onnx==0.6.1` |
| E2E budget | stub PASS (~1.5s) | pending real STT/TTS |
| Barge-in | PASS state machine | pending real playback |
| Transport | harness ready | pending wss |
| Local PII | PASS r=1.0 p=1.0 | — |

Gate: Homelab e2e p50 + Brian voice quality + PII PASS. No GPU lease mutate.
**Voice subjective (2026-12-15):** GO — Bet B unblocked on voice. Piper not practice TTS.
