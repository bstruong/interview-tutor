---
name: homelab-handoff
description: >-
  Draft a short Homelab operator handoff or checklist for Interview Tutor using
  placeholders only. Use when a scope is tagged homelab, needs morning/evening
  check-in, or Cloud cannot apply cluster/secrets work.
---

# Homelab operator handoff

**cloud** drafts; **homelab** fills at morning/evening check-ins. Waiting does
**not** extend appetite. Cloud agents must **not** apply cluster changes,
seal/mint secrets, or wake Homelab LLM/lease.

## Placeholder vocabulary (only)

`<site>.local` · `192.0.2.x` · `<llm-endpoint>` · `<gpu-lease-name>` ·
`<gpu-lease-namespace>` · `<tutor-holder-id>` · `<coach-preset-id>`

Never write real hostnames, Tailscale/LAN IPs, machine names, lease names, or
secret values into the repo, commits, PR text, or chat paste destined for git.

## Draft checklist (copy + fill)

1. **Scope tag:** `homelab` — what the operator must do (apply / verify / GO-KILL)
2. **Holder / lease:** `GPU_LEASE_HOLDER_ID=<tutor-holder-id>`;
   `GPU_LEASE_NAME=<gpu-lease-name>`; `GPU_LEASE_NAMESPACE=<gpu-lease-namespace>`
3. **LLM:** `LLM_BASE_URL=http://<llm-endpoint>:8080/v1`;
   `LLM_MODEL=<coach-preset-id>`; `AI_MODE=local_only`
4. **HTTPS / mic:** trusted CA for `https://interview-tutor.<site>.local` if needed
5. **Session scripts:** operator-local only — **out of public git**
6. **Pass/fail rows:** e2e steps + Brian GO / KILL (placeholders in notes)

Prefer extending bet checklists under `docs/shape-up/cycle-1/` (e.g.
`bet-e-homelab-checklist.md`) over inventing a private inventory.

## Out of bounds for Cloud agents

- `kubectl apply` SealedSecrets or cluster-wide networking
- Hitting `<llm-endpoint>` or mutating `<gpu-lease-name>`
- Tunnels from Cloud into Homelab for STT/LLM reproduce
