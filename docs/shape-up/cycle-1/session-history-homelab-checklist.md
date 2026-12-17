# Session history — Homelab migrate checklist

**cloud** shipped migration + History UI; **homelab** migrates at check-in.
Placeholders only. Cloud must **not** apply cluster changes or wake `<llm-endpoint>`.

## Migrate / verify

1. Pull tip; `bin/rails db:migrate` on Homelab Postgres
2. Tables: `practice_sessions`, `practice_attempts.practice_session_id` — **no** pcm/audio/wav columns
3. Voice → ≥2 Speaks → **Save & leave** → **History** list + detail (You / F.R.I.D.A.Y. + final buffer)
4. No audio replay / media blobs

## Operator fill-in

Date (America/Los_Angeles):  
`db:migrate` / History / no-audio: PASS / FAIL  
Notes (placeholders only):
