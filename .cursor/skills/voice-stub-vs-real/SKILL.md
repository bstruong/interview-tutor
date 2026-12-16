---
name: voice-stub-vs-real
description: >-
  Before debugging mic/audio on Interview Tutor voice, tell StubStt /
  KokoroTts.stub from real Homelab STT/TTS, and pick Cloud system e2e vs
  Homelab checklist reproduce. Use when transcripts look wrong, coach audio
  is silent, or Homelab spoken e2e fails.
---

# Voice stub vs real

Read this **before** chasing mic, WebM codecs, VAD, or sidecar audio.

## Stub tell-tales (Rails product path)

| Layer | Stub signal | Where |
| --- | --- | --- |
| STT | Learner text equals `Voice::StubStt::DEFAULT` (`"I am stuck on the hash-map approach for two sum."`) regardless of spoken phrase | `app/services/voice/stub_stt.rb` — `transcribe` **ignores** PCM bytes |
| STT wiring | `SpokenTurn` default `stt: StubStt.new`; create path omits `stt:` | `app/services/voice/spoken_turn.rb`, `app/controllers/voice/spoken_turns_controller.rb` |
| TTS | `tts: KokoroTts.stub` → `StubEngine` returns **silent zero samples** (not ONNX Kokoro) | `app/services/voice/kokoro_tts.rb` |
| Real STT class | Absent under `app/services/voice/` (spikes only) | Prefer fail-closed / explicit inject when Homelab expects real STT |

Mic upload can be honest (browser `MediaRecorder` → multipart `pcm`) and still yield stub transcript — stub is **server-side after** upload.

If UI “You:” is exactly `StubStt::DEFAULT`, stop audio debug: the STT inject is stub, not a mic failure.

## Reproduce split (no Cloud→Homelab tunnels)

| Where | What it proves | What it cannot prove |
| --- | --- | --- |
| **Cloud / CI** | Hotwire UX, buffer-on-turn, busy lease, coach fixture path via `test/system/voice_session_test.rb` + `VoiceSystemHelper` (stub mic, StubStt, fixture SSE, `KokoroTts.stub`) | Real STT transcript, real Kokoro playback, live `<llm-endpoint>` |
| **Homelab** | Human checklist: mic → real STT → scrub → lease/LLM → CPU TTS; placeholders only (`<llm-endpoint>`, `<gpu-lease-name>`, `<site>.local`) | Cloud agents must **not** wake Homelab LLM/lease or invent hostnames |

Cloud green ≠ spoken truth. Homelab accept only when a known spoken phrase yields a **non-**`StubStt::DEFAULT` learner line (and coach audio is non-silent when real TTS is wired).

## Agent checklist

1. Confirm stub vs real from code + learner text before audio forensics.
2. Reproduce Cloud bugs with system e2e / Minitest doubles; Homelab bugs via operator handoff + checklist (morning/evening check-in).
3. Public-repo hygiene: placeholders only; never commit real hosts, Tailscale/LAN IPs, lease names, or secrets.
4. Free tooling only — no paid STT/TTS/LLM APIs for this path.
