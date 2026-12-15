# Spike — local PII redaction

**Pass:** fixtures strip email/phone/company; measured recall/precision + latency
on spoken-style text. **Fail:** raw PII left in would-be egress body.

Regex redactor only (no paid NER). Synthetic fixtures — never real personal data.

```bash
python3 spikes/pii/bench.py
# prints recall, precision, mean latency_ms; exits 1 if below thresholds
```

Thresholds (spike): recall ≥ 0.95, precision ≥ 0.90, mean latency ≤ 5 ms/utterance
on the fixture set (Cloud VM; not Homelab-authoritative for product SLOs).
