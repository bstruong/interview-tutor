# Bet D — Typing coach smoke (easy DSA)

**Draft** · Small Batch (1–3 agent-days Cloud; Homelab at check-ins) · Cycle 1  
**Unblocked by:** Bet A **GO** · Bet B **GO** · Bet C **GO**. Personal /
non-monetized. Voice optional for this smoke — typing is the kill/go gate.

**Hard constraint — all self-hosted MVP:** validate the idea **before any
hosted-token spend**. No hosted LLM / TTS / STT / graders in this bet. Coach
path is **local lease + `<llm-endpoint>` only** (Bet B client).

## Problem

Voice + lease + spoken Local-only are proven. Before investing more product
appetite (or any hosted spend), Brian needs a **web app** where he types an
easy DSA answer in an editor and gets a real back-and-forth tutor reply via
the Bet B **local** lease/LLM path. If that feel fails, **KILL** further
coding/product bets; if it works, **GO**.

## Appetite / circuit breaker

**Small Batch** (1–3 agent-days). Hard stop; no auto-extend. At end: Brian
completes one typing session and records **GO** or **KILL** — no silent extend
into sandbox, graders, whiteboard, or hosted APIs.

## Solution sketch

```text
Rails page (auth OK if already present)
  → one easy DSA prompt (fixed fixture; original copy)
  → CodeMirror 6 editor (type solution / notes)
  → chat turn: tutor holder begin (CAS <gpu-lease-name>)
       → stream POST <llm-endpoint>/v1/chat/completions
            (max_tokens ≥ 512 OR non-reasoning <coach-preset-id>)
       → visible coach content in-page (text; voice TTS optional skip)
  → heartbeat → end/release
busy/foreign → banner + wait (no steal) · Local / self-hosted only
```

Reuse Bet B lease/chat client and Bet C `max_tokens ≥ 512` / non-reasoning
coach gotcha. No runner/sandbox execution — coach reads typed text only.
No hosted model calls of any kind on this appetite.

## Rabbit holes / no-gos

**Hosted anything** (LLM / TTS / STT / graders / egress / token spend) ·
voice polish · Excalidraw / whiteboard · hidden-test graders / dual-judge ·
Hybrid · spend caps · S2–S5 product chrome · coding sandbox / unprivileged
Jobs · multi-problem bank · UI polish · mid-session LLM restart · lease steal ·
lab inventory/secrets in git.

## Cloud scopes

| Scope | Done-when |
| --- | --- |
| Rails typing page | One route/page; one easy DSA prompt fixture |
| CodeMirror 6 | Editor loads; typed buffer sent with chat turn |
| Chat turn via Bet B | begin→stream→end; `max_tokens ≥ 512`; visible `content` |
| Busy-lease signal | Reuse fail-closed banner; no steal |
| CI / fixtures | Page + stream stub/fixture tests green |

## Homelab scopes

| Scope | Who | Done-when |
| --- | --- | --- |
| One typing e2e session | Operator (lease mutate **human-run**) | Edit → send → streamed coach reply → lease released |
| Coach preset / max_tokens | Operator | Non-empty `content` (`≥512` or non-reasoning) |
| Brian kill/go | Brian | Completes one session; records **GO** or **KILL** |

## Done definition

Brian completes **one** typing coach session **all self-hosted** (local lease
+ `<llm-endpoint>` only; zero hosted-token spend): CodeMirror edit → chat turn
with visible coach `content` → lease released; busy fail-closed; then Brian
**GO** or **KILL**. Cloud tests green for the page + stream path (fixtures
non-authoritative). Any hosted LLM/TTS/STT/grader call = fail the bet.

## Operator handoff (Homelab)

Holder id; `<gpu-lease-name>` / `<gpu-lease-namespace>`; `<llm-endpoint>`;
`<coach-preset-id>` + max_tokens decision; session scripts (not in git);
trusted CA for `https://interview-tutor.<site>.local` if Homelab HTTPS.
Apply / lease / LLM-restart / sealed-secrets = operator only.
