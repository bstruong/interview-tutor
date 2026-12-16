# Bet A spikes (Cycle 1)

Spike harnesses only — not Rails product chrome. Pass/fail:
[`docs/shape-up/cycle-1/bet-a-p0-spikes.md`](../docs/shape-up/cycle-1/bet-a-p0-spikes.md).

| Spike | Tag | Path |
| --- | --- | --- |
| Mic + playback | cloud harness; homelab HTTPS/mic | [`mic-playback/`](mic-playback/) |
| Fixtures | synthetic audio/text | [`fixtures/`](fixtures/) |
| VAD + hangover | cloud unit/integration | [`vad/`](vad/) |
| Local PII redactor | cloud metrics | [`pii/`](pii/) |
| CPU STT harness | cloud timings; homelab authoritative | [`stt/`](stt/) |
| CPU TTS + barge-in | cloud stub/state; Piper FAIL (not practice) | [`tts/`](tts/) |
| Kokoro British TTS A/B | cloud stub/CPU; GO `bf_isabella` / alt `bf_emma` | [`kokoro-tts/`](kokoro-tts/) |
| Transport + e2e budget | cloud harness; homelab WS/HTTPS | [`transport/`](transport/) |
| On-machine GenAI tracing | cloud scrub/noop; homelab Phoenix | [`otel-genai/`](otel-genai/) |

Rules: synthetic or openly licensed fixtures only; no paid APIs; pin versions +
licenses; placeholders only (`<site>.local`, `192.0.2.x`, `<llm-endpoint>`,
`<gpu-lease-name>`). Cloud agents never mutate shared GPU leases.
