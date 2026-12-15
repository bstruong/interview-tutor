#!/usr/bin/env python3
"""Deterministic Interview Tutor Shrek invariant scanner. No network, no LLM.

Scans changed files vs BASE_REF/DIFF_BASE: secrets/keys, public-denylist reuse,
hosted-LLM SDK outside app/services/ai/egress/, auth skips, migration flags.
"""
from __future__ import annotations

import os, re, subprocess, sys
from pathlib import Path

ROOT = Path(subprocess.check_output(["git", "rev-parse", "--show-toplevel"], text=True).strip())
EGRESS = re.compile(r"^app/services/ai/egress/")
FORBIDDEN = re.compile(
    r"^(config/master\.key|\.env($|\.)|.*\.(pem|p12)$|.*credentials\.yml\.enc$)", re.I
)
HOSTED = re.compile(
    r"(?i)\b(?:openai|anthropic|google-generativeai|google\.generativeai|cohere|mistralai|groq)\b|"
    r"""gem\s+["'](?:openai|anthropic|ruby-openai)["']|"""
    r"https?://(?:api\.openai\.com|api\.anthropic\.com|generativelanguage\.googleapis\.com)"
)
DOC_OK = re.compile(r"^(docs/|AGENTS\.md|\.cursor/|scripts/)")
MASS = re.compile(r"\.(?:create|create!|update|update!|assign_attributes|build)\(\s*params(?:\[|\.to_unsafe)")
SKIP_AUTH = re.compile(r"skip_before_action\s+:(?:authenticate|require_authentication|authenticate_user)\b")
SQL = re.compile(r"(?:\.where|\.execute|find_by_sql|Arel\.sql|exec_query)\s*\(\s*(?:%[qQiIwW]?[(\[{]|[\"']).*?#\{", re.S)
MIG_DANGER = re.compile(r"\b(?:drop_table|remove_column|remove_reference|change_column)\b")
MIG_SQL = re.compile(r"\bexecute\s*\(.*?#\{", re.S)
RETRY = re.compile(r"\bretry_on\s+(?:StandardError|Exception)\b")
SECRET = re.compile(
    r"(?i)(?:api[_-]?key|secret[_-]?key|access[_-]?token|refresh[_-]?token|client_secret|private_key)\s*[:=]\s*['\"][^'\"]{12,}['\"]|"
    r"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----"
)
SCAN = re.compile(r"\.(rb|rake|yml|yaml|env|sh|md|mdc|toml)$", re.I)
DENY_SKIP = {
    "config/public-denylist.yml",
    "config/public-denylist.local.yml",
    "scripts/check-public-denylist.sh",
    "scripts/check-invariants.py",
    ".gitleaks.toml",
}


def git(*a: str) -> str:
    return subprocess.check_output(["git", *a], cwd=ROOT, text=True).strip()


def base() -> str | None:
    for env in ("BASE_REF", "DIFF_BASE"):
        v = os.environ.get(env, "").strip()
        if v:
            subprocess.check_call(["git", "rev-parse", "--verify", "--quiet", v], cwd=ROOT)
            return v
    for r in ("main", "master", "origin/main", "origin/master"):
        if subprocess.call(["git", "rev-parse", "--verify", "--quiet", r], cwd=ROOT) == 0:
            return r
    return None


def load_denylist() -> tuple[list[tuple[str, re.Pattern[str]]], list[tuple[str, re.Pattern[str]]]]:
    path = ROOT / "config/public-denylist.yml"
    if not path.is_file():
        return [], []
    pats, lits, cur, ent = [], [], None, {}
    for raw in path.read_text(encoding="utf-8", errors="replace").splitlines():
        line = raw.split("#", 1)[0].rstrip()
        if not line.strip():
            continue
        if line.strip() == "patterns:":
            cur = "patterns"; continue
        if line.strip() == "literals:":
            if ent.get("regex"):
                pats.append((ent.get("id", "pattern"), re.compile(ent["regex"])))
            ent, cur = {}, "literals"; continue
        if cur == "patterns":
            m = re.match(r"\s*-\s*id:\s*(.+)$", line)
            if m:
                if ent.get("regex"):
                    pats.append((ent.get("id", "pattern"), re.compile(ent["regex"])))
                ent = {"id": m.group(1).strip().strip('"')}; continue
            m = re.match(r"\s*regex:\s*(.+)$", line)
            if m and ent is not None:
                val = m.group(1).strip()
                if val[:1] in "'\"" and val[-1:] == val[:1]:
                    val = val[1:-1]
                ent["regex"] = val
        elif cur == "literals":
            m = re.match(r'\s*-\s*"(.*)"\s*$', line) or re.match(r"\s*-\s*'(.*)'\s*$", line)
            if m:
                lits.append((m.group(1), re.compile(re.escape(m.group(1)), re.I)))
    if ent.get("regex"):
        pats.append((ent.get("id", "pattern"), re.compile(ent["regex"])))
    return pats, lits


