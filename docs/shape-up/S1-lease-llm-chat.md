# Scope S1 — Lease + local LLM chat

| | |
| --- | --- |
| **Uphill** | RBAC / session scripts; wake latency |
| **Downhill** | Heartbeat / end wiring |
| **Done-when** | `begin` → stream chat completion → `end` from the tutor’s lease holder identity |

Depends on operator-owned lease tooling and an OpenAI-compatible `<llm-endpoint>`. Configuration via env (`GPU_LEASE_NAME`, `LLM_BASE_URL`, …) — no lab inventory in git.
