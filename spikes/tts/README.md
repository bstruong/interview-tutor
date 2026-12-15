# Spike — CPU TTS + barge-in

**TTS pass:** TTFA OK on 2–4 sentence reply. **Barge-in:** speech stops playback.

```bash
python3 spikes/tts/barge_in_test.py
python3 spikes/tts/bench.py --stub
# Homelab Piper (MIT, en_US-lessac-medium):
python3 spikes/tts/bench.py --piper-bin piper --voice /path/to/voice.onnx
```

## Operator handoff (Homelab)

1. Install Piper + voice (not committed). Run `bench.py` with `--piper-bin` / `--voice`.
2. Paste TTFA ms into notes. Manual barge-in: speak during play → cancel + new turn.
3. Never wake `<gpu-lease-name>` for TTS.
