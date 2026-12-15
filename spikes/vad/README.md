# Spike — VAD + hangover

**Pass:** end-of-utterance detected; hangover avoids mid-phrase cut.
**Fail:** chronic cutoffs / never-ends → reshape defaults.

```bash
python3 spikes/vad/test_vad.py
```

Defaults: 20 ms frames, start −35 / end −45 dBFS, hangover 400 ms, min speech
120 ms. Contract: PCM s16le mono @ 16 kHz → `{"event":"utterance_end","t_ms":…}`.
