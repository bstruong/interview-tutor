# Interview Tutor

Voice-first, privacy-first interview practice app. Speak answers, get a local coach reply, keep raw audio on your infrastructure by default.

**Status:** early scaffold (Rails 8 skeleton). Cycle 1 Shape Up bet is the local voice vertical slice — not ready for production use yet.

## Clean-room note

This is an **original** product: prompts, UI, and coaching flows are written from scratch. Do not paste third-party interview-coach prompts, transcripts, or UI copy into this tree.

## Privacy stance

- App and **raw audio** stay on the operator’s private infrastructure by default.
- Speech-to-text and text-to-speech default to **local CPU** paths.
- Live coaching prefers a **local OpenAI-compatible LLM endpoint** behind a GPU lease the app acquires and releases (never steals).
- Optional **hybrid** mode may send **redacted text only** through an allowlisted egress proxy. Raw audio does not leave by default.
- This repository is **public**: no LAN hostnames, real `*.local` site labels, private IPs, tailnet names, credentials, or lab-specific service names. Use placeholders (`<site>.local`, `192.0.2.x`, `<llm-endpoint>`, `<gpu-lease-name>`) and env/config.

See [docs/privacy.md](docs/privacy.md) and [SECURITY.md](SECURITY.md).

## Stack

- Ruby (see `.ruby-version`) / Rails 8
- PostgreSQL
- Hotwire (Turbo + Stimulus)
- Solid Queue
- Built-in Rails authentication (single learner account is fine for v1)
- Minitest

Tooling on this workstation uses **mise** for Ruby and Postgres client bits; Postgres server for local dev is typically Docker (see below). Nothing here requires system-wide package installs.

## Local development

### Prerequisites

- [mise](https://mise.jdx.dev/) (or another Ruby version manager)
- Docker (recommended for Postgres) **or** a local Postgres 16+
- Node is not required (importmap + tailwindcss-rails)

```fish
cd ~/Projects/interview-tutor   # or your clone path
mise trust
mise install
bundle install
cp .env.example .env            # edit placeholders only
```

### Postgres (Docker example)

```fish
docker run --name interview-tutor-pg \
  -e POSTGRES_USER=interview_tutor \
  -e POSTGRES_PASSWORD=interview_tutor \
  -e POSTGRES_DB=interview_tutor_development \
  -p 5432:5432 -d postgres:16-alpine

docker exec interview-tutor-pg \
  psql -U interview_tutor -d postgres -c "CREATE DATABASE interview_tutor_test;"
```

### Boot

```fish
bin/rails db:prepare
bin/dev
```

Health check: [http://localhost:3000/up](http://localhost:3000/up)

```fish
bin/rails test
```

### Secrets hygiene

```fish
# Install hooks once
bundle exec lefthook install   # or: bash scripts/install-git-hooks.sh

# Manual checks (also run in CI)
bash scripts/check-public-denylist.sh
gitleaks detect --source . --config .gitleaks.toml
```

## Docs

- [docs/architecture.md](docs/architecture.md) — high-level shape (placeholders only)
- [docs/privacy.md](docs/privacy.md) — privacy defaults
- [docs/shape-up/](docs/shape-up/) — Cycle 1 pitch and scopes S1–S5
- [CONTRIBUTING.md](CONTRIBUTING.md) — light contribution notes

## License

[MIT](LICENSE)
