# Spike — WS transport + STT/PII path + e2e turn budget

**Transport:** PCM → VAD → stub/real STT → local PII scrub → `transcript_ready`.
**E2E:** coach-start ~6–8s p50 (stub LLM OK). Cloud STT is stub; Homelab may
swap faster-whisper — never acquires `<gpu-lease-name>`.

```bash
python3 spikes/transport/test_utterance_path.py
pip install 'websockets==14.1'   # BSD-3
python3 spikes/transport/sidecar.py &
python3 spikes/transport/load_test.py
python3 spikes/transport/e2e_budget.py
```

## Operator handoff (Homelab)

1. `wss://inference.<site>.local/…` with trusted CA; stream PCM; no drops.
2. Fill e2e p50 with real STT/TTS (stub LLM OK). Paste numbers only.
3. Confirm scrubbed `transcript_ready` before LLM. Never mutate `<gpu-lease-name>`.
