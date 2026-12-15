# Bet B — latency / quality notes

**Pass/fail for Brian.** Homelab fills authoritative rows. Cloud fixtures are
smoke only. Placeholders only in this public repo.

**Homelab GO (2026-12-15 America/Los_Angeles):** lease acquire/release PASS ·
streaming e2e PASS · busy/foreign fail-closed PASS. No mid-session LLM restart ·
no stolen lease · TTS stayed Kokoro `bf_isabella` on CPU.

| Metric | Budget (draft) | Cloud fixture | Homelab | Pass? |
| --- | --- | --- | --- | --- |
| Lease begin (CAS+wake+health) | TBD | n/a (MemoryBackend) | ≈7835ms | PASS |
| Time to first any (reasoning) | TBD | fixture instant | ≈179ms | note |
| Time to first token (visible `content`) | TBD | fixture instant | 7094ms | PASS |
| Full stream turn | TBD | fixture instant | 7543ms | PASS |
| Heartbeat RTT | TBD | n/a | | |
| Release | TBD | n/a | ≈812ms | PASS |
| Stub coach quality (subjective) | usable / not | fixture text OK | usable | PASS |

## Streaming gotcha (default `<coach-preset-id>`)

Default `<coach-preset-id>` at `<llm-endpoint>` emits `reasoning_content`
**before** `content`. Tutor chat turns only accumulate visible `content`.

- Set tutor-turn `max_tokens` **≥ 512**, **or**
- Use a **non-reasoning** coach preset

Else the stream can end (or look) empty to the tutor: reasoning burns the
token budget before any `content` delta. Homelab saw `first_any_ms≈179`
(reasoning) vs `first_token_ms≈7094` (first visible `content`).

## Rules

- Never wake / restart shared LLM from Cloud agents
- Busy / foreign → fail closed (no steal)
- TTS path stays Kokoro `bf_isabella` on CPU (out of GPU lease)
- Tutor streams: prefer non-reasoning preset, or `max_tokens≥512` if reasoning

## Operator fill-in

Date (America/Los_Angeles): 2026-12-15  
Holder id: `<tutor-holder-id>`  
Notes: GO with gotcha above; placeholders only — no real hostnames in git.
