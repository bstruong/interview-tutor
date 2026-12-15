# Spike — Kokoro CPU TTS (British female A/B)

**Tag:** cloud harness/timings; **homelab** subjective authority.

After Piper FAIL: legal UK female presets for a calm British-assistant vibe
(FRIDAY-*like* in prose only — **never** clone MCU / Kerry Condon / film audio).

## A/B voice IDs (`en-gb`)

From `hexgrad/Kokoro-82M` VOICES.md. UK female only; US skipped (UK exists).

`bf_emma` (best, B-) · `bf_isabella` (C) · `bf_alice` (D) · `bf_lily` (D)

## Licenses

Kokoro-82M weights + voices: **Apache-2.0**. `kokoro-onnx==0.6.1`: **MIT**.
Spike phrases: original. No trademarked likeness even for personal/homelab use.

## Install + run (CPU only)

Models not committed (`models/`, `*.onnx`, `*.bin`, `out/` gitignored).

```bash
python3 -m venv spikes/kokoro-tts/.venv && . spikes/kokoro-tts/.venv/bin/activate
pip install -r spikes/kokoro-tts/requirements.txt
mkdir -p spikes/kokoro-tts/models
# Download kokoro-v1.0.onnx + voices-v1.0.bin (kokoro-onnx model-files-v1.1) into models/

python3 spikes/kokoro-tts/voice_ab.py --stub   # CI/cloud plumbing
ONNX_PROVIDER=CPUExecutionProvider python3 spikes/kokoro-tts/voice_ab.py \
  --model spikes/kokoro-tts/models/kokoro-v1.0.onnx \
  --voices spikes/kokoro-tts/models/voices-v1.0.bin \
  --out-dir spikes/kokoro-tts/out/voice-ab
```

TSV: `phrase_id voice ttfa_ms rtf out_wav`. Listen; PASS/FAIL; winner or **NONE**.
Never wake `<gpu-lease-name>` / `<llm-endpoint>` for TTS.
