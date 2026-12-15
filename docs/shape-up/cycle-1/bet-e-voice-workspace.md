# Bet E — Voice workspace (editor + spoken coach)

**Bet** (Brian LGTM 2026-12-15 America/Los_Angeles) · Small Batch (1–3
agent-days Cloud; Homelab at check-ins) · Cycle 1  
**Unblocked by:** A/B/C **GO** · D Cloud **shipped** (#36–#42). Personal /
non-monetized; legal neural presets only.

## UI mock (required before LGTM)

![Bet E voice workspace mock — left CodeMirror + DSA, right mic + read-only transcript + coach speaking, no text chat input](./bet-e-voice-workspace-mock.jpg)

Left: CodeMirror + easy DSA. Right: **voice-only** coach (mic, speaking
state, read-only transcript). **No** text chat input / Send composer.

**Hard constraint — all self-hosted MVP:** no hosted LLM / TTS / STT /
graders. Coach = **local lease + `<llm-endpoint>` only**. Placeholders only
(`<llm-endpoint>`, `<gpu-lease-name>`, `<coach-preset-id>`, `<site>.local`).

**Hard requirement — voice-first panel (Brian):** left = CodeMirror (always
attached). Right = mic + spoken coach + **read-only** transcript — **no**
text chat input (“I'd just use Gemini if that's the case.”). Every spoken
turn **MUST** include live buffer (+ optional selection/cursor). No sandbox
runner; no hosted tokens.

## Problem

Bet C proved spoken Local-only without an editor. Bet D proved editor + live
buffer + local chat **without** voice — Brian rejects that as the product.
Thesis fails until one session is code left + **speak** with coach right,
PCM discarded, all self-hosted. Fail → **KILL**; succeed → **GO**.

## Appetite / circuit breaker

**Small Batch** (1–3 agent-days). Hard stop. Brian one session → **GO**/**KILL**.

## Solution sketch

```text
Rails page (reuse Bet D shell)
  left:  CodeMirror 6 (shared; always attached)
  right: voice coach — mic only; read-only transcript; NO text input
  → HTTPS mic → PCM → WS → sidecar → VAD → CPU STT → transcript
  → local PII scrub → tutor holder begin (CAS <gpu-lease-name>)
       → stream POST <llm-endpoint>/v1/chat/completions
            (max_tokens ≥ 512 OR non-reasoning <coach-preset-id>)
            + live buffer (+ optional selection/cursor) every turn
       → sentence-chunk Kokoro bf_isabella (CPU) → playback
  → thin Rails attempt (persist text; discard PCM) → end/release
busy/foreign → banner + wait (no steal) · Local / self-hosted only
```

Compose Bet C spoken path + Bet D editor/buffer/busy banner. Strip coach text
composer. TTS: Kokoro **`bf_isabella`** (alt `bf_emma`) on CPU; never
acquires `<gpu-lease-name>`; Piper not practice path; pin
`kokoro-onnx==0.6.1`. Bet B gotcha: `max_tokens ≥ 512` or non-reasoning
`<coach-preset-id>` else empty `content`.

## Rabbit holes / no-gos

Hosted anything · **coach text chat input** · Excalidraw · graders · Hybrid ·
spend caps · S2–S5 chrome · sandbox / Jobs · multi-problem bank · UI polish ·
barge-in perfectionism · mid-session LLM restart · lease steal · MCU cloning ·
lab secrets in git · undeclared third bet.

## Cloud scopes

| Scope | Done-when |
| --- | --- |
| Voice workspace page | Left CodeMirror + right voice panel; reuse Bet D DSA fixture |
| Right panel voice-only | Mic + read-only transcript; **no** text chat input |
| Spoken turn + buffer | Mic→STT→scrub→lease/LLM; buffer on every turn; `max_tokens ≥ 512` |
| Kokoro + PCM discard | `bf_isabella` playback; persist text; discard PCM (tests) |
| Busy-lease + CI | Fail-closed banner; tests assert no text-input + buffer-on-turn |

## Homelab scopes

| Scope | Who | Done-when |
| --- | --- | --- |
| Voice+editor e2e | Operator (lease mutate human-run) | Edit→speak→STT→scrub→stream (buffer)→Kokoro→persist/discard→release |
| Preset / max_tokens | Operator | Non-empty spoken `content` that can advise on buffer |
| HTTPS mic + busy UX | Human / operator | Mic at `https://interview-tutor.<site>.local`; banner+wait |
| Brian kill/go | Brian | One session; **GO** or **KILL** |

## Done definition

One all-self-hosted voice workspace session: CodeMirror → mic → STT → scrub →
buffer-on-turn stream → Kokoro → persist text · discard PCM · release lease ·
busy fail-closed · **no** right-panel text composer · Cloud tests green →
Brian **GO**/**KILL**. Fail if hosted call, missing buffer, text chat
composer, or sandbox on this appetite.

## Operator handoff (Homelab)

See [`bet-e-homelab-checklist.md`](./bet-e-homelab-checklist.md). Holder id;
`<gpu-lease-name>` / `<gpu-lease-namespace>`; `<llm-endpoint>`;
`<coach-preset-id>` + max_tokens decision; session scripts (not in git);
trusted CA for `https://interview-tutor.<site>.local` if Homelab HTTPS.
Apply / lease / LLM-restart / sealed-secrets = operator only. Cloud agents
must **not** mutate GPU lease or hit Homelab LLM.
