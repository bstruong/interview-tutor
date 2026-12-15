#!/usr/bin/env python3
"""Recall/precision/latency for local redactor on synthetic fixtures."""
from __future__ import annotations

import json
import statistics
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from redact import redact  # noqa: E402

FIX = Path(__file__).resolve().parent / "fixtures.json"
RECALL_MIN, PREC_MIN, LAT_MAX_MS = 0.95, 0.90, 5.0


def main() -> int:
    cases = json.loads(FIX.read_text(encoding="utf-8"))
    tp = fp = fn = 0
    latencies: list[float] = []
    for case in cases:
        t0 = time.perf_counter()
        result = redact(case["text"])
        latencies.append((time.perf_counter() - t0) * 1000)
        expected = set(case["expect_kinds"])
        got = set(result.kinds)
        tp += len(expected & got)
        fp += len(got - expected)
        fn += len(expected - got)
        for token in case["must_absent"]:
            if token and token.lower() in result.text.lower():
                print(f"FAIL {case['id']}: leaked {token!r}")
                return 1
    recall = tp / (tp + fn) if (tp + fn) else 1.0
    prec = tp / (tp + fp) if (tp + fp) else 1.0
    mean_ms = statistics.mean(latencies)
    print(f"recall={recall:.3f} precision={prec:.3f} mean_latency_ms={mean_ms:.3f}")
    print(f"n={len(cases)} tp={tp} fp={fp} fn={fn}")
    ok = recall >= RECALL_MIN and prec >= PREC_MIN and mean_ms <= LAT_MAX_MS
    print("PASS" if ok else "FAIL thresholds")
    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())
