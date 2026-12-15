# Contributing (lite)

Thanks for interest. This project is early and shaped with a solo-adapted Shape Up cycle — see `docs/shape-up/`.

## Before you open a PR

1. Keep the tree **public-safe**: placeholders only (`<site>.local`, `192.0.2.x`, `<llm-endpoint>`, `<gpu-lease-name>`). No real lab inventory.
2. Run `bash scripts/check-public-denylist.sh` and `gitleaks detect --source . --config .gitleaks.toml`.
3. Run `bin/rails test`.
4. Prefer small, reviewable PRs aligned to one Shape Up scope when possible.

## Local setup

Follow the README (mise + Docker Postgres). Do not commit `.env`, `config/master.key`, or anything under `config/public-denylist.local.yml`.

## Code style

Omakase RuboCop (`bin/rubocop`). Minitest for tests.
