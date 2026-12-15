# Bet C — One spoken Local-only vertical slice

**Bet** (Brian LGTM 2026-12-15 America/Los_Angeles) · Small Batch (1–3
agent-days Cloud; Homelab at check-ins) · Cycle 1  
**Unblocked by:** Bet A **GO** (voice + local PII) **and** Bet B **GO** (lease +
LLM stream). Personal / non-monetized; legal neural presets only — no MCU
likeness cloning.

## Problem

A and B proved the pieces. The thesis still fails until one spoken practice
answer runs end-to-end Local-only: STT → scrub → lease/LLM → Kokoro → persist
attempt / discard PCM.

## Appetite / circuit breaker

**Small Batch** (1–3 agent-days). Hard stop; no auto-extend; no Hybrid /
graders / S2–S5 polish. Fallback: split C1 (e2e without Rails persist) + C2
(thin session + discard PCM) — still ≤2 in flight after Brian re-bets.

## Solution sketch

```text
HTTPS mic → PCM → WS → sidecar → VAD → CPU STT → transcript
  → local PII scrub → tutor holder begin (CAS <gpu-lease-name>)
  → stream POST <llm-endpoint>/v1/chat/completions
       (max_tokens ≥ 512 OR non-reasoning <coach-preset-id>)
  → sentence-chunk Kokoro bf_isabella (CPU) → playback
  → thin Rails attempt row (persist text; discard PCM)
busy/foreign → banner + wait (no steal) · Local only
```

TTS: Kokoro **`bf_isabella`** (en-gb) on CPU; alt `bf_emma`. Never acquires
`<gpu-lease-name>`. Piper is not the practice path.

**Coach preset gotcha (Bet B):** default preset emits `reasoning_content`
before `content` — need **`max_tokens ≥ 512`** or a **non-reasoning**
`<coach-preset-id>`, else the stream can end empty.

## Rabbit holes / no-gos

Hybrid / hosted graders / spend caps · S2–S5 chrome beyond thin session ·
mid-session LLM restart · lease steal · MCU cloning · UI polish · barge-in
perfectionism · undeclared third bet · lab inventory/secrets in git.

## Cloud scopes

| Scope | Done-when |
| --- | --- |
| Sidecar STT + PII scrub | Frames → transcript; redactor before LLM |
| Holder begin→stream→end | Reuses Bet B; busy fails closed |
| Kokoro sentence-chunk TTS | `bf_isabella` playback; CPU only |
| Thin Rails attempt | Persist attempt; discard PCM (tests) |
| Busy-lease banner | Signal only — no steal / no Hybrid |

## Homelab scopes

| Scope | Who | Done-when |
| --- | --- | --- |
| One spoken e2e turn | Operator (lease mutate **human-run**) | Mic→STT→scrub→stream→Kokoro→persist/discard |
| Coach preset / max_tokens | Operator | Non-empty `content` (`≥512` or non-reasoning) |
| Busy lease UX + HTTPS mic | Human / operator | Banner+wait; mic at `https://interview-tutor.<site>.local` |

## Done definition

One spoken Local-only answer on private infra; attempt persisted; PCM
discarded; lease released; busy fail-closed; visible coach `content`; Cloud
tests green (fixtures non-authoritative).

## Operator handoff (Homelab)

See [`bet-c-homelab-checklist.md`](./bet-c-homelab-checklist.md). Holder id;
`<gpu-lease-name>` / `<gpu-lease-namespace>`; `<llm-endpoint>`;
`<coach-preset-id>` + max_tokens decision; session scripts (not in git);
trusted CA. Apply / lease / LLM-restart / sealed-secrets = operator only.