def files(b: str | None) -> list[str]:
    if not b:
        return git("ls-files").splitlines()
    mb = git("merge-base", "HEAD", b)
    return [p for p in git("diff", "--name-only", "--diff-filter=ACMR", f"{mb}...HEAD").splitlines() if p]


def main() -> int:
    b, out = base(), []
    rels = files(b)
    deny_p, deny_l = load_denylist()
    print(f"Shrek invariant scan · files={len(rels)}" + (f" vs {b}" if b else " (full tree)"))

    for rel in rels:
        if FORBIDDEN.search(rel) or rel.endswith("master.key"):
            out.append(("BLOCKER", rel, "forbidden credential path in diff")); continue
        path = ROOT / rel
        if not path.is_file():
            continue
        if not (SCAN.search(rel) or rel.startswith(("app/", "lib/", "config/", "script", "db/", "docs/"))):
            continue
        text = path.read_text(encoding="utf-8", errors="replace")

        if rel not in DENY_SKIP:
            for i, line in enumerate(text.splitlines(), 1):
                for rid, cre in deny_p:
                    if cre.search(line):
                        out.append(("BLOCKER", f"{rel}:{i}", f"denylist [{rid}]"))
                for lit, cre in deny_l:
                    if cre.search(line):
                        out.append(("BLOCKER", f"{rel}:{i}", f"denylist literal [{lit}]"))

        for i, line in enumerate(text.splitlines(), 1):
            if SECRET.search(line):
                out.append(("BLOCKER", f"{rel}:{i}", "secret/key literal"))
            if HOSTED.search(line) and not EGRESS.search(rel) and not DOC_OK.search(rel):
                out.append(("BLOCKER", f"{rel}:{i}", "hosted-LLM SDK outside app/services/ai/egress/"))

        if rel.startswith("app/controllers/") and MASS.search(text):
            out.append(("HIGH", rel, "mass-assign from unfiltered params"))
        if rel.startswith("app/controllers/") and SKIP_AUTH.search(text):
            out.append(("HIGH", rel, "skips authentication gate"))
        if SQL.search(text):
            out.append(("BLOCKER", rel, "interpolated SQL (#{})"))
        if rel.startswith("db/migrate/"):
            out.append(("MED", rel, "migration change — confirm generator + reversible"))
            if MIG_DANGER.search(text):
                out.append(("HIGH", rel, "destructive migration (drop/remove/change_column)"))
            if MIG_SQL.search(text):
                out.append(("BLOCKER", rel, "execute with #{} interpolation"))
        if rel.startswith("app/jobs/") and rel.endswith(".rb") and "application_job.rb" not in rel and RETRY.search(text):
            out.append(("MED", rel, "retry_on StandardError/Exception — confirm idempotency"))
        if rel.startswith("app/controllers/") and re.search(
            r"(?:authenticate|allow_unauthenticated|require_authentication|has_secure_password|session\[:user)",
            text,
        ):
            out.append(("MED", rel, "auth-related controller change"))

    seen, uniq = set(), []
    for row in out:
        key = "|".join(row)
        if key not in seen:
            seen.add(key); uniq.append(row)

    if not uniq:
        print("OK — no mechanical invariant findings"); return 0
    print("FLAGGED")
    for sev, where, msg in uniq:
        print(f"- [{sev}] {where}: {msg}")
    bad = [r for r in uniq if r[0] in ("BLOCKER", "HIGH")]
    if bad:
        print(f"FAIL — {len(bad)} BLOCKER/HIGH"); return 1
    print(f"WARN — {len(uniq)} MED/advisory; gate still green"); return 0


if __name__ == "__main__":
    sys.exit(main())
