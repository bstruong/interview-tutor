#!/usr/bin/env python3
"""Stub e2e turn budget: VAD hangover + fake STT/TTS delays (no LLM)."""
from __future__ import annotations

import statistics
import time

# Simulated component budgets (ms) — Cloud placeholders, not Homelab truth.
STT_MS, LLM_STUB_MS, TTS_TTFA_MS, HANGOVER_MS = 800, 200, 150, 400
BUDGET_P50_MS = 8000


def one_turn() -> float:
    t0 = time.perf_counter()
    time.sleep(HANGOVER_MS / 1000)
    time.sleep(STT_MS / 1000)
    time.sleep(LLM_STUB_MS / 1000)
    time.sleep(TTS_TTFA_MS / 1000)
    return (time.perf_counter() - t0) * 1000


def main() -> int:
    samples = [one_turn() for _ in range(5)]
    p50 = statistics.median(samples)
    print(f"stub_p50_ms={p50:.0f} budget_ms={BUDGET_P50_MS}")
    print("PASS stub budget" if p50 <= BUDGET_P50_MS else "FAIL stub budget")
    print("NOTE: Homelab must replace stub sleeps with real STT/TTS timings.")
    return 0 if p50 <= BUDGET_P50_MS else 1


if __name__ == "__main__":
    raise SystemExit(main())
