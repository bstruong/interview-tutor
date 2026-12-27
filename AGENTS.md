# Interview Tutor — Agent guidance

Voice-first, privacy-first interview practice: speak answers, get a local coach
reply, keep raw audio on the operator’s infrastructure by default. This repo is
**public**. Clean-room prompts/UI only — do not paste third-party coach copy.

**Product scopes:** wait for Brian to bet. Until then, agents may only change
docs, CI, and conventions (this file, `.cursor/`, workflows, hygiene scripts).

## Stack

- Ruby (see `.ruby-version`) / Rails 8.1
- PostgreSQL 16 + Solid Queue
- Hotwire (Turbo + Stimulus) + Propshaft + Tailwind
- Built-in Rails authentication (`has_secure_password`; single learner is fine for v1)
- Minitest
- Local STT/TTS on CPU by default; live coaching via a local OpenAI-compatible
  LLM behind a GPU lease the app acquires and releases (never steals)
- Optional Hybrid later: redacted text only through an allowlisted egress proxy

## Verification

```bash
bin/rails db:test:prepare test
bin/rubocop
bash scripts/check-public-denylist.sh
# gitleaks detect --source . --config .gitleaks.toml
DIFF_BASE=origin/main bash scripts/check-diff-size.sh   # or BASE_REF=...
python3 scripts/check-invariants.py
```

## Merge gate

Free **Shrek Review** gates (`.github/workflows/review.yml`):

1. Diff churn ≤150 (`scripts/check-diff-size.sh`) unless PR label `large-change-approved`
2. Deterministic invariant scan (`scripts/check-invariants.py`) — no network, no LLM
3. Sticky PR comment `<!-- interview-tutor-shrek-review -->` with
   `Verdict: APPROVED` or `Verdict: FLAGGED`

**Merge without asking Brian** when: sticky says **Verdict: APPROVED**, required
CI is green, and Composer five-check (`.cursor/rules/code-review.mdc`) has no
BLOCKER/HIGH. Do **not** send routine APPROVED PRs to Brian.

**Escalate to Brian** when sticky is **FLAGGED**, a gate errors, or Composer
finds BLOCKER/HIGH that you cannot fix in-appetite. Do not merge yourself when
escalating.

No paid LLM review jobs, no paid runners, no API review keys. Optional local
Ollama for drafting only — never required, never in CI. Any Pi harness is
experimental opt-in, not default.

## Invariants (never violate)

- **Public-repo hygiene:** no real machine names, private repo names, hostnames,
  private IPs, overlay/tailnet details, real lease/service names, or secret
  values in the tree, commits, or PR text. Placeholders only
  (`<site>.local`, `192.0.2.x`, `<llm-endpoint>`, `<gpu-lease-name>`).
- **Secrets:** never commit `config/master.key`, `.env`, PEMs, tokens, or
  SealedSecret plaintext. Never mint, echo, or reseal secrets; never
  `kubectl apply` SealedSecrets from a cloud agent.
- **Privacy-first / local-first:** raw audio stays local by default; no outbound
  hosted-LLM SDK/client outside the designated Hybrid egress path
  (`app/services/ai/egress/` when it exists). Kill switch forces local-only.
- **Auth / migrations:** flag and justify auth-gate skips and destructive
  migrations; create migrations via Rails generators.
- **Clean-room:** original coaching prompts and UI copy only.
- **Scope discipline:** no product code until Brian bets a Shape Up scope.

## Shape Up

Solo-adapted Shape Up lives in [`docs/shape-up/`](docs/shape-up/). Cycle length,
appetites, betting cadence, digests, and Project tags are locked there. Agents
draft pitches; Brian edits/approves before betting.

## Cloud vs homelab

Tag **every** scope (and pitch section) as `cloud` or `homelab`.

| Tag | Meaning | Typical work |
|-----|---------|--------------|
| **cloud** | Cursor cloud VMs | Code, docs, tests, CI, PRs, reviews, Dependabot triage, GitHub/repo-only work |
| **homelab** | Operator-run or self-hosted | Cluster apply, sealing secrets, self-hosted runners, local Ollama, secret-file placement, GitHub web-UI-only admin |

- Pitches list **Cloud** and **Homelab** scopes separately.
- Homelab scopes wait on **morning / evening** check-ins only. Waiting does
  **not** extend appetite.
- For web-UI-only or secret-placement work, write Brian a short **operator
  handoff** (exact names, repos, permissions, paths — never secret values).
- No homelab cluster deploy for this app yet. If deploy lands later: cloud
  agents may edit manifests and open PRs only; the operator applies them.
  Cluster-wide, networking, and secrets-infra changes always need Brian’s
  review (generic policy — no private manifests inventory in this repo).

### Reproduce matrix (cloud vs homelab)

| Verify | Cloud agent | Homelab (morning/evening) |
|---|---|---|
| Unit, lint, CI | Run the verification commands in this file | Same checks via GitHub Actions or configured self-hosted runners |
| Integration needing lab services | Explicitly enabled stubs, offline mode, or recorded synthetic fixtures | Operator runs real services from a handoff checklist |
| Cluster apply or secret sealing | Open a manifest PR only; never apply or seal | Operator or Grok Bot applies after review |
| GPU or local inference | Use an explicit stub or report the check as not run | Operator runs `<gpu-node>` / local server from a handoff |

Do **not** add Cloud→Homelab tunnels so agents can “hit real STT.” Validate lab behavior via handoff; keep Cloud acceptance on GWT-backed Minitest substitutes.

## Skills

Read only the matching skill on demand. New skills use `name`, `description`, `triggers`, and `lane` (`cloud`, `homelab`, `either`) frontmatter, followed by Purpose, Steps, Done when, No-gos, and Public-repo placeholders.

- [public-repo-leak-check](.cursor/skills/public-repo-leak-check/SKILL.md) — before committing, pushing, or opening a PR
- [pr-prep-shrek](.cursor/skills/pr-prep-shrek/SKILL.md) — PR Intent + Given/When/Then and Shrek review
- [local-rails-run](.cursor/skills/local-rails-run/SKILL.md) — local setup and verification
- [homelab-handoff](.cursor/skills/homelab-handoff/SKILL.md) — operator handoff
- [voice-stub-vs-real](.cursor/skills/voice-stub-vs-real/SKILL.md) — voice and STT debugging

## Design habits

- Skinny models; service objects as the public write API
- Hotwire-first; RuboCop Omakase
- Prefer small, reviewable PRs aligned to one Shape Up scope
