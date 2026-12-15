# Architecture (scaffold)

High-level intent for Interview Tutor. All hostnames and lab identifiers are **placeholders**.

## Goals

- Voice-primary practice loop on private infrastructure
- Hybrid AI later: local-first for voice I/O and live turns; optional hosted **redacted text** for selected async tasks
- Rails 8 app + Postgres + background jobs (Solid Queue) + CPU inference sidecar (STT/TTS/VAD) + optional egress proxy

## Process topology (conceptual)

```text
Browser --HTTPS interview-tutor.<site>.local--> ingress
                                              |
         namespace <app-namespace>              |
         +-- web (Rails) <-- worker (Solid Queue)
         +-- postgres
         +-- inference (CPU VAD/STT/TTS) --> <llm-endpoint> /v1
         +-- egress-proxy (optional Hybrid) --> allowlisted APIs
         +-- Jobs: code runners (later)
```

## Rails domains (planned)

`users`, practice sets/questions, sessions, attempts, transcript turns, AI route rules, usage events, masteries, consent records. Cycle 1 only needs a thin session/attempt path (see Shape Up scopes).

## AI routing (planned)

`Ai::Router` resolves task + session policy → local adapters (CPU STT, Piper TTS, OpenAI-compatible local LLM) or hosted-via-egress after redaction. Kill switch forces local only.

## GPU lease

The tutor is a **client** of an existing local LLM service. It acquires/heartbeats/releases a configured lease (`<gpu-lease-name>` in `<gpu-lease-namespace>`) and never restarts or steals the GPU mid-session. STT/TTS stay on CPU by default so the single consumer GPU remains available for the LLM.

## Deploy

Production: plain Kubernetes manifests applied by the operator’s deploy tooling (not committed with real inventory here). Compose/`bin/dev` is laptop/dev only.
