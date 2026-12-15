# Cycle 1 — bet slate (draft)

Agents draft; **Brian edits/approves before betting.** Locked:
[`../README.md`](../README.md) — 2-week build + cool-down; Small Batch 1–3
agent-days or Big Batch full cycle; ≤2 bets; hard stop; Cloud/Homelab separate.

**Steer (2026-12-15):** Bet D Cloud shipped; Brian rejects typing chat as the
product. Next kill/go = **voice workspace** (left CodeMirror + live buffer;
right voice-only coach — mic + read-only transcript; **no** text chat) —
**all self-hosted** (local lease + `<llm-endpoint>` only; no hosted tokens;
**no sandbox**). Every pitch/draft includes a UI mock before Brian LGTM.

**Status (2026-12-15):** Bet A **done / GO** (voice + local PII; Kokoro
**`bf_isabella`** default, alt `bf_emma`; Piper not practice path). Bet B
**done / GO** (lease + LLM stream; busy fail-closed). Bet C **done / GO**
(spoken Local-only vertical slice). Bet D **Cloud shipped** (#36–#42);
typing-chat-as-product rejected → **Bet E** **Draft / Unbet** (voice
workspace + UI mock; no build until LGTM). TTS stays on CPU and does **not**
use `<gpu-lease-name>`.

## Brian — decide

1. **Bet A** — **done / GO**  
2. **Bet B** — **done / GO**  
3. **Bet C** — **done / GO**  
4. **Bet D** ([typing coach smoke](./bet-d-typing-coach-smoke.md)) — Cloud
   **shipped**; product reshape → Bet E  
5. **Bet E** ([voice workspace](./bet-e-voice-workspace.md) ·
   [UI mock](./bet-e-voice-workspace-mock.jpg)) — approve / edit / drop;
   confirm **Small Batch** (**Draft / Unbet** — no build until LGTM)  
6. Cap ≤2 in flight; circuit breaker: no auto-extend  
7. Shared GPU lease / LLM wake-mutate: **human-run only** (morning/evening);
   never restart the shared LLM mid-session  
8. Coach preset: `max_tokens ≥ 512` **or** non-reasoning `<coach-preset-id>`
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
| **D** | [Typing coach smoke (easy DSA)](./bet-d-typing-coach-smoke.md) | Small Batch | **Cloud shipped**; reshape → E |
| **E** | [Voice workspace (editor + spoken coach)](./bet-e-voice-workspace.md) | Small Batch | **Draft / Unbet** — Brian decide |

**Gate A → B → C → D Cloud:** cleared. **Gate → E:** draft kill/go for
voice+editor (no text chat). Homelab lease mutate stays human-run.

**Why Bet E now:** C = spoken without editor; D = editor+buffer without
voice — typing chat alone is not the product. E composes them before
sandbox / mastery / Hybrid appetite. Every pitch needs a UI mock before LGTM.

## Deferred (needs explicit later bet)

Do **not** open these inside Bet E:

- **Any hosted LLM / TTS / STT / graders** (zero hosted-token spend this bet)  
- Hosted-model call path through egress proxy  
- Hosted spend caps / budget runaway controls  
- Full coding sandbox / unprivileged Jobs (Pitch 5)  
- Excalidraw / whiteboard  
- Text chat composer in the coach panel (explicit product no-go)

**Why:** E is a self-hosted voice workspace smoke only; hosted spend,
graders, Hybrid, runners, and typing-chat UX wait for Brian’s GO/KILL.

## Not in cycle

S2–S5 product chrome · Hybrid hosted path · mastery · full coding sandbox ·
Excalidraw · cloud STT/TTS · second GPU LLM · restarting shared LLM
mid-session · MCU voice cloning. **Rabbit holes:** voice polish, UI polish,
undeclared third bets.
