# Cycle 1 — bet slate (draft)

Agents draft; **Brian edits/approves before betting.** Locked:
[`../README.md`](../README.md) — 2-week build + cool-down; Small Batch 1–3
agent-days or Big Batch full cycle; ≤2 bets; hard stop; Cloud/Homelab separate.

**Steer (2026-12-15):** Spike focus = **voice loop + local PII redaction**.
Hosted-LLM graders / hosted call path / spend caps wait until voice is proven.

**Status (2026-12-15):** Bet A **done / GO** (voice + local PII; Kokoro
**`bf_isabella`** default, alt `bf_emma`; Piper not practice path). Bet B
**done / GO** (lease + LLM stream; busy fail-closed). **Bet C** is a
**proposed pitch only** — not bet until Brian approves. TTS stays on CPU and
does **not** use `<gpu-lease-name>`.

## Brian — decide

1. **Bet A** — **done / GO**  
2. **Bet B** — **done / GO**  
3. **Bet C** ([spoken Local-only vertical slice](./bet-c-spoken-vertical-slice.md)):
   approve, edit, or drop as next Small Batch  
4. Confirm Bet C **Small Batch** (or split C1/C2 if appetite too tight)  
5. Cap ≤2 in flight; circuit breaker: no auto-extend  
6. Shared GPU lease / LLM wake-mutate: **human-run only** (morning/evening);
   never restart the shared LLM mid-session  
7. Coach preset: `max_tokens ≥ 512` **or** non-reasoning `<coach-preset-id>`
   so streams are not empty (Bet B Homelab note)

**Operator handoff (Homelab):** holder id; `<gpu-lease-name>` /
`<gpu-lease-namespace>`; `<llm-endpoint>` via env; `<coach-preset-id>`;
operator session scripts (not in git); trusted CA for
`https://interview-tutor.<site>.local`; apply/lease/LLM-restart/sealed-secrets
= operator only. No secrets here.

## Slate (≤2 bets in flight)

| Bet | Pitch | Appetite | Status |
| --- | --- | --- | --- |
| **A** | [Voice + local PII spikes](./bet-a-p0-spikes.md) | Small Batch | **Done / GO** |
| **B** | [S1 lease + LLM chat](./bet-b-s1-lease-llm-chat.md) | Small Batch | **Done / GO** |
| **C** | [Spoken Local-only vertical slice](./bet-c-spoken-vertical-slice.md) | Small Batch | **Proposed pitch** — not bet until Brian approves |

**Gate A → B:** cleared. **Gate A+B → C:** A and B GO unblock wiring one spoken
turn; C still waits on Brian’s bet.

**Why not full P1 (S2–S5 chrome):** spoken-answer done-when fits one Small Batch
vertical slice; S2–S5 product chrome and Hybrid wait for cool-down reshape.

## Deferred (needs explicit later bet)

Voice gate cleared; do **not** open these inside Bet C:

- Hosted-LLM graders / dual-judge scoring drift  
- Hosted-model call path through egress proxy  
- Hosted spend caps / budget runaway controls  

**Why:** Hybrid quality and score calibration wait for an explicit hosted pitch;
local redaction stays in A; live hosted call + caps stay out of C.

## Not in cycle

S2–S5 product chrome · Hybrid hosted path · mastery · coding · cloud STT/TTS ·
second GPU LLM · restarting shared LLM mid-session · MCU voice cloning.
**Rabbit holes:** UI polish, barge-in perfectionism, undeclared third bets.
