# Spike — CPU STT harness

**Pass:** median ≤~3–5s on ~20s answer; usable accuracy; RTF ≪ 1 on short turns.
**Fail:** median >8s or unusable text → reshape; **never** cloud STT.

Cloud timings are **non-authoritative** vs Homelab CPU. Pin:
`faster-whisper==1.1.0` (MIT) · model `tiny.en` (MIT-style Whisper weights).

```bash
python3 -m venv spikes/stt/.venv && . spikes/stt/.venv/bin/activate
pip install 'faster-whisper==1.1.0'
python3 spikes/fixtures/generate_synthetic_wav.py
# optional: espeak-ng -w spikes/fixtures/out/spoken.wav "This is a synthetic answer."
python3 spikes/stt/bench.py spikes/fixtures/out/tone_440.wav
```

Tone WAVs exercise plumbing only (garbage transcript OK). Use spoken fixtures
for accuracy judgments.

## Operator handoff (Homelab — authoritative)

1. Same venv + pin on the Homelab CPU host (placeholders only in notes).
2. Record or synthesize ~20s spoken English WAV @ 16 kHz mono.
3. `python3 spikes/stt/bench.py path/to/answer.wav --runs 5`
4. Paste median_s, RTF, transcript snippet into spike notes (no hostnames/IPs).
5. Do **not** claim the shared GPU; do not wake `<gpu-lease-name>`.
