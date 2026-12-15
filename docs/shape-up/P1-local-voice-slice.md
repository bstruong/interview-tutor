# Pitch 1 — Local voice loop vertical slice

**Cycle 1 bet.** Appetite: **3 weeks** (week 1 = P0 spikes; weeks 2–3 = S1–S5).

## Problem

The learner needs to *speak* an answer on the private cluster, hear a local coach reply, and keep audio private — or the product thesis fails.

## Solution (fat marker)

```text
HTTPS UI (trusted CA) → mic → inference WS → VAD → CPU STT
     → transcript turn → local LLM (lease held) → stream text
     → Piper → speaker
     → persist attempt (Local only) → discard PCM
Busy lease → banner + wait (no hosted required in this bet)
Minimal deploy: web + postgres + inference + ingress + lease RBAC
```

## Rabbit holes

Perfect barge-in; hybrid egress; mastery charts; coding editor; pixel polish; a second GPU stack.

## No-gos

Hosted egress; multi-question curriculum; answer bank; Cloud-assisted mode; extra languages beyond the later pitches.

## Circuit breaker

At end of week 3: either (a) one real practice answer works end-to-end under Local only, or (b) stop and reshape — do **not** quietly add a week. Partial scopes may ship if independently done.

## Done-when

One spoken practice answer: mic → STT → local LLM → Piper → persist attempt / discard PCM on the private cluster, under Local only.
