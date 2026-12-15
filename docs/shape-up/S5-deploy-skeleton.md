# Scope S5 — Deploy skeleton

| | |
| --- | --- |
| **Uphill** | Ingress / WebSocket timeouts; CA trust on admin clients |
| **Downhill** | Manifests + sealed-secret **placeholders** |
| **Done-when** | Operator deploy tooling serves the HTTPS slice at `interview-tutor.<site>.local` |

Public examples must keep placeholders only. Real sealed secrets stay off this repo.
