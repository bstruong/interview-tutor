# Shape Up (solo-adapted, Shrek async)

Locked cycle rules for Interview Tutor. Product pitches live beside this file;
**Brian bets scopes** before product code lands.

## Cycle length

- **Build:** 2 weeks
- **Cool-down:** short cool-down after the build (digest + reshape), not a silent extend

Prefer Project tags **`pitch`** / **`cooldown`**.

## Appetites

| Appetite | Size |
|----------|------|
| **Small Batch** | 1–3 agent-days |
| **Big Batch** | full 2-week cycle |

Hard stop at appetite. Digests then record what shipped / what remains; Brian
**re-shapes / re-bets / drops** — never a silent extend.

## Betting cadence

- Agents **draft** pitches; Brian **edits/approves** before betting.
- **Morning:** bet + light review
- **Evening:** deeper review / shaping
- **No afternoon check-in**
- At most **2 bets** in flight

## Digests

Every digest shows:

1. **Hill position** — Figuring out → Executing (and where the work sits)
2. **Appetite used** — Small Batch or Big Batch, and how much of it was consumed

## Cloud vs homelab scopes

Every pitch lists **Cloud** and **Homelab** scopes separately (see `AGENTS.md`).

- **cloud** — Cursor cloud VMs: code, docs, tests, CI, PRs, reviews, Dependabot, GitHub/repo-only
- **homelab** — operator-run / self-hosted: cluster apply, sealing secrets, self-hosted runners, local Ollama, secret-file placement, GitHub web-UI-only admin

Homelab scopes wait on morning/evening check-ins only; waiting does **not**
extend appetite. For web-UI-only or secret-placement work, the agent writes
Brian a short **operator handoff** (exact names, repos, permissions, paths —
never secret values). No homelab cluster deploy for this app yet; if deploy
lands later, cloud agents edit manifests/PRs only and the operator applies.
Cluster-wide, networking, and secrets-infra changes always need Brian’s review.

## Cycle 1 (placed; may need re-shape)

Pitch 0 de-risk spikes, then Pitch 1 local voice vertical slice (scopes S1–S5).
Done-when: one real spoken practice answer on private infrastructure under
Local only, or the circuit breaker fires.

> Earlier draft appetites said “3 weeks.” The locked cycle is **2 weeks + short
> cool-down**. Brian re-shapes / re-bets Cycle 1 pitches against that appetite
> before further product work.

## Review / merge

Free Shrek gates + Composer five-check — see `AGENTS.md` and
`.cursor/RULES_USAGE.md`. Sticky `Verdict: APPROVED` + green CI → merge without
asking Brian. `FLAGGED` or gate errors escalate to Brian.
