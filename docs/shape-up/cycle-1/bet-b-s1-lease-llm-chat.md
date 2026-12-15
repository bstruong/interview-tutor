# Bet B — S1 lease + local LLM chat

**Bet** · Small Batch (1–3 agent-days) · Cycle 1  
**Unblocked:** Bet A **voice GO** (2026-12-15) — Kokoro CPU TTS gate cleared.
Default practice voice: **`bf_isabella`** (en-gb); optional alternate `bf_emma`.
TTS stays on **CPU** and does **not** use `<gpu-lease-name>`. Remaining Bet A
Homelab fills (e2e p50, HTTPS/mic, etc.) continue at check-ins and do not block
this bet’s Cloud work. Homelab lease mutate remains **human-run only**. Personal
/ non-monetized; legal neural presets only — no MCU likeness cloning.

## Problem

Need a client of the existing local LLM: acquire `<gpu-lease-name>`, stream
from `<llm-endpoint>`, wire the reply into tutor chat (stub graded coaching
OK), heartbeat, then release — no GPU steal, no mid-session restart of the
shared service. Voice I/O and local redaction shipped under Bet A; this bet
owns lease + streaming chat only.

## Appetite / circuit breaker

**Small Batch** preferred. Hard stop when spent. Partial OK (Cloud client +
tests green; Homelab begin→stream→end at morning/evening check-in). At end:
done, or stop/reshape — **no auto-extend**, no pulling S2–S5 or hosted graders
in. Promote to Big Batch only if Brian finds lease RBAC + wake latency need
the full cycle; default stays Small.

## Solution sketch

```text
tutor holder → begin (CAS <gpu-lease-name> / <gpu-lease-namespace>)
  → stream POST <llm-endpoint>/v1/chat/completions
  → tokens → tutor chat turn (stub coach / graded reply OK)
  → heartbeat while held → end/release
busy / foreign holder → fail closed (no steal)
env only: LLM_BASE_URL, GPU_LEASE_NAME, GPU_LEASE_NAMESPACE, …
TTS path (Bet A): Kokoro bf_isabella on CPU — never acquires the GPU lease
```

Client of the existing OpenAI-compatible local stack only — not a second LLM
Deployment. Prefer the operator session contract for mutate/wake. Graded
coaching quality can stay stubbed; latency/quality notes for Brian are the
pass/fail artifact.

## Rabbit holes / no-gos

- Never restart the shared LLM mid-session
- Never steal a foreign / busy `<gpu-lease-name>`
- No hosted graders / hosted egress / spend caps yet
- Public-repo hygiene: placeholders only (`<gpu-lease-name>`,
  `<gpu-lease-namespace>`, `<llm-endpoint>`, `<site>.local`) — no real
  inventory, hostnames, or secrets in git / PR text
- Full voice-loop polish · UI chrome · Hybrid busy-fallback · broad RBAC ·
  private operator scripts committed · S2–S5 · cloud STT/TTS · curriculum /
  scoring product · coding sandbox · MCU voice cloning

## Cloud scopes

| Scope | Done-when |
| --- | --- |
| Lease client + env | `LLM_BASE_URL` / `GPU_LEASE_NAME` / `GPU_LEASE_NAMESPACE`; no lab inventory in git |
| Streaming chat into tutor | Short stream vs stub/fixture in CI; tokens reach a chat turn (stub coach OK). See [latency notes](./bet-b-latency-notes.md) for Homelab `reasoning_content` / `max_tokens` gotcha |
| Heartbeat / end FSM | Begin → heartbeat → end tested; busy / foreign fails closed |
| Latency / quality notes | Pass/fail table drafted for Brian (fixture timings OK; Homelab fills authoritative) |

## Homelab scopes

| Scope | Who | Done-when |
| --- | --- | --- |
| Acquire / release runbook + scripts | **Human-run** | Documented + scripted begin→end for `<gpu-lease-name>` (scripts stay operator-local, not in public git) |
| Begin → stream → end | **Human-run** mutate/wake | Reply streamed into tutor chat; lease released |
| Busy vs foreign | Human if mutate | Clear signal; no steal |
| Latency / quality notes | Operator | Pass/fail numbers vs local LLM for Brian |
| RBAC | Operator | Lease patch + scale **subresource** only |

## Done definition

1. Lease acquire/release **documented and scripted** for Homelab (operator-held
   scripts; public docs use placeholders only)
2. Streaming chat turn works **end-to-end** against the local LLM
   (`begin` → stream → tutor chat → `end`)
3. Pass/fail **latency / quality notes** for Brian (Homelab authoritative;
   Cloud fixtures non-authoritative)
4. Cloud FSM tests green; busy / foreign lease fails closed

TTS remains Kokoro `bf_isabella` on CPU and is out of this bet’s GPU path.
