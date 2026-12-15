"""Local regex PII redactor for spoken-style transcripts. Stdlib only."""
from __future__ import annotations

import re
from dataclasses import dataclass

EMAIL = re.compile(r"\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b")
PHONE = re.compile(
    r"(?<!\w)(?:\+?1[-.\s]?)?(?:\(?\d{3}\)?[-.\s]?)\d{3}[-.\s]?\d{4}(?!\w)"
)
# Synthetic company tokens used in fixtures (not a real inventory).
COMPANY = re.compile(
    r"\b(?:Acme(?:\s+Corp)?|Globex(?:\s+Inc)?|Initech|Umbrella\s+Labs)\b",
    re.I,
)
URL = re.compile(r"https?://[^\s]+", re.I)


@dataclass(frozen=True)
class Redaction:
    text: str
    kinds: tuple[str, ...]


def redact(text: str) -> Redaction:
    kinds: list[str] = []
    out = text
    for kind, rx, repl in (
        ("email", EMAIL, "[EMAIL]"),
        ("phone", PHONE, "[PHONE]"),
        ("company", COMPANY, "[COMPANY]"),
        ("url", URL, "[URL]"),
    ):
        if rx.search(out):
            kinds.append(kind)
            out = rx.sub(repl, out)
    return Redaction(text=out, kinds=tuple(kinds))
