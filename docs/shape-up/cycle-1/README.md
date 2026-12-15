# Cycle 1 — bet slate (draft)

Agents draft; **Brian edits/approves before betting.** Locked:
[`../README.md`](../README.md) — 2-week build + cool-down; Small Batch 1–3
agent-days or Big Batch full cycle; ≤2 bets; hard stop; Cloud/Homelab separate.

**Steer (2026-12-15):** Spike focus = **voice loop + local PII redaction**.
Hosted-LLM graders / hosted call path / spend caps wait until voice is proven.

## Brian — decide

1. **Bet A** / **Bet B**: approve, edit, or drop  
2. Confirm both **Small Batch** (or promote one with reason)  
3. Cap at these two — no S2–S5 product chrome / Hybrid hosted path this flight  
4. Circuit breaker: no auto-extend  
5. Shared GPU lease / LLM wake-mutate: **human-run only** (morning/evening);
   never restart the shared LLM mid-session  
6. **Bet B vs A:** voice subjective gate **GO** (Homelab 2026-12-15): default
   practice TTS Kokoro `bf_isabella` (`en-gb`), alt `bf_emma`; Piper not the
   practice path. Bet B **unblocked on voice**. Remaining A items (e2e p50,
   HTTPS/mic, etc.) still fill on Homelab. Homelab lease mutate stays
   human-run only.

**Operator handoff (Homelab):** holder id; `<gpu-lease-name>` /
`<gpu-lease-namespace>`; `<llm-endpoint>` via env; operator session scripts (not
in git); trusted CA for `https://interview-tutor.<site>.local`;
apply/lease/LLM-restart/sealed-secrets = operator only. No secrets here.

## Slate (≤2 bets)

| Bet | Pitch | Appetite | Why |
| --- | --- | --- | --- |
| **A** | [Voice + local PII spikes](./bet-a-p0-spikes.md) | Small Batch | Prove mic→VAD→STT→TTS→transport + local redaction |
| **B** | [S1 lease + LLM chat](./bet-b-s1-lease-llm-chat.md) | Small Batch | Critical path after A; gated on A |

**Gate A → B:** Bet A pass = measured turn-latency within budget **and** Brian
subjective voice-quality sign-off **and** local redactor recall/precision/latency
pass. **Voice quality (2026-12-15):** signed off — Kokoro `bf_isabella` default;
Bet B unblocked on voice. Still complete A’s remaining Homelab measurements
before treating the full A→B gate as closed.

**Why not full P1 (S1–S5):** spoken-answer done-when assumed a longer appetite.
Two Small Batches fit the cap; S2–S5 wait for cool-down reshape.

## Deferred until voice is proven

Do **not** pitch until Bet A’s gate above clears (or Brian explicitly re-bets):

- Hosted-LLM graders / dual-judge scoring drift  
- Hosted-model call path through egress proxy  
- Hosted spend caps / budget runaway controls  

**Why:** Hybrid quality and score calibration are useless if the local voice loop
fails the feel test; prove STT/TTS/turn latency + local redaction first.
Local redaction fixtures stay **in** Bet A; only the live hosted call + caps
move out.

## Not in cycle

S2–S5 product chrome · full P1 spoken done-when · Hybrid hosted path · mastery ·
coding · cloud STT/TTS · second GPU LLM · restarting shared LLM mid-session.
**Rabbit holes:** UI polish, barge-in perfectionism, undeclared third bets.
