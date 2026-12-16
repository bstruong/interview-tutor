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

## Debug: red “Spoken turn failed…” (empty transcript)

UI string is raised only in `voice_mic_controller.js` when `POST /voice/spoken_turns`
returns **non-OK and not 503** (swap skipped → transcript stays empty). Busy lease
is **503** and must show the busy banner, not this string.

| Likely cause | What to check (placeholders) |
| --- | --- |
| STT down / bad env | `VOICE_STT_BACKEND=http`, `VOICE_STT_URL=http://<stt-endpoint>/…`; curl STT; Puma logs for `Voice STT` flash |
| TTS misconfig | `VOICE_TTS_BACKEND=kokoro`, `VOICE_TTS_MODEL` / `VOICE_TTS_VOICES`; CPU only |
| Lease / LLM | `GPU_LEASE_*`, `LLM_BASE_URL=http://<llm-endpoint>:8080/v1`, `LLM_MODEL=<coach-preset-id>`, `LLM_MAX_TOKENS≥512` or non-reasoning preset; empty visible `content` → flash |
| Markup / tip | Confirm git tip **includes #71** (`d7b87d0`+). #71 only fixes fence HTML after a **successful** turn — it does **not** cause this red string. Missing #71 ⇒ code blocks look wrong, not “Spoken turn failed.” |
| Mic / HTTPS | Trusted CA for `https://interview-tutor.<site>.local`; other mic errors use different copy |

After pull of the spoken-turn UX fix: status should show the **server flash** (STT/TTS/LLM) instead of the opaque fallback.

## Operator fill-in

Date (America/Los_Angeles):  
Holder id: `<tutor-holder-id>`  
Git tip includes #71 (markup): YES / NO (`git merge-base --is-ancestor d7b87d0 HEAD`)  
Coach preset / max_tokens choice:  
Voice+editor e2e (buffer on turn → spoken reply → Kokoro): PASS / FAIL  
Busy UX: PASS / FAIL  
No coach text composer: PASS / FAIL  
Brian GO / KILL:  
Notes (placeholders only):
