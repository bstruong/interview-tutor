# Cycle 1 — bet slate (draft)

Agents draft; **Brian edits/approves before betting.** Locked:
[`../README.md`](../README.md) — 2-week build + cool-down; Small Batch 1–3
agent-days or Big Batch full cycle; ≤2 bets; hard stop; Cloud/Homelab separate.

**Steer (2026-12-15):** Voice + local PII + lease proven. Next kill/go =
**typing coach smoke** (easy DSA + CodeMirror) — **all self-hosted** (local
lease + `<llm-endpoint>` only; no hosted-token spend; **no sandbox runner**).
Every coach chat turn **must** include the live CodeMirror buffer (+ optional
selection/cursor) so the tutor can feedback / hint / advise / explain on the
code — before more product appetite.

**Status (2026-12-15):** Bet A **done / GO** (voice + local PII; Kokoro
**`bf_isabella`** default, alt `bf_emma`; Piper not practice path). Bet B
**done / GO** (lease + LLM stream; busy fail-closed). Bet C **done / GO**
(spoken Local-only vertical slice). **Bet D** — **draft** typing coach smoke
for Brian to bet / edit / drop. TTS stays on CPU and does **not** use
`<gpu-lease-name>` when voice is used.

## Brian — decide

1. **Bet A** — **done / GO**  
2. **Bet B** — **done / GO**  
3. **Bet C** — **done / GO**  
4. **Bet D** ([typing coach smoke](./bet-d-typing-coach-smoke.md)) — approve,
   edit, or drop; confirm **Small Batch**  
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
| **C** | [Spoken Local-only vertical slice](./bet-c-spoken-vertical-slice.md) | Small Batch | **Done / GO** |
| **D** | [Typing coach smoke (easy DSA)](./bet-d-typing-coach-smoke.md) | Small Batch | **Draft** — Brian decide |

**Gate A → B → C:** cleared. **Gate A+B+C → D:** draft kill/go before more
coding/product investment. Homelab lease mutate stays human-run.

**Why Bet D now:** spoken path is GO; Brian needs a typed DSA + tutor chat
feel test (live buffer on every coach turn; no runner) before sandbox /
mastery / Hybrid appetite.

## Deferred (needs explicit later bet)

Do **not** open these inside Bet D:

- **Any hosted LLM / TTS / STT / graders** (zero hosted-token spend this bet)  
- Hosted-model call path through egress proxy  
- Hosted spend caps / budget runaway controls  
- Full coding sandbox / unprivileged Jobs (Pitch 5)  
- Excalidraw / whiteboard  

**Why:** D is a self-hosted typing + local-LLM chat smoke only; hosted spend,
graders, Hybrid, and runners wait for an explicit later bet after Brian’s
GO/KILL.

## Not in cycle

S2–S5 product chrome · Hybrid hosted path · mastery · full coding sandbox ·
Excalidraw · cloud STT/TTS · second GPU LLM · restarting shared LLM
mid-session · MCU voice cloning. **Rabbit holes:** voice polish, UI polish,
undeclared third bets.
