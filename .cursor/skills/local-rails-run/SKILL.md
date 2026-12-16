---
name: local-rails-run
description: >-
  Boot Interview Tutor locally with mise, Docker Postgres, and verification
  from AGENTS.md / CONTRIBUTING / README. Use when setting up a Cloud VM or
  workstation, running tests, or fixing local DB/boot failures.
---

# Local Rails run

Cloud / workstation path only. Placeholders in `.env` — never commit secrets.

## Setup

1. `mise trust && mise install` (Ruby from `.ruby-version`)
2. `bundle install`
3. `cp .env.example .env` — edit placeholders only
4. Postgres 16: Docker example in `README.md` (dev + test DBs), or local server
5. `bin/rails db:prepare` then `bin/dev` — health at `http://localhost:3000/up`

Node is not required (importmap + tailwindcss-rails).

## Verify before PR

```bash
bin/rails db:test:prepare test
bin/rubocop
bash scripts/check-public-denylist.sh
# gitleaks detect --source . --config .gitleaks.toml
DIFF_BASE=origin/main bash scripts/check-diff-size.sh
python3 scripts/check-invariants.py
```

Hooks once: `bundle exec lefthook install` or `bash scripts/install-git-hooks.sh`.

## Do not

- Commit `.env`, `config/master.key`, or `config/public-denylist.local.yml`
- Treat Cloud green as Homelab spoken truth (see `voice-stub-vs-real` when present)
- Invent hostnames, lease names, or Tailscale/LAN details
