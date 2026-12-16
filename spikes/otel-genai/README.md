# Spike — on-machine GenAI tracing (Phoenix)

**Pick:** self-hosted Arize Phoenix. **Reject:** paid SaaS / Langfuse Cloud.

## Why Phoenix (not Langfuse)

| | Phoenix | Langfuse self-host |
| --- | --- | --- |
| Ops | One process; SQLite default | Postgres + ClickHouse + Redis + blob |
| OTel | OTLP `/v1/traces` + gRPC; maps `gen_ai.*` | OTLP `/api/public/otel` + API keys |
| Fit | Solo Homelab, thin spike | Heavier; revisit for multi-user evals |

Phoenix ELv2: free own self-host; do not offer as managed SaaS (N/A).

## Cloud vs Homelab

- **Cloud/CI:** `OTEL_GENAI_TRACING` off. Agents never open Homelab UI.
- **Homelab:** optional flag; Phoenix on loopback; placeholders only
  (`http://127.0.0.1:6006`, `http://192.0.2.x:6006`). No inventory in git.

## Scrub / wiring

- `Voice::PiiScrub` on prompt/completion; never PCM/WAV/audio paths; truncate text.
- `Ai::GenaiTracer` wraps `ChatClient#stream_chat` when `OTEL_GENAI_TRACING=1`
  (null sink default; `MemorySink` in tests). Homelab follow-up: OTel Ruby OTLP → Phoenix.

## Pass / Fail

- **Pass:** default-off; scrubbed spans when on; Phoenix rationale; no inventory.
- **Fail:** paid SaaS; Cloud needs Homelab UI; raw audio / unsanitized PII in spans.
