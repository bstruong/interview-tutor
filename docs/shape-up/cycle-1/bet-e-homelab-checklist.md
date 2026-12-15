# Bet E — Homelab operator voice+editor e2e checklist

**cloud** drafts this; **homelab** fills it at morning/evening check-ins.
Placeholders only — never commit real hostnames, lease names, or secrets.
Operator session scripts stay **out of public git**. Cloud agents must **not**
wake `<llm-endpoint>` or mutate `<gpu-lease-name>`.

## Before mutate

1. Holder id (`GPU_LEASE_HOLDER_ID=<tutor-holder-id>`)
2. Env (operator-local `.env`, never commit): `GPU_LEASE_NAME=<gpu-lease-name>`,
   `GPU_LEASE_NAMESPACE=<gpu-lease-namespace>`,
   `LLM_BASE_URL=http://<llm-endpoint>:8080/v1`,
   `LLM_MODEL=<coach-preset-id>`, `LLM_MAX_TOKENS=512` (or non-reasoning preset),
   `AI_MODE=local_only`
3. Trusted CA for `https://interview-tutor.<site>.local` (mic needs HTTPS)
4. TTS Kokoro `bf_isabella` on **CPU** — must not acquire the GPU lease
5. Do **not** restart the shared LLM mid-session

## One voice+editor e2e session (human-run)

1. Open voice workspace; load easy DSA fixture; edit CodeMirror buffer
   (optional selection/cursor)
2. Mic → PCM → sidecar → VAD → STT → local PII scrub (`transcript_ready`)
3. Spoken coach turn **must** include live buffer (+ optional selection/cursor)
4. Tutor holder begin / CAS — fail closed if busy/foreign (**never steal**)
5. Stream `POST <llm-endpoint>/v1/chat/completions` with `max_tokens≥512`
   **or** non-reasoning `<coach-preset-id>`; confirm non-empty visible `content`
   that can hint/advise on the buffer
6. Sentence-chunk Kokoro `bf_isabella` playback (CPU)
7. Persist practice attempt text; confirm PCM discarded
8. End / release lease; confirm holder cleared
9. Confirm right panel has **no** text chat input / Send composer

## Busy lease UX

1. Hold lease as another holder
2. Expect busy banner / wait signal — no steal, no hosted fallback
3. Release foreign hold; retry succeeds

## Operator fill-in

Date (America/Los_Angeles):  
Holder id: `<tutor-holder-id>`  
Coach preset / max_tokens choice:  
Voice+editor e2e (buffer on turn → spoken reply → Kokoro): PASS / FAIL  
Busy UX: PASS / FAIL  
No coach text composer: PASS / FAIL  
Brian GO / KILL:  
Notes (placeholders only):
