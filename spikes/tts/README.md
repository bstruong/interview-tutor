# Spike — CPU TTS + barge-in

**TTS pass:** TTFA OK on 2–4 sentence reply. **Barge-in:** speech stops playback.

**Practice voice path:** Piper is **not** the practice TTS (Homelab subjective
FAIL). Use Kokoro `bf_isabella` / alt `bf_emma` — see [`../kokoro-tts/`](../kokoro-tts/).

```bash
python3 spikes/tts/barge_in_test.py
python3 spikes/tts/bench.py --stub
# Homelab Piper (MIT packaging via rhasspy/piper-voices):
python3 spikes/tts/bench.py --piper-bin piper --voice /path/to/voice.onnx
```

## Operator handoff (Homelab)

1. Install Piper + voice (not committed). Run `bench.py` with `--piper-bin` / `--voice`.
2. Paste TTFA ms into notes. Manual barge-in: speak during play → cancel + new turn.
3. Never wake `<gpu-lease-name>` for TTS.

## Multi-voice A/B (lessac-medium subjective FAIL)

CPU-only reshape: sample other MIT-packaged `en_US` Piper voices. Skip dataset
**NC** / non-MIT cards: `ryan-*` (CC BY-NC-SA), `danny-low` (CC BY-SA),
`libritts*` (CC BY). Curated A/B set: `amy-medium`, `joe-medium` (CC0),
`bryce-medium` (PD), `ljspeech-medium` (PD), `sam-medium` (Apache-2.0).

Download onnx + `.onnx.json` from HF `rhasspy/piper-voices` (placeholders only):

`https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_US/<name>/<quality>/en_US-<name>-<quality>.onnx`

Keep models under `spikes/tts/models/` and WAVs under `spikes/tts/out/` (gitignored).

```bash
python3 spikes/tts/voice_ab.py --stub
python3 spikes/tts/voice_ab.py --piper-bin piper \
  --voices-dir spikes/tts/models/piper --out-dir spikes/tts/out/voice-ab
```

TSV columns: `phrase_id voice ttfa_ms out_wav`. Listen; PASS/FAIL per voice; pick winner.
