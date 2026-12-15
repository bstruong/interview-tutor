# Interview Tutor code review usage

High-signal review before merge. **Free tooling only** (no paid LLM APIs/keys/hosted AI).
CI runs mechanical gates; Composer applies the five-check rule on top.

## CI gates (required)

Non-draft PRs run **Review** (`.github/workflows/review.yml`):

1. **Size gate (hard):** `BASE_REF=origin/<base> ./scripts/check-diff-size.sh` —
   fail if churn **> 150**. Override with label `large-change-approved`.
2. **Invariant scan:** `python3 scripts/check-invariants.py` (no network/LLM) —
   secrets/keys, public denylist, hosted-LLM SDK outside egress, auth/migration flags.
3. **Sticky:** one comment `<!-- interview-tutor-shrek-review -->` with
   `Verdict: APPROVED|FLAGGED` (GITHUB_TOKEN only).

Existing `ci.yml` (gitleaks, denylist, RuboCop, Brakeman, tests) stays separate —
do not duplicate those jobs here.

## Composer / Cursor layer (required for merge judgment)

CI APPROVED ≠ full Shrek approval. Attach `@git` (base..HEAD), `@code-review.mdc`,
and one-sentence PR intent.

| Sticky line | Meaning |
|---|---|
| `**Verdict: APPROVED**` | CI mechanical gates green |
| `**Verdict: FLAGGED**` | Size and/or invariant scan failed |

Merging agents: merge only when **CI is green**, sticky is **Verdict: APPROVED**,
and Composer five-check has no BLOCKER/HIGH. Do **not** send routine APPROVED
PRs to Brian. Escalate FLAGGED/errors/BLOCKER/HIGH to Brian.

Example sticky body:

```markdown
<!-- interview-tutor-shrek-review -->
## Shrek Review

**Verdict: APPROVED**

- residual risk bullet
```

## How to invoke

In Cursor chat on the PR branch:

1. `@code-review.mdc`
2. `@git` with the PR range (e.g. `cursor/scaffold-rails-skeleton-9552..HEAD` or `main..HEAD`)
3. One sentence of PR intent

## Optional local LLM

Local Ollama (or similar) is optional for offline drafting only — never required,
never in CI, never a paid API. Pi harness is experimental opt-in, not default.

## Notes

- Rule: `.cursor/rules/code-review.mdc`
- Hard ≤150 churn (or `large-change-approved`) is required for APPROVED.
- Agent conventions: `AGENTS.md`
