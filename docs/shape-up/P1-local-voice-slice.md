# Pitch 1 — Local voice loop vertical slice

**Cycle 1 bet.** Appetite: see [`README.md`](README.md) (**2 weeks + short cool-down**; Brian re-shapes vs locked cycle — earlier draft said 3 weeks).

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

At appetite end: either (a) one real practice answer works end-to-end under Local only, or (b) stop and reshape — do **not** quietly extend. Partial scopes may ship if independently done.

## Done-when

One spoken practice answer: mic → STT → local LLM → Piper → persist attempt / discard PCM on the private cluster, under Local only.
