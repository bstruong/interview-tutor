# Bet B — Homelab operator checklist

**cloud** drafts this; **homelab** fills it. Placeholders only — never commit
real hostnames, lease names, or secrets. Operator session scripts stay
**out of public git**.

TTS (Kokoro `bf_isabella`) is CPU-only and must **not** acquire
`<gpu-lease-name>`.

## Before mutate

1. Confirm holder id (`GPU_LEASE_HOLDER_ID`) for this session
2. Confirm env (operator-local `.env`, never commit): `GPU_LEASE_NAME=<gpu-lease-name>`,
   `GPU_LEASE_NAMESPACE=<gpu-lease-namespace>`,
   `GPU_LEASE_HOLDER_ID=<tutor-holder-id>`,
   `LLM_BASE_URL=http://<llm-endpoint>:8080/v1` (or https via trusted CA).
   TTS Kokoro `bf_isabella` stays on CPU and must not use the GPU lease.
3. RBAC: lease **patch** + Deployment scale **subresource** only
4. Do **not** restart the shared LLM mid-session

## Run (human-only)

1. Begin / CAS acquire `<gpu-lease-name>` — fail closed if busy or foreign
2. Stream `POST <llm-endpoint>/v1/chat/completions` into tutor chat turn.
   Default `<coach-preset-id>` may emit `reasoning_content` before `content` —
   use `max_tokens≥512` or a non-reasoning preset so the tutor does not see an
   empty stream (see latency notes).
3. Heartbeat while held
4. End / release; confirm holder cleared
5. Busy vs foreign: expect clear signal; **never steal**

## Latency / quality notes

Authoritative Homelab fill-in (incl. reasoning vs visible-token gotcha):
[`bet-b-latency-notes.md`](./bet-b-latency-notes.md). Cloud fixture timings are
non-authoritative.
