# Bet C — Homelab operator e2e checklist

**cloud** drafts this; **homelab** fills it at morning/evening check-ins.
Placeholders only — never commit real hostnames, lease names, or secrets.
Operator session scripts stay **out of public git**. Cloud agents must **not**
wake `<llm-endpoint>` or mutate `<gpu-lease-name>`.

## Before mutate

1. Holder id (`GPU_LEASE_HOLDER_ID=<tutor-holder-id>`)
2. Env (operator-local `.env`, never commit): `GPU_LEASE_NAME=<gpu-lease-name>`,
   `GPU_LEASE_NAMESPACE=<gpu-lease-namespace>`,
   `LLM_BASE_URL=http://<llm-endpoint>:8080/v1`,
   `LLM_MODEL=<coach-preset-id>`, `LLM_MAX_TOKENS=512` (or non-reasoning preset)
3. Trusted CA for `https://interview-tutor.<site>.local` (mic needs HTTPS)
4. TTS Kokoro `bf_isabella` on **CPU** — must not acquire the GPU lease
5. Do **not** restart the shared LLM mid-session

## One spoken e2e turn (human-run)

1. Mic → PCM → sidecar → VAD → STT → local PII scrub (`transcript_ready`)
2. Tutor holder begin / CAS — fail closed if busy/foreign (**never steal**)
3. Stream `POST <llm-endpoint>/v1/chat/completions` with `max_tokens≥512`
   **or** non-reasoning `<coach-preset-id>`; confirm non-empty visible `content`
4. Sentence-chunk Kokoro `bf_isabella` playback (CPU)
5. Persist practice attempt text; confirm PCM discarded
6. End / release lease; confirm holder cleared

## Busy lease UX

1. Hold lease as another holder
2. Expect busy banner / wait signal — no steal, no Hybrid fallback
3. Release foreign hold; retry succeeds

## Operator fill-in

Date (America/Los_Angeles):  
Holder id: `<tutor-holder-id>`  
Coach preset / max_tokens choice:  
Spoken e2e: PASS / FAIL  
Busy UX: PASS / FAIL  
Notes (placeholders only):
