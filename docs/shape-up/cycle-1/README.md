# Cycle 1 — bet slate (draft)

Agents draft; **Brian edits/approves before betting.** Locked:
[`../README.md`](../README.md) — 2-week build + cool-down; Small Batch 1–3
agent-days or Big Batch full cycle; ≤2 bets; hard stop; Cloud/Homelab separate.

## Brian — decide

1. **Bet A** / **Bet B**: approve, edit, or drop  
2. Confirm both **Small Batch** (or promote one with reason)  
3. Cap at these two — no S2–S5 / Hybrid / coding this flight  
4. Circuit breaker: no auto-extend  
5. Lease mutate / LLM wake: **human-run only** (morning/evening); never restart shared LLM mid-session  

**Operator handoff (Homelab):** holder id; `<gpu-lease-name>` /
`<gpu-lease-namespace>`; `<llm-endpoint>` via env; operator session scripts (not
in git); trusted CA for `https://interview-tutor.<site>.local`;
apply/lease/LLM-restart/sealed-secrets = operator only. No secrets here.

## Slate (≤2 bets)

| Bet | Pitch | Appetite | Why |
| --- | --- | --- | --- |
| **A** | [P0 spikes](./bet-a-p0-spikes.md) | Small Batch | Kill/go before product path |
| **B** | [S1 lease + LLM chat](./bet-b-s1-lease-llm-chat.md) | Small Batch | Critical path without STT/TTS/UI |

**Why not full P1 (S1–S5):** spoken-answer done-when assumed a longer appetite.
Two Small Batches fit the cap; S2–S5 wait for cool-down reshape. Gate B on A’s
wake/TTFT.

## Not in cycle

S2–S5 · full P1 spoken done-when · Hybrid · mastery · coding · cloud STT/TTS ·
second GPU LLM · restarting shared LLM mid-session. **Rabbit holes:** UI polish,
barge-in perfection, Hybrid proxy, undeclared third bets.
