# Bet D — Homelab operator typing e2e checklist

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
3. Trusted CA for `https://interview-tutor.<site>.local` if Homelab HTTPS
4. Do **not** restart the shared LLM mid-session
5. Voice TTS optional / skip for this smoke

## One typing e2e session (human-run)

1. Open typing coach page; load easy DSA fixture
2. Edit CodeMirror buffer (and optional selection/cursor)
3. Send coach turn — payload **must** include live buffer (+ optional
   selection/cursor)
4. Tutor holder begin / CAS — fail closed if busy/foreign (**never steal**)
5. Stream `POST <llm-endpoint>/v1/chat/completions` with `max_tokens≥512`
   **or** non-reasoning `<coach-preset-id>`; confirm non-empty visible `content`
   that can hint/advise on the buffer
6. End / release lease; confirm holder cleared

## Busy lease UX

1. Hold lease as another holder
2. Expect busy banner / wait signal — no steal, no hosted fallback
3. Release foreign hold; retry succeeds

## Operator fill-in

Date (America/Los_Angeles):  
Holder id: `<tutor-holder-id>`  
Coach preset / max_tokens choice:  
Typing e2e (buffer on turn → code-aware reply): PASS / FAIL  
Busy UX: PASS / FAIL  
Brian GO / KILL:  
Notes (placeholders only):
