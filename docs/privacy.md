# Privacy

## Defaults

| Control | Policy |
| --- | --- |
| Minimization | Prefer transcripts, scores, and code — not continuous media capture |
| Audio | Discard after STT unless the learner opts into retain-answer-audio; no cloud STT by default |
| Hybrid egress | Redacted plain text only; never raw audio by default |
| In transit | HTTPS/WSS with a trusted private CA and/or overlay VPN HTTPS |
| Deletion / export | Session and account delete; export may include usage events (provider/cost) |
| Consent | Mic + local processing; clear disclosure when Hybrid/Cloud-assisted is enabled |
| Public git | Placeholders only; gitleaks + public denylist in CI |

## Policy modes (later)

- **Local only** — local STT/TTS + local LLM; busy GPU → wait/queue/defer
- **Hybrid (intended default)** — live voice local; selected text tasks may use hosted after redaction; banner when hosted was used
- **Cloud-assisted** — more tasks prefer hosted quality; still no raw audio by default

## Redaction before egress (Hybrid+)

Strip emails/phones/URLs/keys; replace person/company names when detected; send extracted skill bullets rather than full resume/JD unless explicitly allowed; truncate history; record `policy_version` + `redaction_hash` on usage events.

## Kill switch

A cluster/app setting forces local-only routing and should deny egress to the proxy.

## Error reporting (GlitchTip)

Self-hosted GlitchTip (Sentry protocol). Env (placeholders only; never commit real DSN):

| Var | Role |
| --- | --- |
| `SENTRY_DSN` | Enable SDK + Speak/mic JS. **Unset = no-op.** e.g. `https://<public-key>@glitchtip.<site>.local/<project-id>` |
| `SENTRY_ENVIRONMENT` | Optional (defaults to `Rails.env`) |
| `SENTRY_RELEASE` | Optional release tag |

Scrubs PII, transcript/PCM keys, and audio paths; never attaches raw audio.
