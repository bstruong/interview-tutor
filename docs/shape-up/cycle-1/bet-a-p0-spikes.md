# Bet A — Voice loop + local PII spikes

**Draft** · Small Batch (1–3 agent-days Cloud; Homelab at check-ins) · Cycle 1

## Problem

Betting a spoken coach without knowing mic→VAD→STT→TTS→transport latency,
barge-in behavior, and local transcript redaction wastes the cycle. Spikes only —
no product chrome, no hosted graders.

## Appetite / circuit breaker

Small Batch. Hard stop when spent. Ship finished spike notes only; do not open
Bet B or S2–S5 on this appetite without Brian re-betting.

**Safety:** any spike that acquires `<gpu-lease-name>`, wakes/scales the shared
LLM, or restarts GPU workloads is **Homelab, human-run only**. Never restart the
shared LLM mid-session. Prefer stubs/fixtures for e2e turn timing until Bet B.

## Solution sketch

```text
browser mic → PCM → WS/ActionCable → inference sidecar
  → VAD(+hangover) → CPU STT → transcript
  → (stub or local coach text) → CPU TTS → playback
  → barge-in stops TTS / resets turn
local redactor(regex/NER) on spoken-style text → recall/precision/latency
```

Intent from build-plan spikes A/C/D/G + voice vertical (VAD, transport, barge-in,
e2e budget). Lease/LLM wake and busy-lease UX live with **Bet B**, not here.

## Pass / fail (voice + PII)

| Spike | Pass | Fail / kill |
| --- | --- | --- |
| **Mic + playback** | `getUserMedia` + speaker round-trip in secure context | No mic / mixed-content → fix CA/HTTPS before product UI |
| **VAD + hangover** | End-of-utterance detected; hangover avoids mid-phrase cut | Chronic cutoffs or never-ends → reshape defaults |
| **CPU STT** | Median ≤~3–5s on ~20s answer; usable accuracy; RTF ≪ 1 on short turns | Median >8s or unusable text → reshape model/chunking; **never** cloud STT |
| **CPU TTS** | Time-to-first-audio acceptable on 2–4 sentence reply; subjective quality OK. **Homelab 2026-12-15:** Piper FAIL; practice path = Kokoro `bf_isabella` (alt `bf_emma`); pin `kokoro-onnx==0.6.1` | Must wait full text + multi-second gap → redesign chunking |
| **E2E turn budget** | Coach-start within ~6–8s p50 (stub LLM OK) | Routinely >8s with no reshape plan → circuit-breaker reshape |
| **Barge-in** | User speech stops playback and accepts new turn | Talk-over ignored / crash → must fix before product path |
| **Transport** | WS/ActionCable audio frames to sidecar stable under load | Drops/timeouts → fix before UI chrome |
| **Local PII** | Fixtures strip email/phone/company; measured recall/precision + latency on spoken-style text | Raw PII left in would-be egress body → block hosted path later; Local-only voice still OK |

**Voice proven (gate for deferred hosted work + Bet B):** e2e turn budget pass **and**
Brian subjective voice-quality sign-off **and** local PII metrics pass.
**Voice subjective (2026-12-15):** GO — Bet B unblocked on voice.

## Rabbit holes / no-gos

UI polish · Rails product features · cloud STT/TTS · hosted graders · live hosted
egress calls · spend caps · coding sandbox · unsupervised lease/LLM mutate ·
inventory/secrets in git.

## Cloud scopes

| Scope | Done-when |
| --- | --- |
| Fixture WAVs + STT/TTS bench harness | Offline timings (non-authoritative vs Homelab CPU) |
| Sidecar WS protocol + VAD defaults (unit/integration) | Frames in → utterance events out; hangover covered |
| Local redactor | Regex/NER fixtures green; recall/precision + latency logged |
| Spike notes | Kill/go table filled (placeholders only) |

## Homelab scopes

| Scope | Who | Done-when |
| --- | --- | --- |
| Authoritative STT/TTS + e2e budget | Operator | Numbers on real CPU; pass/fail table filled |
| HTTPS mic + playback + transport | Operator | Mic works with trusted CA; WS stable to sidecar |
| Barge-in on real playback | Operator | Interrupt stops audio; new turn accepted |
| Lease/LLM mutate (if touched) | **Human-run only** | No mid-session restart; prefer defer to Bet B |

## Deferred until voice is proven

Kept for later pitches — **not deleted**:

| Item | Why deferred |
| --- | --- |
| Hosted-LLM graders / dual-judge drift | Score calibration after voice feel is real |
| Hosted call path via egress proxy | Needs redaction (in-scope here) + voice gate first |
| Spend caps / budget controls | Only matters once hosted calls exist |

Gate: Bet A “voice proven” above. Local redaction stays **in** this bet; only
the live hosted call path and caps wait.

## Done definition

Spike notes with numbers + go/reshape/kill for Bet B and for pitching hosted
graders later. No product chrome required.
