# Bet B — S1 lease + local LLM chat

**Draft** · Small Batch (1–3 agent-days) · Cycle 1  
**Depends:** Bet A **voice proven** gate (turn latency + subjective quality +
local PII pass) — or Brian waives. **Voice subjective (2026-12-15):** GO —
Kokoro `bf_isabella` default / `bf_emma` alt; Bet B **unblocked on voice**.
Homelab lease mutate remains **human-run only**.

## Problem

Need a client of the existing local LLM: acquire `<gpu-lease-name>`, stream
`<llm-endpoint>`, heartbeat, release — no GPU steal, no mid-session restart of
the shared service. Voice I/O and local redaction are Bet A’s job.

## Appetite / circuit breaker

Small Batch. Hard stop. Partial OK (Cloud client + tests; Homelab at check-in).
At end: done, or stop/reshape — **no auto-extend**, no pulling S2–S5 in.

## Solution sketch

```text
holder → begin (CAS <gpu-lease-name> / <gpu-lease-namespace>)
  → stream POST <llm-endpoint>/v1/chat/completions
  → heartbeat → end/release
busy/foreign → fail closed (no steal)
env only: LLM_BASE_URL, GPU_LEASE_NAME, …
```

Client only — not a second LLM stack. Prefer operator session contract.

## Rabbit holes / no-gos

Full voice loop · UI polish · Hybrid busy-fallback · broad RBAC · private
scripts in public git · S2–S5 · hosted graders / hosted egress calls / spend
caps · cloud STT/TTS · LLM restart · lease steal · curriculum/scoring/coding.

## Cloud scopes

| Scope | Done-when |
| --- | --- |
| Lease client + env | `LLM_BASE_URL` / `GPU_LEASE_NAME`; no lab inventory in git |
| Streaming chat | Short stream vs stub/fixture in CI |
| Heartbeat/end FSM | Begin→heartbeat→end tested; busy fails closed |

## Homelab scopes

| Scope | Who | Done-when |
| --- | --- | --- |
| Begin→stream→end | **Human-run** mutate/wake | Reply streamed; lease released |
| Busy vs foreign | Human if mutate | Signal; no steal |
| RBAC | Operator | Lease patch + scale **subresource** only |

## Done definition

Tutor holder **begin → stream → end** on private infra; Cloud FSM tests green;
busy lease fails closed.
