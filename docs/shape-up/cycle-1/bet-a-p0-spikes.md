# Bet A — P0 de-risk spikes

**Draft** · Small Batch (1–3 agent-days Cloud; Homelab at check-ins) · Cycle 1

## Problem

Betting voice without STT latency, lease→TTFT, HTTPS mic, and busy-lease numbers
wastes the cycle. Spikes only — no product chrome.

## Appetite / circuit breaker

Small Batch. Hard stop when spent. Ship finished notes only; do not open S1 on
this appetite without Brian re-betting.

## Solution sketch

```text
WAV fixtures → CPU STT bench → timings
human begin → <llm-endpoint> /v1 stream → end
chunks → Piper → time-to-first-audio
browser+CA → getUserMedia https://….<site>.local → PCM
10 Q&A → local vs hosted scores → drift note
foreign <gpu-lease-name> → busy/fail-closed (no steal)
redactor fixtures → dry-run
```

## Rabbit holes / no-gos

UI · Rails features · cloud STT/TTS · Hybrid proxy · coding sandbox ·
unsupervised lease/LLM mutate · inventory/secrets in git.

## Cloud scopes

| ID | Done-when |
| --- | --- |
| **G** | Redactor fixtures strip email/phone/company |
| **E†** | 10 Q&A + hosted-half scores (key in env) |
| **A†** | WAV + bench harness offline (timings non-authoritative) |
| Notes | Kill/go table filled (placeholders only) |

† Authoritative STT / local grades need Homelab.

## Homelab scopes

| ID | Who | Pass / kill |
| --- | --- | --- |
| **A** STT CPU | Operator | Pass ~3–5s median / ~20s audio. Kill >8s → reshape; never cloud STT |
| **B** lease→stream→end | **Human-run** | Pass usable TTFT (cold under 15–20s). Kill wake >60s / OOM / no release → block Bet B. Never restart shared LLM mid-session |
| **C** Piper overlap | Operator | Audio before full text (2–4 sentences) |
| **D** HTTPS mic | Operator | Mic works with trusted CA |
| **E** local dual-judge | Human if lease | Drift noted |
| **F** busy lease | **Human-run** | Clear busy; never steal |

**Gates:** A+D pass or reshape; B known before Bet B. C→Piper later; E/G→later.

## Done definition

Spike notes with numbers + go/reshape/kill for Bet B and deferring S2–S5.
