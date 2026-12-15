# Bet B — latency / quality notes (draft)

**Pass/fail for Brian.** Homelab fills authoritative rows. Cloud fixtures are
smoke only. Placeholders only in this public repo.

| Metric | Budget (draft) | Cloud fixture | Homelab | Pass? |
| --- | --- | --- | --- | --- |
| Lease begin (CAS) | TBD | n/a (MemoryBackend) | | |
| Time to first token | TBD | fixture instant | | |
| Full stream turn | TBD | fixture instant | | |
| Heartbeat RTT | TBD | n/a | | |
| Release | TBD | n/a | | |
| Stub coach quality (subjective) | usable / not | fixture text OK | | |

## Rules

- Never wake / restart shared LLM from Cloud agents
- Busy / foreign → fail closed (no steal)
- TTS path stays Kokoro `bf_isabella` on CPU (out of GPU lease)

## Operator fill-in

Date (America/Los_Angeles):  
Holder id:  
Notes:
