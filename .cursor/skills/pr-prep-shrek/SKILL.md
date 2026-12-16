---
name: pr-prep-shrek
description: >-
  Prepare an Interview Tutor PR for free Shrek merge gates: ≤150 churn,
  invariant scan, sticky verdict, then Composer five-check. Use before opening
  or merging a PR, or when sticky is FLAGGED.
---

# PR prep (Shrek)

Free tooling only — no paid LLM review. Sticky CI ≠ full merge judgment.

## Local gates (match Review workflow)

```bash
DIFF_BASE=origin/main bash scripts/check-diff-size.sh   # or BASE_REF=...
python3 scripts/check-invariants.py
bash scripts/check-public-denylist.sh
```

1. **Size:** churn ≤150 vs PR base unless label `large-change-approved`
2. **Invariants:** `scripts/check-invariants.py` — no network, no LLM
3. **Sticky:** CI upserts `<!-- interview-tutor-shrek-review -->` with
   `Verdict: APPROVED` or `Verdict: FLAGGED` (see `.github/workflows/review.yml`)

Also keep `ci.yml` green (tests, RuboCop, denylist, gitleaks).

## Composer five-check (required on top)

Attach `@code-review.mdc` + `@git` (base..HEAD) + one-sentence intent.
All five checklists in `.cursor/rules/code-review.mdc`. No BLOCKER/HIGH.

## Merge rule (`AGENTS.md`)

| Condition | Action |
| --- | --- |
| Sticky **APPROVED**, CI green, five-check clean | Merge without asking Brian |
| Sticky **FLAGGED**, gate error, or BLOCKER/HIGH you cannot fix | Escalate; do not merge |

Split oversized PRs or get `large-change-approved` — do not bypass the size gate.
