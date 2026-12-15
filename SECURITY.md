# Security policy

## Reporting

If you discover a vulnerability in this public repository, open a
[GitHub security advisory](https://github.com/bstruong/interview-tutor/security/advisories/new)
or email the maintainer via the address on their GitHub profile. Please do **not**
open a public issue for secrets exposure or remote exploit details.

## Public-repo rules

This repo must never contain:

- Credentials, API keys, tokens, private keys, or sealed-secret ciphertext meant for a real cluster
- Real LAN or RFC1918 addresses, or real `*.local` site labels (use `<site>.local`)
- Private overlay-network names, node names, or ACL tags
- Lab-specific host, lease, namespace, or private infrastructure repo names
- Absolute paths from a maintainer’s workstation or cluster nodes
- Consumer GPU product SKUs or other hardware inventory beyond generic wording

Use env vars and config (see `.env.example`). CI runs **gitleaks** and
`scripts/check-public-denylist.sh` on pull requests.

## Runtime posture (product intent)

- Prefer local STT/TTS; do not send raw audio to hosted APIs by default
- Hosted text (if enabled later) goes through redaction + an allowlisted egress path
- A kill switch forces local-only AI routing
